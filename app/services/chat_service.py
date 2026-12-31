"""
LeafLens AI — RAG-Connected Agricultural AI Chatbot Service
Uses existing Supabase helpers + Gemini text models + optional Weather context.
Strictly enforces: <= 1500 char RAG context, last 6 history messages,
no torch fallback, no fabricated dosages/brands, honest db_verified vs ai_generated flag.
"""
import logging
import time
from typing import Any, Dict, List, Optional, Tuple

from app.services.classifier import ServiceUnavailableError
from app.services.gemini_service import get_gemini_api_key
from app.services.supabase_service import (
    _get_client,
    compact_rag_json,
    is_supabase_configured,
    lookup_disease_rag,
    lookup_plant_profile,
    resolve_plant,
)
from app.services.weather_service import TN_DISTRICTS, get_weather

logger = logging.getLogger("LeafLensChat")

WEATHER_KEYWORDS = (
    "weather",
    "rain",
    "temperature",
    "humidity",
    "forecast",
    "வானிலை",
    "மழை",
    "வெப்பநிலை",
    "ஈரப்பதம்",
)

CANDIDATE_MODELS = ["gemini-3.8-flash", "gemini-1.5-flash", "gemini-1.5-pro"]
CROP_CACHE_TTL_SECONDS = 10 * 60

# In-memory cache: (expires_at_monotonic, plants_rows, alias_rows)
_CROP_CACHE: Optional[Tuple[float, List[Dict[str, Any]], List[Dict[str, Any]]]] = None


def clear_crop_cache() -> None:
    """Clears the in-memory crop/alias cache (useful for unit tests)."""
    global _CROP_CACHE
    _CROP_CACHE = None


def _get_cached_crop_index() -> Tuple[List[Dict[str, Any]], List[Dict[str, Any]]]:
    """Fetches plants and plant_aliases once and caches in memory for 10 minutes."""
    global _CROP_CACHE
    now_mono = time.monotonic()
    if _CROP_CACHE is not None and now_mono < _CROP_CACHE[0]:
        return _CROP_CACHE[1], _CROP_CACHE[2]

    if not is_supabase_configured():
        return [], []

    try:
        client = _get_client()
        if client is None:
            return [], []

        plants_resp = (
            client.table("plants")
            .select("id,english_name,tamil_name,scientific_name,common_aliases")
            .execute()
        )
        plants_rows = list(getattr(plants_resp, "data", None) or [])

        try:
            aliases_resp = (
                client.table("plant_aliases")
                .select("plant_id,alias_text")
                .execute()
            )
            alias_rows = list(getattr(aliases_resp, "data", None) or [])
        except Exception as alias_exc:
            logger.warning(f"plant_aliases fetch skipped ({type(alias_exc).__name__}): {alias_exc}")
            alias_rows = []

        _CROP_CACHE = (now_mono + CROP_CACHE_TTL_SECONDS, plants_rows, alias_rows)
        return plants_rows, alias_rows
    except Exception as exc:
        logger.warning(f"Crop cache fetch failed ({type(exc).__name__}): {exc}")
        return [], []


def extract_crop_candidates(message: str) -> List[Any]:
    """
    Finds matching plant IDs whose name or alias (len >= 3) appears as a substring
    of the lowercased message. Ordered longest match first so e.g. 'tomato plant'
    beats 'tomato'.
    """
    norm_msg = (message or "").strip().lower()
    if len(norm_msg) < 3:
        return []

    plants_rows, alias_rows = _get_cached_crop_index()
    matches: List[Tuple[int, Any]] = []

    for row in plants_rows:
        pid = row.get("id")
        if pid is None:
            continue
        names: List[str] = []
        for field in ("english_name", "tamil_name", "scientific_name"):
            val = str(row.get(field) or "").strip().lower()
            if val:
                names.append(val)
        for alias in (row.get("common_aliases") or []):
            val = str(alias or "").strip().lower()
            if val:
                names.append(val)

        for term in names:
            if len(term) >= 3 and term in norm_msg:
                matches.append((len(term), pid))

    for alias_row in alias_rows:
        pid = alias_row.get("plant_id")
        term = str(alias_row.get("alias_text") or "").strip().lower()
        if pid is not None and len(term) >= 3 and term in norm_msg:
            matches.append((len(term), pid))

    # Prefer longest match first and deduplicate preserving order
    matches.sort(key=lambda item: item[0], reverse=True)
    ordered_ids: List[Any] = []
    for _, pid in matches:
        if pid not in ordered_ids:
            ordered_ids.append(pid)
    return ordered_ids


def _is_weather_question(message: str) -> bool:
    low = (message or "").lower()
    return any(kw in low for kw in WEATHER_KEYWORDS)


def _extract_district_from_message(message: str) -> Optional[str]:
    """Parses a Tamil Nadu district slug from free text (English, slug, or Tamil name)."""
    low = (message or "").strip().lower()
    if not low:
        return None
    for d in TN_DISTRICTS:
        slug = str(d.get("slug") or "").lower()
        name_en = str(d.get("name_en") or "").lower()
        name_ta = str(d.get("name_ta") or "").lower()
        if (name_en and name_en in low) or (slug and slug in low) or (name_ta and name_ta in low):
            return slug
    return None


def _default_suggested_questions(lang: str) -> List[str]:
    if lang == "ta":
        return [
            "தக்காளி ஆரம்பகால கருகல் நோயை இயற்கையாக எப்படி தடுப்பது?",
            "நெல் பயிருக்கு சரியான நீர்ப்பாசன முறை என்ன?",
            "இன்றைய மழை மற்றும் பூஞ்சை நோய் அபாயம் எப்படி உள்ளது?",
        ]
    return [
        "How do I prevent early blight in tomato organically?",
        "What is the best irrigation practice for paddy?",
        "How does today's rain affect fungal disease risk?",
    ]


def answer_agri_question(
    message: str,
    language: str = "en",
    district: Optional[str] = None,
    history: Optional[List[Dict[str, str]]] = None,
) -> Dict[str, Any]:
    api_key = get_gemini_api_key()
    if not api_key:
        raise ServiceUnavailableError("AI service is temporarily busy. Please try again.")

    norm_lang = "ta" if str(language).lower().startswith("ta") else "en"
    lang_label = "Tamil" if norm_lang == "ta" else "English"
    clean_message = (message or "").strip()

    # Cap chat history to last 6 messages
    trimmed_history = (history or [])[-6:]

    rag_bundle: Dict[str, Any] = {}
    sources: List[str] = []
    db_verified = False

    # 1. Optional weather context (accept explicit district OR parse from message)
    if _is_weather_question(clean_message):
        effective_district = (district or "").strip() or _extract_district_from_message(clean_message)
        if effective_district:
            try:
                w = get_weather(effective_district, norm_lang)
                cur = w.get("current") or {}
                risk = w.get("disease_risk_hint") or {}
                rag_bundle["weather"] = {
                    "district": w["district"]["name_ta"] if norm_lang == "ta" else w["district"]["name_en"],
                    "temp_c": cur.get("temp_c"),
                    "humidity_pct": cur.get("humidity_pct"),
                    "rain_prob_pct": cur.get("rain_probability_pct"),
                    "condition": cur.get("condition_ta") if norm_lang == "ta" else cur.get("condition_en"),
                    "disease_risk": risk.get("level"),
                }
                sources.append("Open-Meteo")
                db_verified = True
            except Exception as exc:
                logger.exception(
                    f"Chat weather lookup skipped for '{effective_district}' ({type(exc).__name__}): {str(exc)[:200]}"
                )

    # 2. Supabase RAG lookup (exact match first, then substring crop extraction fallback)
    resolved = resolve_plant(clean_message)
    pid: Any = None
    if resolved and resolved.get("id") is not None:
        pid = resolved["id"]
        rag_bundle["plant"] = {
            "english_name": resolved.get("english_name"),
            "tamil_name": resolved.get("tamil_name"),
            "scientific_name": resolved.get("scientific_name"),
        }
    else:
        candidates = extract_crop_candidates(clean_message)
        if candidates:
            pid = candidates[0]
            plants_rows, _ = _get_cached_crop_index()
            for row in plants_rows:
                if row.get("id") == pid:
                    rag_bundle["plant"] = {
                        "english_name": row.get("english_name"),
                        "tamil_name": row.get("tamil_name"),
                        "scientific_name": row.get("scientific_name"),
                    }
                    break

    if pid is not None:
        profile = lookup_plant_profile(pid)
        if profile:
            db_verified = True
            rag_bundle["profile"] = profile
            if profile.get("source"):
                sources.append(str(profile["source"]))

        disease_rag = lookup_disease_rag(pid, clean_message)
        if disease_rag:
            db_verified = True
            rag_bundle["disease"] = disease_rag
            if disease_rag.get("source"):
                sources.append(str(disease_rag["source"]))

    rag_context_str = compact_rag_json(rag_bundle, max_chars=1500) if rag_bundle else ""

    history_lines = "\n".join(
        f"{m.get('role', 'user')}: {str(m.get('content', ''))[:300]}"
        for m in trimmed_history
        if m.get("content")
    )

    system_prompt = (
        "You are a Tamil Nadu agricultural assistant.\n"
        f"Answer strictly in {lang_label}.\n"
        "Use ONLY the provided verified DB context when available; if not in DB, clearly state it is general AI advice "
        "and recommend confirming with a local agricultural officer / KVK.\n"
        "Never invent chemical dosages (no ml/L, no g/L), brand names, or unsupported numbers.\n"
        "Prefer organic, biological, and IPM methods first.\n"
        "Never promise 100% cure. Keep answers under 120 words, practical, and farmer-friendly."
    )

    full_prompt = (
        f"{system_prompt}\n\n"
        f"Verified context (JSON): {rag_context_str or 'NONE'}\n\n"
        f"Recent conversation:\n{history_lines or 'None'}\n\n"
        f"Farmer question: {clean_message}\n"
        "Answer:"
    )

    import google.generativeai as genai

    genai.configure(api_key=api_key)
    reply_text = ""
    last_model = ""
    last_exc: Optional[Exception] = None
    for idx, model_name in enumerate(CANDIDATE_MODELS):
        last_model = model_name
        try:
            model = genai.GenerativeModel(model_name)
            resp = model.generate_content(full_prompt)
            reply_text = (getattr(resp, "text", "") or "").strip()
            if reply_text:
                break
        except Exception as exc:
            last_exc = exc
            short_msg = str(exc)[:200]
            logger.warning(f"Chat model '{model_name}' failed ({type(exc).__name__}): {short_msg}")
            if idx < len(CANDIDATE_MODELS) - 1:
                delay = 2.0 if idx == 0 else 0.5
                time.sleep(delay)

    if not reply_text:
        err_type = type(last_exc).__name__ if last_exc else "EmptyResponse"
        err_msg = str(last_exc)[:200] if last_exc else "Model returned empty text"
        logger.exception(
            f"All Gemini chat models failed (last_model='{last_model}', error_type={err_type}): {err_msg}"
        )
        low_err = err_msg.lower()
        if any(tok in low_err for tok in ("429", "503", "resource_exhausted", "quota", "rate")):
            raise ServiceUnavailableError("AI service is temporarily busy. Please retry in 5 seconds.")
        raise ServiceUnavailableError("AI service is temporarily busy. Please try again.")

    # Deduplicate sources preserving order
    unique_sources: List[str] = []
    for s in sources:
        if s and s not in unique_sources:
            unique_sources.append(s)

    return {
        "reply": reply_text,
        "source_flag": "db_verified" if db_verified else "ai_generated",
        "sources": unique_sources,
        "suggested_questions": _default_suggested_questions(norm_lang),
    }
