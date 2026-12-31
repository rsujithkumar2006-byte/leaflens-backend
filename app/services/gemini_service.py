"""
LeafLens AI — Gemini Vision Service
Provides primary plant/fruit/vegetable diagnosis and non-plant rejection using Gemini Vision.
Includes:
  - Bounded retry, exponential backoff + jitter, Retry-After, timeout & concurrency semaphore
    (reusing shared helpers from chat_service.py — zero duplicate retry code)
  - Honest db_verified semantics (never marks ungrounded Gemini text as db_verified)
  - Deterministic server-side treatment safety sanitizer (dosages, brands, 100% cure claims)
Loads GEMINI_API_KEY from environment or backend/.env.
"""
import io
import json
import logging
import os
import re
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from dotenv import load_dotenv
from PIL import Image

logger = logging.getLogger("LeafLensGemini")

_BACKEND_ENV_PATH = Path(__file__).resolve().parent.parent.parent / ".env"
if _BACKEND_ENV_PATH.exists():
    load_dotenv(dotenv_path=_BACKEND_ENV_PATH, override=False)

CANDIDATE_MODELS = ["gemini-3.8-flash", "gemini-1.5-flash", "gemini-1.5-pro"]

# Deterministic safety patterns (never block legitimate non-dosage numbers like "6 hours sunlight")
_DOSAGE_PATTERN = re.compile(
    r"\b\d+(?:\.\d+)?\s*(?:ml|mL|g|gm|gms|grams?|kg|l|L|litre|liter|ppm|tbsp|tsp)\s*(?:/|per)\s*(?:l|L|litre|liter|ha|acre|tank|pump|10l|15l|water)\b"
    r"|\b\d+(?:\.\d+)?%\s*(?:EC|WP|SC|WG|SL|WDG|SP|solution|spray)\b",
    flags=re.IGNORECASE,
)

_CURE_PROMISE_PATTERN = re.compile(
    r"\b(?:100%\s*(?:cure|cured|guaranteed|effective)|guaranteed\s+cure|completely\s+cures?\s+permanently|permanently\s+cured?)\b"
    r"|100%\s*குணமாகும்|உறுதியாகக்?\s*குணமாகும்",
    flags=re.IGNORECASE,
)

# Common commercial pesticide/fungicide brand names that should not be prescribed unverified
_BRAND_PATTERN = re.compile(
    r"\b(?:Roundup|Bavistin|Ridomil|Coragen|Confidor|Amistar|Dithane|SAAF|Tata\s+Mida|Syngenta|Bayer|Indofil\s+M-45|Monocrotophos)\b",
    flags=re.IGNORECASE,
)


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


def sanitize_treatment_text(text: str, is_tamil: bool = False) -> Tuple[str, bool]:
    """
    Deterministic server-side safety filter for treatment/recommendation text.
    Redacts unsupported chemical dosages (ml/L, g/L, ppm, % EC/WP), commercial
    brand names, and guaranteed 100% cure claims. Does NOT invent replacement dosages
    and preserves legitimate agricultural numbers (e.g., '6 hours sunlight').
    """
    if not text or not isinstance(text, str):
        return "", False

    flagged = False
    cleaned = text
    kvk_note = (
        "(லேபிள் மற்றும் உள்ளூர் வேளாண் அதிகாரி / KVK ஆலோசனைப்படி மட்டும்)"
        if is_tamil
        else "(follow official product label and consult local agricultural officer / KVK)"
    )

    if _DOSAGE_PATTERN.search(cleaned):
        flagged = True
        cleaned = _DOSAGE_PATTERN.sub(
            "[dosage removed — follow label / KVK]" if not is_tamil else "[அளவு நீக்கப்பட்டது — KVK / லேபிள் பார்க்கவும்]",
            cleaned,
        )

    if _BRAND_PATTERN.search(cleaned):
        flagged = True
        cleaned = _BRAND_PATTERN.sub(
            "[brand removed — ask KVK for approved option]" if not is_tamil else "[பிராண்ட் பெயர் நீக்கப்பட்டது — KVK-ஐ அணுகவும்]",
            cleaned,
        )

    if _CURE_PROMISE_PATTERN.search(cleaned):
        flagged = True
        cleaned = _CURE_PROMISE_PATTERN.sub(
            "may recover with proper care" if not is_tamil else "சரியான பராமரிப்பால் குணமடைய வாய்ப்புள்ளது",
            cleaned,
        )

    if flagged and "kvk" not in cleaned.lower():
        cleaned = f"{cleaned.strip()} {kvk_note}".strip()

    return cleaned, flagged


def _call_gemini_json_with_retry(
    contents: Any,
    api_key: str,
    label: str = "vision",
) -> Tuple[Dict[str, Any], str]:
    """
    Calls Gemini across CANDIDATE_MODELS with bounded retry, exponential backoff + jitter,
    Retry-After support, timeout, and concurrency semaphore (reusing chat_service helpers).
    Returns (parsed_json_dict, responding_model_name).
    """
    import google.generativeai as genai
    from app.services.chat_service import (
        GEMINI_REQUEST_TIMEOUT_SECONDS,
        MAX_RETRY_ATTEMPTS,
        _GEMINI_SEMAPHORE,
        _classify_gemini_error,
        _compute_backoff_delay,
        _extract_retry_after,
        _extract_status_code,
    )

    acquired = _GEMINI_SEMAPHORE.acquire(timeout=10.0)
    if not acquired:
        raise RuntimeError("AI service concurrency limit reached. Please retry shortly.")

    try:
        genai.configure(api_key=api_key)
        last_exc: Optional[Exception] = None
        last_model = ""

        for model_name in CANDIDATE_MODELS:
            last_model = model_name
            model = genai.GenerativeModel(model_name)

            for attempt in range(1, MAX_RETRY_ATTEMPTS + 1):
                t0 = time.monotonic()
                try:
                    response = model.generate_content(
                        contents,
                        request_options={"timeout": GEMINI_REQUEST_TIMEOUT_SECONDS},
                    )
                    parsed = _extract_json_payload(getattr(response, "text", "") or "{}")
                    elapsed_ms = int((time.monotonic() - t0) * 1000)
                    logger.info(
                        f"Gemini {label} success model={model_name} attempt={attempt} "
                        f"status=200 elapsed_ms={elapsed_ms}"
                    )
                    return parsed, model_name
                except Exception as exc:
                    elapsed_ms = int((time.monotonic() - t0) * 1000)
                    status_code = _extract_status_code(exc)
                    category = _classify_gemini_error(exc)
                    last_exc = exc
                    logger.warning(
                        f"Gemini {label} failure model={model_name} attempt={attempt}/{MAX_RETRY_ATTEMPTS} "
                        f"status={status_code} category={category} error_type={type(exc).__name__} "
                        f"elapsed_ms={elapsed_ms}"
                    )
                    if category == "permanent":
                        raise RuntimeError("AI service configuration error.") from exc
                    if category == "model_unavailable":
                        break
                    if attempt < MAX_RETRY_ATTEMPTS:
                        retry_after = _extract_retry_after(exc) if status_code == 429 else None
                        delay = _compute_backoff_delay(attempt - 1, retry_after=retry_after)
                        time.sleep(delay)

        logger.error(
            f"All Gemini {label} models failed (last_model='{last_model}', "
            f"error_type={type(last_exc).__name__ if last_exc else 'None'})"
        )
        raise last_exc if last_exc is not None else RuntimeError("All Gemini models failed.")
    finally:
        _GEMINI_SEMAPHORE.release()


def diagnose_leaf_or_fruit(image_bytes: bytes, language: str = "en") -> Dict[str, Any]:
    """
    Analyzes a plant leaf, fruit, or vegetable photograph using Gemini Vision.
    Returns normalized dict including maintenance, recovery, safe medicine guidance,
    accurate db_verified semantics, and server-side safety validation metadata.
    """
    api_key = get_gemini_api_key()
    if not api_key:
        raise RuntimeError("GEMINI_API_KEY is not configured.")

    img = Image.open(io.BytesIO(image_bytes)).convert("RGB")
    if max(img.size) > 1024:
        img.thumbnail((1024, 1024), Image.Resampling.LANCZOS)

    is_tamil = str(language).lower().startswith("ta")
    lang_label = "Tamil" if is_tamil else "English"

    prompt = (
        "You are a friendly expert agricultural botanist helping farmers.\n"
        "Analyze this image carefully.\n"
        "STRICT SAFETY RULES:\n"
        "- Never invent brand names or give exact chemical dosages (never write ml/L or g/L).\n"
        "- Never promise 100% cure; say the plant 'may recover with proper care'.\n"
        "- Prefer Organic and Biological/IPM options first. Mention Chemical only as a safe category/class with label & KVK/agricultural officer consultation warning.\n"
        "- If the image is NOT a plant, leaf, fruit, or vegetable: set status='NOT_A_PLANT', crop='Unknown', disease=null, actions=[], maintenance=[], recovery=[], medicine_plan=[], expert_advice_needed=false.\n"
        f"- If HEALTHY: tailor 'maintenance' to 3-4 steps SPECIFIC to the exact identified plant/crop (its specific sunlight hours, watering frequency/method, soil type/drainage, and nutrients/pruning needs). Never output generic repeated lines that fit every plant. Set recovery=[]; medicine_plan=[]; medicine_summary='No medicine needed. Follow maintenance care.'; expert_advice_needed=false. Write 'voice_summary' in {lang_label} starting with the identified plant name and sharing 2-3 specific care tips for that exact plant.\n"
        "- If SICK: set recovery to 3-4 steps to cure and develop/regrow the damaged plant; medicine_plan to 1-3 safe options (Organic/Biological first); if disease/crop is uncertain set medicine_plan=[] and expert_advice_needed=true; voice_summary clearly explains the problem, how to recover/develop the plant, and mentions the safe medicine option + safety note.\n"
        "- Explain 'why' in simple farmer-friendly words (under 25 words).\n"
        f"- Translate ALL text values (except medicine_plan.type which must stay exactly 'Organic', 'Biological', or 'Chemical') strictly into {lang_label}.\n"
        "Output STRICT JSON only matching this schema:\n"
        "{\n"
        '  "status": "HEALTHY" | "SICK" | "NOT_A_PLANT",\n'
        '  "crop": "string",\n'
        '  "disease": "string or null",\n'
        '  "confidence": 0-100,\n'
        '  "why": "string",\n'
        '  "actions": ["step1", "step2", "step3"],\n'
        '  "maintenance": ["step1", "step2", "step3", "step4"],\n'
        '  "recovery": ["step1", "step2", "step3", "step4"],\n'
        '  "medicine_plan": [\n'
        '    {\n'
        '      "type": "Organic" | "Biological" | "Chemical",\n'
        '      "name": "string",\n'
        '      "purpose": "string",\n'
        '      "how_to_use": "string",\n'
        '      "safety_note": "string"\n'
        '    }\n'
        '  ],\n'
        '  "medicine_summary": "string",\n'
        '  "expert_advice_needed": true | false,\n'
        '  "voice_summary": "string"\n'
        "}"
    )

    parsed, model_used = _call_gemini_json_with_retry([prompt, img], api_key, label="vision")

    status_raw = str(parsed.get("status", "NOT_A_PLANT")).upper().strip()
    if status_raw not in ("HEALTHY", "SICK", "NOT_A_PLANT"):
        logger.warning(f"Unexpected Gemini status '{status_raw}'; coercing to NOT_A_PLANT")
        status_raw = "NOT_A_PLANT"

    raw_conf = parsed.get("confidence", None)
    try:
        conf_val = float(raw_conf) if raw_conf is not None else 0.0
    except (TypeError, ValueError):
        conf_val = 0.0
    conf_val = max(0.0, min(100.0, conf_val))

    def _clean_list(raw_val: Any, limit: int = 4) -> List[str]:
        if not isinstance(raw_val, list):
            return []
        return [str(item).strip() for item in raw_val if str(item).strip()][:limit]

    default_safety = (
        "லேபிள் அறிவுரைப்படி பயன்படுத்தவும்; உள்ளூர் வேளாண் அதிகாரி / KVK-ஐ கலந்தாலோசிக்கவும்."
        if is_tamil
        else "Use as per label; consult local agricultural officer / KVK before spraying."
    )

    def _clean_medicine_plan(raw_val: Any) -> List[Dict[str, str]]:
        if not isinstance(raw_val, list):
            return []
        cleaned: List[Dict[str, str]] = []
        for item in raw_val[:3]:
            if not isinstance(item, dict):
                continue
            raw_type = str(item.get("type") or "Organic").strip().capitalize()
            if raw_type not in ("Organic", "Biological", "Chemical"):
                raw_type = "Organic"
            name = str(item.get("name") or "").strip()
            if not name:
                continue
            cleaned.append({
                "type": raw_type,
                "name": name,
                "purpose": str(item.get("purpose") or "").strip(),
                "how_to_use": str(item.get("how_to_use") or "").strip(),
                "safety_note": str(item.get("safety_note") or default_safety).strip(),
            })
        return cleaned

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
            "medicine_plan": [],
            "medicine_summary": "",
            "expert_advice_needed": False,
            "voice_summary": default_voice,
            "db_verified": False,
            "db_source": None,
            "symptoms_from_db": None,
            "plant_profile": None,
            "model_used": model_used,
            "verified_fields": [],
            "safety_flagged": False,
        }

    crop = str(parsed.get("crop") or "Unknown").strip()
    raw_disease = parsed.get("disease")
    disease = (
        None
        if raw_disease is None or str(raw_disease).strip().lower() in ("", "none", "null")
        else str(raw_disease).strip()
    )
    why = str(parsed.get("why") or "").strip()
    actions = _clean_list(parsed.get("actions"), limit=3)
    maintenance = _clean_list(parsed.get("maintenance"), limit=4)
    recovery = _clean_list(parsed.get("recovery"), limit=4)

    db_verified = False
    db_source: Optional[str] = None
    symptoms_from_db: Optional[List[str]] = None
    plant_profile: Optional[Dict[str, Any]] = None
    verified_fields: List[str] = []

    from app.services.supabase_service import (
        compact_rag_json,
        lookup_disease,
        lookup_disease_rag,
        lookup_healthy_care,
        lookup_plant_profile,
        normalize_text_list,
        resolve_plant,
    )

    resolved_plant = resolve_plant(crop)
    resolved_plant_id = resolved_plant.get("id") if resolved_plant else None
    if resolved_plant:
        plant_profile = {
            "english_name": resolved_plant.get("english_name"),
            "tamil_name": resolved_plant.get("tamil_name"),
            "scientific_name": resolved_plant.get("scientific_name"),
            "family": resolved_plant.get("family"),
            "category": resolved_plant.get("category"),
        }
        verified_fields.append("plant_profile")

    if status_raw == "HEALTHY":
        recovery = []
        medicine_plan: List[Dict[str, str]] = []
        medicine_summary = (
            "மருந்து தேவை இல்லை. பராமரிப்பு மட்டும் பின்பற்றவும்."
            if is_tamil
            else "No medicine needed. Follow maintenance care."
        )
        expert_advice_needed = False

        db_tips: List[str] = []
        if resolved_plant_id:
            profile_data = lookup_plant_profile(resolved_plant_id)
            if profile_data:
                g = profile_data.get("growing") or {}
                s = profile_data.get("soil") or {}
                ir = profile_data.get("irrigation") or {}
                nu = profile_data.get("nutrients") or {}
                for raw_tip in (
                    g.get("sunlight"),
                    ir.get("methods"),
                    s.get("drainage"),
                    nu.get("organic_inputs"),
                ):
                    tip = str(raw_tip or "").strip()
                    if tip and tip not in db_tips:
                        db_tips.append(tip)
                if db_tips:
                    db_source = str(profile_data.get("source") or resolved_plant.get("source") or "").strip() or None

        healthy_row = lookup_healthy_care(crop)
        if healthy_row:
            db_prev = normalize_text_list(healthy_row.get("prevention")) or []
            db_treat = normalize_text_list(healthy_row.get("treatment")) or []
            for tip in [*db_prev, *db_treat]:
                if tip and tip not in db_tips:
                    db_tips.append(tip)
            if db_tips and not db_source:
                db_source = str(healthy_row.get("source") or "").strip() or None

        # Only mark db_verified=True when actual DB tips were retrieved and used
        if db_tips:
            db_verified = True
            verified_fields.append("maintenance")
            merged: List[str] = list(db_tips)
            for tip in maintenance:
                if tip and tip not in merged:
                    merged.append(tip)
            maintenance = merged[:4]
    else:
        medicine_plan = _clean_medicine_plan(parsed.get("medicine_plan"))
        expert_advice_needed = bool(parsed.get("expert_advice_needed", False)) or len(medicine_plan) == 0
        medicine_summary = str(parsed.get("medicine_summary") or "").strip()

        disease_row = (
            lookup_disease_rag(resolved_plant_id, disease)
            if resolved_plant_id
            else None
        )
        if not disease_row:
            disease_row = lookup_disease(crop, disease)

        if disease_row:
            row_source = str(disease_row.get("source") or "").strip() or None
            symptoms_from_db = normalize_text_list(disease_row.get("symptoms"))
            if symptoms_from_db:
                verified_fields.append("symptoms_from_db")

            rag_context = compact_rag_json(disease_row, max_chars=1500)
            rag_prompt = (
                "Use ONLY this verified database info (do not invent treatments or dosages).\n"
                f"Generate strict JSON with keys `why`, `actions`, `recovery`, `medicine_plan`, "
                f"`medicine_summary`, `voice_summary`, `maintenance` strictly in {lang_label} "
                f"(keep `medicine_plan[].type` as 'Organic', 'Biological', or 'Chemical').\n"
                "Prefer Organic/Biological first; keep NO exact chemical dosage (no ml/L, no g/L); "
                "include KVK/agri officer safety note; never promise 100% cure.\n"
                f"DB info: {rag_context}"
            )
            rag_parsed: Optional[Dict[str, Any]] = None
            try:
                rag_parsed, rag_model = _call_gemini_json_with_retry(rag_prompt, api_key, label="rag")
                if rag_model:
                    model_used = rag_model
            except Exception as rag_exc:
                logger.warning(
                    f"Gemini RAG enrichment failed ({type(rag_exc).__name__}); "
                    "falling back to unverified Gemini Vision text with db_verified=False"
                )

            if isinstance(rag_parsed, dict):
                any_grounded = False
                rag_why = str(rag_parsed.get("why") or "").strip()
                if rag_why:
                    why = rag_why
                    verified_fields.append("why")
                    any_grounded = True
                rag_actions = _clean_list(rag_parsed.get("actions"), limit=3)
                if rag_actions:
                    actions = rag_actions
                    verified_fields.append("actions")
                    any_grounded = True
                rag_recovery = _clean_list(rag_parsed.get("recovery"), limit=4)
                if rag_recovery:
                    recovery = rag_recovery
                    verified_fields.append("recovery")
                    any_grounded = True
                rag_maintenance = _clean_list(rag_parsed.get("maintenance"), limit=4)
                if rag_maintenance:
                    maintenance = rag_maintenance
                    verified_fields.append("maintenance")
                    any_grounded = True
                rag_med = _clean_medicine_plan(rag_parsed.get("medicine_plan"))
                if rag_med:
                    medicine_plan = rag_med
                    verified_fields.append("medicine_plan")
                    expert_advice_needed = bool(rag_parsed.get("expert_advice_needed", expert_advice_needed))
                    any_grounded = True
                rag_med_sum = str(rag_parsed.get("medicine_summary") or "").strip()
                if rag_med_sum:
                    medicine_summary = rag_med_sum
                    any_grounded = True
                rag_voice = str(rag_parsed.get("voice_summary") or "").strip()
                if rag_voice:
                    parsed["voice_summary"] = rag_voice

                # Only mark db_verified=True if RAG enrichment genuinely grounded at least one field
                if any_grounded:
                    db_verified = True
                    db_source = row_source
            else:
                db_verified = False
                db_source = None

        if not medicine_summary:
            if medicine_plan:
                medicine_summary = (
                    f"பாதுகாப்பான விருப்பம்: {medicine_plan[0]['name']}. {default_safety}"
                    if is_tamil
                    else f"Safe option: {medicine_plan[0]['name']}. {default_safety}"
                )
            else:
                medicine_summary = default_safety

    voice_summary = str(parsed.get("voice_summary") or "").strip()
    if not voice_summary:
        if status_raw == "HEALTHY":
            care_tips = " ".join(maintenance[:3]) if maintenance else (actions[0] if actions else "")
            voice_summary = (
                f"{crop} ஆரோக்கியமாக உள்ளது. {why} {care_tips}".strip()
                if is_tamil
                else f"Your {crop} looks healthy. {why} {care_tips}".strip()
            )
        else:
            top_step = recovery[0] if recovery else (actions[0] if actions else "")
            label = disease or ("நோய்" if is_tamil else "disease")
            voice_summary = (
                f"{crop}-க்கு {label} பாதிப்பு உள்ளது. {why} {top_step} {medicine_summary}".strip()
                if is_tamil
                else f"Your {crop} shows {label}. {why} {top_step} {medicine_summary}".strip()
            )

    # BUG-8: Deterministic server-side treatment safety sanitization
    safety_flagged = False

    def _sanitize_str(val: str) -> str:
        nonlocal safety_flagged
        cleaned, flagged = sanitize_treatment_text(val, is_tamil=is_tamil)
        if flagged:
            safety_flagged = True
        return cleaned

    why = _sanitize_str(why)
    actions = [_sanitize_str(s) for s in actions]
    maintenance = [_sanitize_str(s) for s in maintenance]
    recovery = [_sanitize_str(s) for s in recovery]
    medicine_summary = _sanitize_str(medicine_summary)
    voice_summary = _sanitize_str(voice_summary)
    sanitized_plan: List[Dict[str, str]] = []
    for item in medicine_plan:
        sanitized_plan.append({
            "type": item["type"],
            "name": _sanitize_str(item["name"]),
            "purpose": _sanitize_str(item["purpose"]),
            "how_to_use": _sanitize_str(item["how_to_use"]),
            "safety_note": _sanitize_str(item["safety_note"]) or default_safety,
        })
    medicine_plan = sanitized_plan

    if safety_flagged:
        expert_advice_needed = True
        db_verified = False

    return {
        "status": status_raw,
        "crop": crop,
        "disease": disease,
        "confidence": conf_val,
        "why": why,
        "actions": actions,
        "maintenance": maintenance,
        "recovery": recovery,
        "medicine_plan": medicine_plan,
        "medicine_summary": medicine_summary,
        "expert_advice_needed": expert_advice_needed,
        "voice_summary": voice_summary,
        "db_verified": db_verified,
        "db_source": db_source if db_verified else None,
        "symptoms_from_db": symptoms_from_db,
        "plant_profile": plant_profile,
        "model_used": model_used,
        "verified_fields": verified_fields,
        "safety_flagged": safety_flagged,
    }
