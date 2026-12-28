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
    Analyzes a plant leaf, fruit, or vegetable photograph using Gemini Vision.
    Returns normalized dict:
      {
        "status": "HEALTHY" | "SICK" | "NOT_A_PLANT",
        "crop": str,
        "disease": str | None,
        "confidence": float (0-100),
        "why": str,
        "actions": List[str],
        "maintenance": List[str],
        "recovery": List[str],
        "voice_summary": str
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

    is_tamil = str(language).lower().startswith("ta")
    lang_label = "Tamil" if is_tamil else "English"

    prompt = (
        "You are a friendly expert agricultural botanist helping farmers.\n"
        "Analyze this image carefully.\n"
        "Rules:\n"
        "- If it is NOT a plant, leaf, fruit, or vegetable, return status: 'NOT_A_PLANT', crop: 'Unknown', disease: null, actions: [], maintenance: [], recovery: [].\n"
        "- If it is a plant/leaf, identify whether it is HEALTHY or SICK and name the disease (or null if healthy).\n"
        "- If it is a fruit/vegetable, check for freshness or visible rot/disease.\n"
        "- Explain 'why' in simple farmer-friendly words (under 25 words): why it looks healthy OR why this disease likely happened.\n"
        "- Provide 3 immediate 'actions' steps for the farmer.\n"
        "- For HEALTHY plants, provide 3 'maintenance' steps covering watering, sunlight, and soil care. For SICK plants, 'maintenance' may be [].\n"
        "- For SICK plants, provide 3 'recovery' steps covering recovery and prevention. For HEALTHY plants, 'recovery' may be [].\n"
        "- Never recommend specific unverified chemical dosages.\n"
        "- Write 'voice_summary' as 2-3 natural conversational sentences combining crop, status, why, and the top care/recovery step.\n"
        f"- Translate ALL text values in the JSON strictly into {lang_label}.\n"
        "Output STRICT JSON only matching this schema:\n"
        "{\n"
        '  "status": "HEALTHY" | "SICK" | "NOT_A_PLANT",\n'
        '  "crop": "string",\n'
        '  "disease": "string or null",\n'
        '  "confidence": 0-100,\n'
        '  "why": "string",\n'
        '  "actions": ["step1", "step2", "step3"],\n'
        '  "maintenance": ["step1", "step2", "step3"],\n'
        '  "recovery": ["step1", "step2", "step3"],\n'
        '  "voice_summary": "string"\n'
        "}"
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

    try:
        conf_val = float(parsed.get("confidence", 0))
    except (TypeError, ValueError):
        conf_val = 0.0
    conf_val = max(0.0, min(100.0, conf_val))

    def _clean_list(raw_val: Any) -> List[str]:
        if not isinstance(raw_val, list):
            return []
        return [str(item).strip() for item in raw_val if str(item).strip()][:3]

    if status_raw == "NOT_A_PLANT":
        default_why = "இது செடி அல்லது பழம் அல்ல." if is_tamil else "Not a plant or fruit."
        default_voice = (
            "இது செடி அல்ல. தயவுசெய்து ஒரு இலை படத்தை எடுக்கவும்."
            if is_tamil
            else "This is not a plant. Please upload a clear leaf photo."
        )
        return {
            "status": "NOT_A_PLANT",
            "crop": "Unknown",
            "disease": None,
            "confidence": conf_val,
            "why": default_why,
            "actions": [],
            "maintenance": [],
            "recovery": [],
            "voice_summary": default_voice,
        }

    crop = str(parsed.get("crop") or "Unknown").strip()
    raw_disease = parsed.get("disease")
    disease = None if raw_disease is None or str(raw_disease).strip().lower() in ("", "none", "null") else str(raw_disease).strip()
    why = str(parsed.get("why") or "").strip()
    actions = _clean_list(parsed.get("actions"))
    maintenance = _clean_list(parsed.get("maintenance"))
    recovery = _clean_list(parsed.get("recovery"))
    voice_summary = str(parsed.get("voice_summary") or "").strip()

    if not voice_summary:
        if status_raw == "HEALTHY":
            top_care = maintenance[0] if maintenance else (actions[0] if actions else "")
            voice_summary = (
                f"{crop} ஆரோக்கியமாக உள்ளது. {why} {top_care}".strip()
                if is_tamil
                else f"Your {crop} looks healthy. {why} {top_care}".strip()
            )
        else:
            top_step = recovery[0] if recovery else (actions[0] if actions else "")
            label = disease or ("நோய்" if is_tamil else "disease")
            voice_summary = (
                f"{crop}-க்கு {label} பாதிப்பு உள்ளது. {why} {top_step}".strip()
                if is_tamil
                else f"Your {crop} shows {label}. {why} {top_step}".strip()
            )

    return {
        "status": status_raw,
        "crop": crop,
        "disease": disease,
        "confidence": conf_val,
        "why": why,
        "actions": actions,
        "maintenance": maintenance,
        "recovery": recovery,
        "voice_summary": voice_summary,
    }
