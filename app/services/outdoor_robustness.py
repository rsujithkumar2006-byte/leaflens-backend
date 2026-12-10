"""
LeafLens AI — Outdoor Robustness & Botanical Leaf ROI Extraction Service
Implements connected-component leaf localization, contour extent validation,
and in-memory Zero-Guessing inference without lossy JPEG re-encoding.
Preserves production model checkpoints and calibration thresholds.
"""
import io
import os
import sys
from typing import Dict, Any, Optional, Tuple
from pydantic import BaseModel

# Ensure ML & scientific packages are accessible if not in local backend venv
CANDIDATE_SITE_PACKAGES = [
    r"D:\leafdataset\leaflens-venv\Lib\site-packages",
    r"C:\Users\rsuji\AppData\Local\Packages\PythonSoftwareFoundation.Python.3.11_qbz5n2kfra8p0\LocalCache\local-packages\Python311\site-packages",
]
for p in CANDIDATE_SITE_PACKAGES:
    if os.path.exists(p) and p not in sys.path:
        sys.path.append(p)

try:
    from PIL import Image
    import numpy as np
except ImportError:
    Image = None
    np = None

try:
    import scipy.ndimage as ndi
except ImportError:
    ndi = None

from app.core.config import settings
from app.services.quality_validator import quality_validator, QualityValidationResult
from app.services.classifier import classifier_service, DEFAULT_CALIBRATION_TEMPERATURE


class LeafROIResult(BaseModel):
    leaf_detected: bool = False
    leaf_area_fraction: float = 0.0
    num_features: int = 0
    bounding_box: Optional[Tuple[float, float, float, float]] = None  # (x_min, y_min, x_max, y_max) normalized
    cropped_roi_bytes: Optional[bytes] = None
    width: int = 0
    height: int = 0
    message: Optional[str] = None
    model_config = {"arbitrary_types_allowed": True}


class LeafROIDetector:
    """
    Detects and crops the primary leaf region using botanical chromaticity (ExG),
    connected-component analysis, and contour extent validation.
    Rejects scattered background textures (wood mulch, soil, gravel) from being
    interpreted as whole-image leaf regions.
    """
    def __init__(
        self,
        min_leaf_component_fraction: float = 0.085,  # Primary contiguous leaf must occupy >= 8.5%
        min_total_leaf_fraction: float = 0.10,       # Total leaf area >= 10%
        min_extent: float = 0.22,                   # Component compactness in bbox
        padding_ratio: float = 0.08,                # Contextual padding
        min_roi_dimension: int = 48,
        max_canopy_components: int = settings.MAX_CANOPY_COMPONENTS,
    ):
        self.min_leaf_component_fraction = min_leaf_component_fraction
        self.min_total_leaf_fraction = min_total_leaf_fraction
        self.min_extent = min_extent
        self.padding_ratio = padding_ratio
        self.min_roi_dimension = min_roi_dimension
        self.max_canopy_components = max_canopy_components

    def extract_leaf_roi(self, image_input: Any) -> Tuple[LeafROIResult, Optional[Any]]:
        """
        Extracts leaf ROI from image bytes or PIL.Image.
        Returns (LeafROIResult, cropped_pil_image).
        """
        if Image is None or np is None:
            return LeafROIResult(message="PIL or NumPy unavailable"), None

        try:
            if isinstance(image_input, bytes):
                im = Image.open(io.BytesIO(image_input)).convert("RGB")
            elif isinstance(image_input, Image.Image):
                im = image_input.convert("RGB")
            else:
                return LeafROIResult(message=f"Unsupported input type: {type(image_input)}"), None
        except Exception as e:
            return LeafROIResult(message=f"Image decoding failed: {e}"), None

        w, h = im.size
        
        # Fast downscaled mask computation for high-res mobile images
        scale = min(1.0, 512.0 / max(w, h))
        sw = max(int(w * scale), 16)
        sh = max(int(h * scale), 16)
        small_im = im.resize((sw, sh), Image.Resampling.BILINEAR) if scale < 1.0 else im
        small_area = sw * sh

        s_arr = np.array(small_im, dtype=np.float32)
        sr, sg, sb = s_arr[:, :, 0], s_arr[:, :, 1], s_arr[:, :, 2]

        denom = sr + sg + sb + 1e-6
        exg = (2.0 * sg - sr - sb) / denom
        mx = np.maximum(sr, np.maximum(sg, sb))
        mn = np.minimum(sr, np.minimum(sg, sb))
        sat = (mx - mn) / (mx + 1e-6)

        # Explicitly excludes soil/bark signature (r > 1.15 * g, r - g > 12, exg < 0.02)
        is_soil_or_bark = (sr > sg * 1.15) & (sr - sg > 12) & (exg < 0.02)
        green_mask = (exg > 0.03) & (~is_soil_or_bark)
        lesion_mask = (sat > 0.18) & (sg > sb * 1.05) & (sg > 40) & (sr < sg * 1.25) & (~is_soil_or_bark)
        plant_mask = green_mask | lesion_mask

        # Morphological noise cleanup
        if ndi is not None:
            cleaned = ndi.binary_opening(plant_mask, structure=np.ones((3, 3)))
            cleaned = ndi.binary_closing(cleaned, structure=np.ones((5, 5)))
            labeled, num_features = ndi.label(cleaned)
        else:
            cleaned = plant_mask
            labeled = None
            num_features = 1 if np.any(plant_mask) else 0

        if num_features == 0:
            return LeafROIResult(
                leaf_detected=False,
                leaf_area_fraction=0.0,
                num_features=0,
                message="No botanical plant foliage detected in image."
            ), None

        from app.services.gemini_service import is_gemini_configured
        if not is_gemini_configured() and num_features > self.max_canopy_components:
            return LeafROIResult(
                leaf_detected=False,
                leaf_area_fraction=round(float(np.sum(cleaned)) / small_area, 4),
                num_features=int(num_features),
                message="Photo shows many leaves. Please move closer to a single leaf and retake."
            ), None

        if ndi is not None and labeled is not None:
            sizes = ndi.sum(cleaned, labeled, range(1, num_features + 1))
            max_idx = int(np.argmax(sizes)) + 1
            max_size = float(sizes[max_idx - 1])
            total_plant_size = float(np.sum(sizes))
            max_comp_frac = max_size / small_area
            total_plant_frac = total_plant_size / small_area
        else:
            total_plant_size = float(np.sum(cleaned))
            max_comp_frac = total_plant_size / small_area
            total_plant_frac = max_comp_frac

        # Boundary check: Primary leaf component must occupy >= min_leaf_component_fraction
        if max_comp_frac < self.min_leaf_component_fraction or total_plant_frac < self.min_total_leaf_fraction:
            return LeafROIResult(
                leaf_detected=False,
                leaf_area_fraction=round(total_plant_frac, 4),
                message=f"Leaf specimen occupies insufficient frame area ({total_plant_frac:.1%} < {self.min_total_leaf_fraction:.1%}). Move closer to the leaf."
            ), None

        # Bounding box of significant leaf components
        if ndi is not None and labeled is not None:
            sig_component_ids = [i for i, sz in enumerate(sizes, 1) if sz >= max_size * 0.20]
            sig_mask = np.isin(labeled, sig_component_ids).astype(np.int32)
            slices = ndi.find_objects(sig_mask)
            valid_slices = [s for s in slices if s is not None]
            if not valid_slices:
                return LeafROIResult(
                    leaf_detected=False,
                    leaf_area_fraction=round(total_plant_frac, 4),
                    message="No contiguous leaf specimen could be framed."
                ), None
            y_min = min(s[0].start for s in valid_slices)
            y_max = max(s[0].stop for s in valid_slices)
            x_min = min(s[1].start for s in valid_slices)
            x_max = max(s[1].stop for s in valid_slices)
        else:
            rows = np.any(cleaned, axis=1)
            cols = np.any(cleaned, axis=0)
            y_min, y_max = np.where(rows)[0][[0, -1]]
            x_min, x_max = np.where(cols)[0][[0, -1]]

        comp_h = y_max - y_min
        comp_w = x_max - x_min
        extent = max_size / ((comp_h * comp_w) + 1e-6) if ndi is not None else 1.0

        # Reject porous web spanning full frame (e.g. wood mulch shavings)
        if (comp_w > sw * 0.80 and comp_h > sh * 0.80) and extent < self.min_extent:
            return LeafROIResult(
                leaf_detected=False,
                leaf_area_fraction=round(total_plant_frac, 4),
                message="Fragmented clutter detected without clear leaf specimen. Please isolate a single leaf."
            ), None

        # Map coordinates back to original full resolution
        scale_x = w / sw
        scale_y = h / sh

        orig_y0 = int(y_min * scale_y)
        orig_y1 = int(y_max * scale_y)
        orig_x0 = int(x_min * scale_x)
        orig_x1 = int(x_max * scale_x)

        pad_h = int((orig_y1 - orig_y0) * self.padding_ratio)
        pad_w = int((orig_x1 - orig_x0) * self.padding_ratio)

        y0 = max(0, orig_y0 - pad_h)
        y1 = min(h, orig_y1 + pad_h)
        x0 = max(0, orig_x0 - pad_w)
        x1 = min(w, orig_x1 + pad_w)

        roi_w = x1 - x0
        roi_h = y1 - y0

        if roi_w < self.min_roi_dimension or roi_h < self.min_roi_dimension:
            return LeafROIResult(
                leaf_detected=False,
                leaf_area_fraction=round(total_plant_frac, 4),
                message=f"Leaf region dimensions too small ({roi_w}x{roi_h}px)."
            ), None

        # In-Memory Crop (NO lossy JPEG re-encoding)
        roi_img = im.crop((x0, y0, x1, y1))

        return LeafROIResult(
            leaf_detected=True,
            leaf_area_fraction=round(total_plant_frac, 4),
            bounding_box=(round(x0 / w, 4), round(y0 / h, 4), round(x1 / w, 4), round(y1 / h, 4)),
            cropped_roi_bytes=None,  # Preserved in memory
            width=roi_w,
            height=roi_h,
            message="Leaf region successfully localized and extracted."
        ), roi_img


class OutdoorRobustClassifier:
    """
    Two-Stage Outdoor Inference Engine:
    1. Audits whole-image quality and OOD signatures.
    2. Extracts high-resolution Leaf ROI using spatial-contour localization.
    3. Runs calibrated Zero-Guessing inference on the leaf specimen in memory (no JPEG recompression).
    """
    def __init__(self):
        self.roi_detector = LeafROIDetector()

    def predict_outdoor(self, image_bytes: bytes, top_k: int = 5) -> Dict[str, Any]:
        # 1. Whole-Image Quality Audit
        full_quality = quality_validator.validate(image_bytes)
        
        # If the whole image is corrupt or marked as poor quality or OOD
        if not full_quality.is_valid_image or not full_quality.passes_quality_gate or full_quality.is_ood:
            outcome = full_quality.rejection_outcome or "POOR_IMAGE_QUALITY"
            return {
                "model_status": "active",
                "prediction_available": False,
                "outcome": outcome,
                "safety_verdict": "REJECTED",
                "user_message": full_quality.user_message or "The uploaded image could not be verified as a valid leaf.",
                "quality_assessment": full_quality.model_dump(),
                "roi_assessment": None,
            }

        # 2. Leaf ROI Extraction
        roi_result, cropped_pil = self.roi_detector.extract_leaf_roi(image_bytes)

        # If no leaf detected or leaf is too small / dispersed / wide canopy
        if not roi_result.leaf_detected:
            if roi_result.num_features > self.roi_detector.max_canopy_components:
                outcome = "CANOPY_COMPONENTS"
            else:
                outcome = full_quality.rejection_outcome or "UNKNOWN_OBJECT"
            user_msg = (
                roi_result.message or
                full_quality.user_message or
                "The leaf specimen is too small or distant. Please move closer so the leaf fills the camera view."
            )
            return {
                "model_status": "active",
                "prediction_available": False,
                "outcome": outcome,
                "safety_verdict": "REJECTED",
                "user_message": user_msg,
                "quality_assessment": full_quality.model_dump(),
                "roi_assessment": roi_result.model_dump(),
            }

        # 3. Predict on Leaf ROI In-Memory (NO JPEG lossy re-encoding)
        leaf_input = cropped_pil if cropped_pil is not None else image_bytes
        pred = classifier_service.predict(leaf_input, top_k=top_k)

        # Attach outdoor ROI metadata
        pred["roi_assessment"] = roi_result.model_dump()
        pred["outdoor_pipeline"] = "two_stage_roi_isolated_in_memory"

        return pred


outdoor_classifier = OutdoorRobustClassifier()
