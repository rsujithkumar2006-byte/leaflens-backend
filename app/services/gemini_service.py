"""
LeafLens AI — Gemini Vision Service
Provides primary plant/fruit/vegetable diagnosis and non-plant rejection using gemini-1.5-flash.
Loads GEMINI_API_KEY from environment or backend/.env.
"""
import io
import json
import logging
import os
import re
from pathlib import Path
from typing import Any, Dict, List

logger = logging.getLogger("LeafLensGemini")

from dotenv import load_dotenv
from PIL import Image

_BACKEND_ENV_PATH = Path(__file__).resolve().parent.parent.parent / ".env"
if _BACKEND_ENV_PATH.exists():
    load_dotenv(dotenv_path=_BACKEND_ENV_PATH, override=False)


def get_gemini_api_key() -> str:
    key = (os.getenv("GEMINI_API_KEY") or "").strip()
    if not key or key == "your_key_here":
        return ""
    return key


def is_gemini_configured() -> bool:
    return bool(get_gemini_api_key())


def _extract_json_payload(raw_text: str) -> Dict[str, Any]:
    text = (raw_text or "").strip()
    fence_match = re.search(r"```(?:json)?\s*(\{.*?\})\s*```", text, flags=re.DOTALL | re.IGNORECASE)
    if fence_match:
        text = fence_match.group(1).strip()
    else:
        brace_match = re.search(r"(\{.*\})", text, flags=re.DOTALL)
        if brace_match:
            text = brace_match.group(1).strip()
    return json.loads(text)


def diagnose_leaf_or_fruit(image_bytes: bytes, language: str = "en") -> Dict[str, Any]:
    """
    Analyzes a plant leaf, fruit, or vegetable photograph using Gemini 1.5 Flash.
    Returns normalized dict:
      {
        "status": "HEALTHY" | "SICK" | "NOT_A_PLANT",
        "crop": str,
        "disease": str,
        "confidence": float (0-100),
        "actions": List[str]
      }
    """
    api_key = get_gemini_api_key()
    if not api_key:
        raise RuntimeError("GEMINI_API_KEY is not configured.")

    import google.generativeai as genai

    genai.configure(api_key=api_key)

    img = Image.open(io.BytesIO(image_bytes)).convert("RGB")
    if max(img.size) > 1024:
        img.thumbnail((1024, 1024), Image.Resampling.LANCZOS)
    lang_label = "Tamil" if str(language).lower().startswith("ta") else "English"

    prompt = (
        "You are an expert agricultural botanist. Analyze this image.\n"
        "If it is NOT a plant, leaf, fruit, or vegetable, return status: 'NOT_A_PLANT'.\n"
        "If it is a plant/leaf, identify the disease (or say healthy).\n"
        "If it is a fruit/vegetable, check for freshness/rot.\n"
        "Provide 3 actionable steps for the farmer.\n"
        'Output strictly in JSON: { "status": "HEALTHY" | "SICK" | "NOT_A_PLANT", '
        '"crop": "Name", "disease": "Name or None", "confidence": 0-100, '
        '"actions": ["step1", "step2", "step3"] }.\n'
        f"Translate all text in JSON to {lang_label}."
    )

    candidate_models = ["gemini-3.8-flash", "gemini-1.5-flash", "gemini-1.5-pro"]
    parsed = None
    last_exc = None
    for model_name in candidate_models:
        try:
            model = genai.GenerativeModel(model_name)
            response = model.generate_content([prompt, img])
            parsed = _extract_json_payload(getattr(response, "text", "") or "{}")
            break
        except Exception as exc:
            last_exc = exc
            logger.warning(f"Gemini model '{model_name}' failed ({type(exc).__name__}): {exc}")

    if parsed is None:
        logger.error(f"All Gemini models failed; last error ({type(last_exc).__name__}): {last_exc}")
        raise last_exc

    status_raw = str(parsed.get("status", "NOT_A_PLANT")).upper().strip()
    if status_raw not in ("HEALTHY", "SICK", "NOT_A_PLANT"):
        status_raw = "NOT_A_PLANT"

    crop = str(parsed.get("crop") or ("Unknown" if status_raw != "NOT_A_PLANT" else "Not a Plant")).strip()
    disease = str(parsed.get("disease") or ("None" if status_raw == "HEALTHY" else "Unknown")).strip()
    try:
        conf_val = float(parsed.get("confidence", 0))
    except (TypeError, ValueError):
        conf_val = 0.0
    conf_val = max(0.0, min(100.0, conf_val))

    raw_actions = parsed.get("actions") or []
    actions: List[str] = [str(a).strip() for a in raw_actions if str(a).strip()][:3]

    return {
        "status": status_raw,
        "crop": crop,
        "disease": disease,
        "confidence": conf_val,
        "actions": actions,
    }
