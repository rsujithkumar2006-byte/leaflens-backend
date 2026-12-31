"""
LeafLens AI — MobileNetV3-Small Inference Service
Provides CPU-based leaf disease and species classification.
Adheres strictly to:
  - Model loaded once at startup and reused across requests.
  - Exact training architecture (MobileNetV3-Small, 38 classes).
  - Exact training transforms (Resize 224x224, ImageNet normalization).
  - Explicit 'awaiting_trained_checkpoint' status if checkpoint is missing (zero fake predictions).
  - Safe error handling for corrupted inputs or checkpoints.
  - Transparent disclosures: categorical classification only, no fabricated segmentation.
"""
import importlib.util
import io
import json
import logging
import os
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from app.core.config import settings
from app.services.quality_validator import quality_validator

logger = logging.getLogger("LeafLensClassifier")


class ServiceUnavailableError(RuntimeError):
    """Raised when primary inference is busy and local PyTorch fallback is unavailable."""

# Empirically fitted on validation split (N=8,146 for 38-class; T=1.0 for 2-class binary)
DEFAULT_CALIBRATION_TEMPERATURE = 1.4965
HIGH_CONFIDENCE_THRESHOLD = 0.70
LOW_CONFIDENCE_THRESHOLD = 0.50
MINIMUM_MARGIN_THRESHOLD = 0.18
# Calibrated boundary: -0.70 for 2-class binary v3, -8.5 for 38-class fallback
DEFAULT_ENERGY_OOD_THRESHOLD = settings.ENERGY_OOD_THRESHOLD

BINARY_CLASS_NAMES: List[str] = ["HEALTHY", "SICK"]

# Ensure ML site-packages are accessible if not in local backend venv
ML_SITE_PACKAGES = r"D:\leafdataset\leaflens-venv\Lib\site-packages"
if os.path.exists(ML_SITE_PACKAGES) and ML_SITE_PACKAGES not in sys.path:
    sys.path.append(ML_SITE_PACKAGES)

# Default checkpoint and class mapping paths from settings (D:\LeafLens-AI\models\)
DEFAULT_CHECKPOINT_PATH = settings.CHECKPOINT_PATH
DEFAULT_CLASS_MAPPING_PATH = settings.CLASS_MAPPING_PATH

# Fallback 38 PlantVillage classes mapping in exact index order (0 to 37)
DEFAULT_CLASS_NAMES: List[str] = [
    "Apple___Apple_scab",
    "Apple___Black_rot",
    "Apple___Cedar_apple_rust",
    "Apple___healthy",
    "Blueberry___healthy",
    "Cherry_(including_sour)___Powdery_mildew",
    "Cherry_(including_sour)___healthy",
    "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
    "Corn_(maize)___Common_rust_",
    "Corn_(maize)___Northern_Leaf_Blight",
    "Corn_(maize)___healthy",
    "Grape___Black_rot",
    "Grape___Esca_(Black_Measles)",
    "Grape___Leaf_blight_(Isariopsis_Leaf_Spot)",
    "Grape___healthy",
    "Orange___Haunglongbing_(Citrus_greening)",
    "Peach___Bacterial_spot",
    "Peach___healthy",
    "Pepper,_bell___Bacterial_spot",
    "Pepper,_bell___healthy",
    "Potato___Early_blight",
    "Potato___Late_blight",
    "Potato___healthy",
    "Raspberry___healthy",
    "Soybean___healthy",
    "Squash___Powdery_mildew",
    "Strawberry___Leaf_scorch",
    "Strawberry___healthy",
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Leaf_Mold",
    "Tomato___Septoria_leaf_spot",
    "Tomato___Spider_mites Two-spotted_spider_mite",
    "Tomato___Target_Spot",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___Tomato_mosaic_virus",
    "Tomato___healthy",
]


class PlantClassifierService:
    def __init__(
        self,
        checkpoint_path: Optional[Path] = None,
        class_mapping_path: Optional[Path] = None,
    ):
        if checkpoint_path is not None:
            self.checkpoint_path = checkpoint_path
            self._custom_checkpoint = True
            self._is_binary = False
        elif settings.BINARY_MODE and settings.BINARY_MODEL_PATH.exists():
            self.checkpoint_path = settings.BINARY_MODEL_PATH
            self._custom_checkpoint = False
            self._is_binary = True
        else:
            self.checkpoint_path = DEFAULT_CHECKPOINT_PATH
            self._custom_checkpoint = False
            self._is_binary = False

        self.class_mapping_path = class_mapping_path or DEFAULT_CLASS_MAPPING_PATH
        self._model = None
        if self._is_binary:
            self._class_names = list(BINARY_CLASS_NAMES)
            self._temperature = 1.0
            self._energy_threshold = settings.ENERGY_OOD_THRESHOLD
        else:
            self._class_names = list(DEFAULT_CLASS_NAMES)
            self._load_class_names_if_available()
            self._temperature = DEFAULT_CALIBRATION_TEMPERATURE
            self._energy_threshold = -8.5

    def _load_class_names_if_available(self):
        """Loads canonical 38-class mapping from class_to_idx.json if present."""
        if self.class_mapping_path.exists():
            try:
                with open(self.class_mapping_path, "r", encoding="utf-8") as f:
                    c2i = json.load(f)
                    if isinstance(c2i, dict):
                        if "class_to_idx" in c2i:
                            c2i = c2i["class_to_idx"]
                        if len(c2i) == 38:
                            sorted_classes = sorted(c2i.items(), key=lambda x: int(x[1]))
                            self._class_names = [name for name, _ in sorted_classes]
                            logger.info(f"Loaded {len(self._class_names)} classes from {self.class_mapping_path}")
            except Exception as e:
                logger.warning(f"Could not load custom class mapping from {self.class_mapping_path}: {e}")

    def is_checkpoint_available(self) -> bool:
        """Checks if a valid trained checkpoint file exists on disk."""
        return self.checkpoint_path.exists() and self.checkpoint_path.is_file()

    def _get_eval_transforms(self):
        """Builds exact evaluation transforms matching training pipeline."""
        from torchvision import transforms

        mean = [0.485, 0.456, 0.406]
        std = [0.229, 0.224, 0.225]
        return transforms.Compose([
            transforms.Resize((224, 224)),
            transforms.ToTensor(),
            transforms.Normalize(mean=mean, std=std),
        ])

    def _count_canopy_components(self, image_input: Any) -> int:
        """Counts botanical connected components to reject wide multi-leaf canopies."""
        try:
            import numpy as np
            import scipy.ndimage as ndi
            from PIL import Image

            if isinstance(image_input, bytes):
                im = Image.open(io.BytesIO(image_input)).convert("RGB")
            elif isinstance(image_input, Image.Image):
                im = image_input.convert("RGB")
            else:
                return 0

            w, h = im.size
            if w < 16 or h < 16:
                return 0

            scale = min(1.0, 512.0 / max(w, h))
            sw, sh = max(int(w * scale), 16), max(int(h * scale), 16)
            small_im = im.resize((sw, sh), Image.Resampling.BILINEAR) if scale < 1.0 else im
            s_arr = np.array(small_im, dtype=np.float32)
            sr, sg, sb = s_arr[:, :, 0], s_arr[:, :, 1], s_arr[:, :, 2]
            denom = sr + sg + sb + 1e-6
            exg = (2.0 * sg - sr - sb) / denom
            mx = np.maximum(sr, np.maximum(sg, sb))
            mn = np.minimum(sr, np.minimum(sg, sb))
            sat = (mx - mn) / (mx + 1e-6)
            is_soil_or_bark = (sr > sg * 1.15) & (sr - sg > 12) & (exg < 0.02)
            green = (exg > 0.03) & (~is_soil_or_bark)
            yellow = (sat > 0.18) & (sg > sb * 1.05) & (sg > 40) & (sr < sg * 1.25) & (~is_soil_or_bark)
            cleaned = ndi.binary_opening(green | yellow, structure=np.ones((3, 3)))
            cleaned = ndi.binary_closing(cleaned, structure=np.ones((5, 5)))
            _, num_features = ndi.label(cleaned)
            return int(num_features)
        except Exception:
            return 0

    def load_model(self):
        """Loads the PyTorch MobileNetV3-Small model with trained weights into CPU memory."""
        if self._model is not None:
            return self._model

        if not self.is_checkpoint_available():
            raise FileNotFoundError(f"Trained checkpoint not found at: {self.checkpoint_path}")

        try:
            import torch
            import torch.nn as nn
            from torchvision import models

            logger.info(f"Loading trained model checkpoint from {self.checkpoint_path}...")
            checkpoint = torch.load(self.checkpoint_path, map_location="cpu", weights_only=False)

            state_dict = checkpoint.get("model_state_dict", checkpoint)
            num_classes = len(self._class_names)
            if isinstance(state_dict, dict) and "classifier.3.weight" in state_dict:
                num_classes = int(state_dict["classifier.3.weight"].shape[0])

            if num_classes == 2:
                self._is_binary = True
                self._class_names = list(BINARY_CLASS_NAMES)
                self._temperature = 1.0
                self._energy_threshold = settings.ENERGY_OOD_THRESHOLD
            else:
                self._is_binary = False
                self._temperature = DEFAULT_CALIBRATION_TEMPERATURE
                self._energy_threshold = -8.5

            model = models.mobilenet_v3_small(weights=None)
            model.classifier[3] = nn.Linear(model.classifier[3].in_features, num_classes)
            model.load_state_dict(state_dict)
            model.eval()
            self._model = model
            logger.info(f"✓ MobileNetV3-Small model successfully loaded ({len(self._class_names)} classes).")
            return self._model
        except Exception as e:
            logger.error(f"Failed to load checkpoint at {self.checkpoint_path}: {e}")
            raise RuntimeError(f"Corrupted or incompatible model checkpoint: {e}")

    def preprocess_image(self, image_input: Any):
        """Converts raw image bytes or PIL.Image to an RGB normalized tensor (1, 3, 224, 224)."""
        from PIL import Image

        try:
            if isinstance(image_input, bytes):
                img = Image.open(io.BytesIO(image_input)).convert("RGB")
            elif isinstance(image_input, Image.Image):
                img = image_input.convert("RGB")
            else:
                raise TypeError(f"Unsupported image input type: {type(image_input)}")
            transform = self._get_eval_transforms()
            tensor = transform(img).unsqueeze(0)
            return tensor
        except Exception as e:
            raise ValueError(f"Failed to decode or preprocess image: {e}")

    def preprocess_image_bytes(self, image_bytes: bytes):
        """Converts raw image bytes to an RGB normalized tensor (1, 3, 224, 224). (Backward compatibility)"""
        return self.preprocess_image(image_bytes)

    def parse_class_label(self, raw_label: str) -> Tuple[str, str, bool]:
        """Parses 'Crop___Condition' or binary 'HEALTHY'/'SICK' into (plant_species, disease_condition, is_healthy)."""
        if raw_label == "HEALTHY":
            return "Leaf Specimen", "Healthy Foliage (No Pathogen Detected)", True
        if raw_label == "SICK":
            return "Leaf Specimen", "Diseased / Unhealthy Foliage", False

        if "___" in raw_label:
            species_raw, disease_raw = raw_label.split("___", 1)
        else:
            species_raw, disease_raw = "Plant Specimen", raw_label

        species = species_raw.replace("_", " ").strip()
        disease = disease_raw.replace("_", " ").strip()
        is_healthy = "healthy" in disease.lower()

        display_disease = "Healthy Foliage (No Pathogen Detected)" if is_healthy else disease
        return species, display_disease, is_healthy

    def _predict_with_gemini(self, image_input: Any, language: str = "en") -> Dict[str, Any]:
        """Executes primary inference using Gemini 1.5 Flash and maps to LeafLens response schema."""
        from PIL import Image
        from app.services.gemini_service import diagnose_leaf_or_fruit

        if isinstance(image_input, bytes):
            img_bytes = image_input
            quality_result = quality_validator.validate(img_bytes)
        elif isinstance(image_input, Image.Image):
            quality_result = quality_validator.validate_image(image_input)
            buf = io.BytesIO()
            image_input.convert("RGB").save(buf, format="JPEG", quality=95)
            img_bytes = buf.getvalue()
        else:
            raise TypeError(f"Unsupported image input type: {type(image_input)}")

        if not quality_result.passes_quality_gate:
            return {
                "model_status": "active",
                "prediction_available": True,
                "model_version": "gemini-3.8-flash",
                "prediction": None,
                "predicted_class": None,
                "plant_species": "Unverified Specimen",
                "diagnosis": "Unverified",
                "is_healthy": None,
                "confidence": 0.0,
                "confidence_pct": "0.00%",
                "calibrated_confidence": 0.0,
                "confidence_margin": 0.0,
                "confidence_tier": "low",
                "outcome": "POOR_IMAGE_QUALITY",
                "safety_verdict": "REJECTED",
                "user_message": quality_result.user_message or "Image quality is insufficient. Please take a clearer photo with good lighting.",
                "quality_assessment": quality_result.model_dump(),
                "top_predictions": [],
                "top_alternatives": [],
                "inference_device": "gemini-api",
                "disclaimer": "Powered by Gemini 1.5 Flash botanical vision.",
                "severity_assessment": None,
                "segmentation_available": False,
            }

        g_res = diagnose_leaf_or_fruit(img_bytes, language=language)
        status_str = str(g_res.get("status") or "NOT_A_PLANT").upper().strip()
        crop = str(g_res.get("crop") or "Unknown").strip()
        disease = g_res.get("disease")
        model_used = str(g_res.get("model_used") or "gemini-3.8-flash")

        # Safely parse LLM self-reported confidence (NOT statistically calibrated probability)
        raw_conf = g_res.get("confidence")
        conf_valid = False
        conf_pct_num = 0.0
        if raw_conf is not None and not isinstance(raw_conf, bool):
            try:
                parsed_conf = float(raw_conf)
                if 0.0 <= parsed_conf <= 100.0:
                    conf_pct_num = parsed_conf
                    conf_valid = True
            except (TypeError, ValueError):
                conf_valid = False
        conf_norm = round(conf_pct_num / 100.0, 4)

        actions = g_res.get("actions") or []
        maintenance = g_res.get("maintenance") or []
        recovery = g_res.get("recovery") or []
        medicine_plan = g_res.get("medicine_plan") or []
        medicine_summary = g_res.get("medicine_summary") or ""
        expert_advice_needed = bool(g_res.get("expert_advice_needed", False))
        why = g_res.get("why") or ""
        voice_summary = g_res.get("voice_summary") or ""
        db_verified = bool(g_res.get("db_verified", False))
        db_source = g_res.get("db_source")
        symptoms_from_db = g_res.get("symptoms_from_db")
        plant_profile = g_res.get("plant_profile")
        verified_fields = g_res.get("verified_fields") or []
        safety_flagged = bool(g_res.get("safety_flagged", False))

        if status_str == "NOT_A_PLANT":
            return {
                "model_status": "active",
                "prediction_available": True,
                "model_version": model_used,
                "prediction": None,
                "crop": crop,
                "disease": disease,
                "why": why,
                "advice": actions,
                "actions": actions,
                "maintenance": [],
                "recovery": [],
                "medicine_plan": [],
                "medicine_summary": "",
                "expert_advice_needed": False,
                "voice_summary": voice_summary,
                "db_verified": False,
                "db_source": None,
                "symptoms_from_db": None,
                "plant_profile": None,
                "verified_fields": [],
                "safety_flagged": False,
                "predicted_class": "NOT_A_PLANT",
                "plant_species": crop,
                "diagnosis": "Not a Plant",
                "is_healthy": False,
                "confidence": conf_norm,
                "confidence_pct": f"{conf_pct_num:.0f}%",
                "calibrated_confidence": None,
                "confidence_margin": None,
                "confidence_tier": "low",
                "outcome": "NOT_A_PLANT",
                "safety_verdict": "REJECTED",
                "user_message": "Please upload a plant, fruit, or vegetable.",
                "top_predictions": [],
                "top_alternatives": [],
                "inference_device": "gemini-api",
                "disclaimer": "Powered by Gemini Vision botanical analysis.",
                "severity_assessment": None,
                "segmentation_available": False,
            }

        is_healthy = status_str == "HEALTHY"
        display_disease = disease or ("Healthy Foliage" if is_healthy else "Plant Disease")
        disease_low = str(disease or "").strip().lower()
        is_ambiguous_disease = (not is_healthy) and any(
            tok in disease_low
            for tok in ("uncertain", "unknown", "possible", "maybe", "unclear", " or ", "/")
        )

        # BUG-7: Explicit Zero-Guess uncertainty/rejection policy for uncalibrated Gemini confidence.
        # Thresholds align with existing constants (LOW=0.50, HIGH=0.70):
        #   - missing/invalid or < 50%  -> LOW_CONFIDENCE (REJECTED)
        #   - 50%..69% or ambiguous     -> AMBIGUOUS_RESULT (REJECTED)
        #   - >= 70% and unambiguous    -> HIGH_CONFIDENCE (ACCEPTED)
        # NOTE: Gemini self-reported confidence is NOT statistically calibrated.
        if (not conf_valid) or conf_norm < LOW_CONFIDENCE_THRESHOLD:
            outcome = "LOW_CONFIDENCE"
            safety_verdict = "REJECTED"
            prediction_label = None
            confidence_tier = "low"
            expert_advice_needed = True
            user_message = (
                "Unable to identify reliably. Please capture a clearer close-up leaf photo in good daylight."
            )
            top_predictions = []
        elif conf_norm < HIGH_CONFIDENCE_THRESHOLD or is_ambiguous_disease:
            outcome = "AMBIGUOUS_RESULT"
            safety_verdict = "REJECTED"
            prediction_label = None
            confidence_tier = "moderate"
            expert_advice_needed = True
            user_message = (
                "Multiple possible matches or uncertain diagnosis detected. Please retake a clearer photo or consult KVK / agricultural officer."
            )
            top_predictions = []
        else:
            outcome = "HIGH_CONFIDENCE"
            safety_verdict = "ACCEPTED"
            prediction_label = "HEALTHY" if is_healthy else "SICK"
            confidence_tier = "high"
            user_message = f"{crop}: {display_disease}"
            top_predictions = [
                {
                    "rank": 1,
                    "class_name": f"{crop}___{display_disease}",
                    "species": crop,
                    "condition": display_disease,
                    "is_healthy": is_healthy,
                    "confidence": conf_norm,
                    "confidence_pct": f"{conf_pct_num:.0f}%",
                }
            ]

        return {
            "model_status": "active",
            "prediction_available": True,
            "model_version": model_used,
            "prediction": prediction_label,
            "crop": crop,
            "disease": disease,
            "why": why,
            "advice": actions,
            "actions": actions,
            "maintenance": maintenance,
            "recovery": recovery,
            "medicine_plan": medicine_plan,
            "medicine_summary": medicine_summary,
            "expert_advice_needed": expert_advice_needed,
            "voice_summary": voice_summary,
            "db_verified": db_verified,
            "db_source": db_source,
            "symptoms_from_db": symptoms_from_db,
            "plant_profile": plant_profile,
            "verified_fields": verified_fields,
            "safety_flagged": safety_flagged,
            "predicted_class": prediction_label,
            "plant_species": crop,
            "diagnosis": display_disease,
            "is_healthy": is_healthy,
            "confidence": conf_norm,
            "confidence_pct": f"{conf_pct_num:.0f}%",
            "calibrated_confidence": None,
            "confidence_margin": None,
            "confidence_tier": confidence_tier,
            "outcome": outcome,
            "safety_verdict": safety_verdict,
            "user_message": user_message,
            "warning": quality_result.warning,
            "quality_assessment": quality_result.model_dump(),
            "top_predictions": top_predictions,
            "top_alternatives": [],
            "inference_device": "gemini-api",
            "disclaimer": (
                "Powered by Gemini Vision botanical analysis. "
                "Note: confidence is uncalibrated LLM self-report, not statistical probability."
            ),
            "severity_assessment": None,
            "segmentation_available": False,
        }

    def predict(self, image_input: Any, top_k: int = 5, language: str = "en") -> Dict[str, Any]:
        """
        Runs primary Gemini Vision inference if GEMINI_API_KEY is configured,
        falling back to the local PyTorch MobileNetV3-Small pipeline otherwise.
        """
        if not self._custom_checkpoint:
            from app.services.gemini_service import is_gemini_configured
            if is_gemini_configured():
                try:
                    return self._predict_with_gemini(image_input, language=language)
                except Exception as gem_exc:
                    logger.error(f"Gemini inference failed ({type(gem_exc).__name__}): {gem_exc}")
                    raise ServiceUnavailableError(
                        "AI service is temporarily busy. Please try again."
                    ) from gem_exc

        if not self.is_checkpoint_available():
            return {
                "model_status": "awaiting_trained_checkpoint",
                "message": "AI inference engine is initialized. Awaiting trained MobileNetV3 checkpoint.",
                "checkpoint_path": str(self.checkpoint_path),
                "prediction_available": False,
                "supported_classes": len(self._class_names),
            }

        try:
            import torch
            import torch.nn.functional as F
            from PIL import Image

            # 1. Pre-Inference Input Quality & OOD Audit
            if isinstance(image_input, bytes):
                quality_result = quality_validator.validate(image_input)
            elif isinstance(image_input, Image.Image):
                quality_result = quality_validator.validate_image(image_input)
            else:
                raise TypeError(f"Unsupported image input type: {type(image_input)}")

            model = self.load_model()
            input_tensor = self.preprocess_image(image_input)

            with torch.inference_mode():
                logits = model(input_tensor)
                raw_probs = F.softmax(logits, dim=1).squeeze(0)
                cal_probs = F.softmax(logits / self._temperature, dim=1).squeeze(0)

                # Energy-based OOD metric: E(x) = -T * logsumexp(z / T)
                energy_score = float(-self._temperature * torch.logsumexp(logits / self._temperature, dim=1).item())

                k_limit = min(top_k, len(self._class_names))
                topk_probs, topk_indices = torch.topk(cal_probs, k=k_limit)
                topk_probs = topk_probs.tolist()
                topk_indices = topk_indices.tolist()

                raw_topk_probs = torch.topk(raw_probs, k=k_limit)[0].tolist()

            top_idx = topk_indices[0]
            top_prob = topk_probs[0]
            raw_top_prob = raw_topk_probs[0]
            raw_class = self._class_names[top_idx]
            species, disease, is_healthy = self.parse_class_label(raw_class)

            # Margin between top-1 and top-2
            margin = round(topk_probs[0] - topk_probs[1], 4) if len(topk_probs) > 1 else round(topk_probs[0], 4)

            # Build full structured list of top predictions
            top_predictions = []
            for rank, (prob, idx) in enumerate(zip(topk_probs, topk_indices), start=1):
                c_name = self._class_names[idx]
                c_species, c_disease, c_healthy = self.parse_class_label(c_name)
                top_predictions.append({
                    "rank": rank,
                    "class_name": c_name,
                    "species": c_species,
                    "condition": c_disease,
                    "is_healthy": c_healthy,
                    "confidence": round(prob, 4),
                    "confidence_pct": f"{prob * 100:.2f}%",
                })

            # Canopy multi-component check (reject wide multi-leaf canopies > MAX_CANOPY_COMPONENTS unless Gemini is active)
            from app.services.gemini_service import is_gemini_configured
            canopy_components = 0 if is_gemini_configured() else self._count_canopy_components(image_input)

            # Zero-Guessing Gating Logic
            if quality_result.rejection_outcome == "POOR_IMAGE_QUALITY":
                outcome = "POOR_IMAGE_QUALITY"
                safety_verdict = "REJECTED"
                user_message = quality_result.user_message or "Image quality is insufficient. Please take a clearer photo with good lighting."
            elif quality_result.is_ood or energy_score > self._energy_threshold:
                outcome = "UNKNOWN_OBJECT"
                safety_verdict = "REJECTED"
                user_message = "This image does not appear to match the supported plant or fruit categories."
            elif canopy_components > settings.MAX_CANOPY_COMPONENTS:
                outcome = "CANOPY_COMPONENTS"
                safety_verdict = "REJECTED"
                user_message = "Photo shows many leaves. Please move closer to a single leaf and retake."
            elif margin < MINIMUM_MARGIN_THRESHOLD and top_prob >= LOW_CONFIDENCE_THRESHOLD:
                outcome = "AMBIGUOUS_RESULT"
                safety_verdict = "REJECTED"
                user_message = "Multiple possible matches detected. Please try another image."
            elif top_prob < LOW_CONFIDENCE_THRESHOLD:
                outcome = "LOW_CONFIDENCE"
                safety_verdict = "REJECTED"
                user_message = "Unable to identify reliably. Please capture another clear image."
            elif top_prob >= HIGH_CONFIDENCE_THRESHOLD and margin >= MINIMUM_MARGIN_THRESHOLD:
                outcome = "HIGH_CONFIDENCE"
                safety_verdict = "ACCEPTED"
                user_message = f"Analysis complete: {species} verified with {disease}."
            else:
                outcome = "LOW_CONFIDENCE"
                safety_verdict = "REJECTED"
                user_message = "Unable to identify reliably. Please capture another clear image."

            confidence_category = "high" if outcome == "HIGH_CONFIDENCE" else ("moderate" if top_prob >= 0.50 else "low")

            return {
                "model_status": "active",
                "prediction_available": True,
                "model_version": "mobilenetv3_small_v1",
                "prediction": ("HEALTHY" if is_healthy else "SICK") if safety_verdict == "ACCEPTED" else None,
                "predicted_class": raw_class,
                "plant_species": species,
                "diagnosis": disease,
                "is_healthy": is_healthy,
                "confidence": round(top_prob, 4),
                "confidence_pct": f"{top_prob * 100:.2f}%",
                "raw_confidence": round(raw_top_prob, 4),
                "calibrated_confidence": round(top_prob, 4),
                "confidence_margin": margin,
                "confidence_tier": confidence_category,
                "calibration_temperature": self._temperature,
                "outcome": outcome,
                "safety_verdict": safety_verdict,
                "user_message": user_message,
                "warning": quality_result.warning if safety_verdict == "ACCEPTED" else None,
                "quality_assessment": quality_result.model_dump(),
                "ood_assessment": {
                    "is_ood": quality_result.is_ood or energy_score > self._energy_threshold or canopy_components > settings.MAX_CANOPY_COMPONENTS,
                    "energy_score": round(energy_score, 4),
                    "energy_threshold": self._energy_threshold,
                    "canopy_components": canopy_components,
                    "excess_green_fraction": quality_result.excess_green_fraction,
                },
                "top_predictions": top_predictions,
                "top_alternatives": top_predictions[1:],  # Preserved for backward compatibility
                "inference_device": "cpu",
                "disclaimer": (
                    "Predictions reflect MobileNetV3-Small categorical classification. "
                    "Zero-Guessing safety rules enforced: Ambiguous, blurry, or low-confidence inputs are rejected. "
                    "Lesion localization or pixel-level damage segmentation is not implemented; "
                    "classification confidence does not represent disease severity."
                ),
                "severity_assessment": None,
                "segmentation_available": False,
            }
        except Exception as e:
            logger.error(f"Inference execution failed: {e}")
            raise


# Global singleton instance
classifier_service = PlantClassifierService()
