"""
LeafLens AI — RAG-Connected Agricultural AI Chatbot Service
Uses existing Supabase helpers + Gemini text models + validated TN district weather context.
Strictly enforces:
  - <= 1500 char RAG context, last 6 history messages
  - Bounded retry with exponential backoff + jitter + Retry-After support
  - Transient vs permanent error classification (no retrying auth / bad request)
  - Concurrency limiter (Semaphore) to prevent retry storms
  - Never fabricates weather data or labels failed weather lookups as db_verified
  - No torch fallback, no fabricated dosages/brands, never exposes API keys
"""
import logging
import random
import re
import threading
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
from app.services.weather_service import (
    get_weather,
    resolve_district_slug,
    validate_weather_payload,
)

logger = logging.getLogger("LeafLensChat")

WEATHER_KEYWORDS = (
    "weather",
    "rain",
    "temperature",
    "humidity",
    "forecast",
    "climate",
    "வானிலை",
    "மழை",
    "வெப்பநிலை",
    "ஈரப்பதம்",
)

CANDIDATE_MODELS = ["gemini-3.8-flash", "gemini-1.5-flash", "gemini-1.5-pro"]
CROP_CACHE_TTL_SECONDS = 10 * 60

# Bounded retry & exponential backoff configuration
MAX_RETRY_ATTEMPTS = 3
INITIAL_RETRY_DELAY = 1.0
BACKOFF_MULTIPLIER = 2.0
MAX_RETRY_DELAY = 8.0
GEMINI_REQUEST_TIMEOUT_SECONDS = 30.0
MAX_CONCURRENT_GEMINI_CALLS = 4

_GEMINI_SEMAPHORE = threading.Semaphore(MAX_CONCURRENT_GEMINI_CALLS)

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
    """Delegates to the canonical district resolver (supports aliases & spelling variations)."""
    return resolve_district_slug(message)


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


def _extract_status_code(exc: Exception) -> Optional[int]:
    """Extracts an HTTP status code from exception attributes or message text if present."""
    for attr in ("code", "status_code"):
        val = getattr(exc, attr, None)
        if isinstance(val, int) and 100 <= val <= 599:
            return val
    resp = getattr(exc, "response", None)
    if resp is not None:
        val = getattr(resp, "status_code", None)
        if isinstance(val, int) and 100 <= val <= 599:
            return val
    match = re.search(r"\b(400|401|403|404|429|500|502|503|504)\b", str(exc))
    if match:
        return int(match.group(1))
    return None


def _extract_retry_after(exc: Exception) -> Optional[float]:
    """Extracts Retry-After seconds from HTTP 429 headers/attributes when available."""
    direct = getattr(exc, "retry_after", None)
    if direct is not None:
        try:
            return max(0.0, min(float(direct), MAX_RETRY_DELAY))
        except (TypeError, ValueError):
            pass

    resp = getattr(exc, "response", None)
    headers = getattr(resp, "headers", None) if resp is not None else None
    if headers:
        raw = headers.get("Retry-After") or headers.get("retry-after")
        if raw is not None:
            try:
                return max(0.0, min(float(raw), MAX_RETRY_DELAY))
            except (TypeError, ValueError):
                pass
    return None


def _classify_gemini_error(exc: Exception) -> str:
    """
    Classifies a Gemini SDK exception into:
      - 'permanent': auth / invalid API key / invalid request (do NOT retry)
      - 'model_unavailable': unsupported/missing model (skip to next fallback model)
      - 'transient': 503/502/504/429/timeout/connection (retry with backoff)
    """
    status_code = _extract_status_code(exc)
    exc_name = type(exc).__name__.lower()
    low_msg = str(exc).lower()

    if status_code in (401, 403, 400):
        return "permanent"
    if any(
        tok in low_msg or tok in exc_name
        for tok in (
            "api_key_invalid",
            "invalid api key",
            "unauthenticated",
            "permission_denied",
            "invalid_argument",
            "invalid request",
        )
    ):
        return "permanent"

    if status_code == 404 or any(
        tok in low_msg or tok in exc_name
        for tok in ("not_found", "is not found", "no longer available", "unsupported model")
    ):
        return "model_unavailable"

    if status_code in (429, 502, 503, 504):
        return "transient"
    if any(
        tok in low_msg or tok in exc_name
        for tok in (
            "resource_exhausted",
            "serviceunavailable",
            "service unavailable",
            "deadlineexceeded",
            "deadline exceeded",
            "timeout",
            "timed out",
            "connection",
            "rate limit",
            "quota",
            "overload",
            "temporarily unavailable",
        )
    ):
        return "transient"

    return "transient"


def _compute_backoff_delay(attempt_index: int, retry_after: Optional[float] = None) -> float:
    """Computes bounded exponential backoff delay (1s -> 2s -> 4s, max 8s) with jitter."""
    if retry_after is not None:
        return max(0.0, min(retry_after, MAX_RETRY_DELAY))
    base = min(INITIAL_RETRY_DELAY * (BACKOFF_MULTIPLIER ** attempt_index), MAX_RETRY_DELAY)
    jitter = random.uniform(0.0, base * 0.25)
    return min(base + jitter, MAX_RETRY_DELAY)


def _call_gemini_with_retry_and_fallback(full_prompt: str, api_key: str) -> str:
    """
    Calls Gemini across CANDIDATE_MODELS with bounded exponential backoff, jitter,
    Retry-After handling, transient/permanent error classification, and a concurrency
    semaphore to prevent retry storms.
    """
    import google.generativeai as genai

    acquired = _GEMINI_SEMAPHORE.acquire(timeout=10.0)
    if not acquired:
        logger.warning("Gemini concurrency limit reached; rejecting request with 503")
        raise ServiceUnavailableError("AI service is temporarily busy. Please retry in 5 seconds.")

    try:
        genai.configure(api_key=api_key)
        last_model = ""
        last_exc: Optional[Exception] = None
        saw_rate_limit = False

        for model_name in CANDIDATE_MODELS:
            last_model = model_name
            model = genai.GenerativeModel(model_name)

            for attempt in range(1, MAX_RETRY_ATTEMPTS + 1):
                t0 = time.monotonic()
                try:
                    resp = model.generate_content(
                        full_prompt,
                        request_options={"timeout": GEMINI_REQUEST_TIMEOUT_SECONDS},
                    )
                    reply_text = (getattr(resp, "text", "") or "").strip()
                    elapsed_ms = int((time.monotonic() - t0) * 1000)
                    logger.info(
                        f"Gemini chat success model={model_name} attempt={attempt} "
                        f"status=200 elapsed_ms={elapsed_ms}"
                    )
                    if reply_text:
                        return reply_text
                    # Empty response is treated as transient for retry
                    last_exc = RuntimeError("EmptyResponse from Gemini model")
                except Exception as exc:
                    elapsed_ms = int((time.monotonic() - t0) * 1000)
                    status_code = _extract_status_code(exc)
                    category = _classify_gemini_error(exc)
                    last_exc = exc
                    if status_code in (429, 503) or "quota" in str(exc).lower() or "rate" in str(exc).lower():
                        saw_rate_limit = True

                    logger.warning(
                        f"Gemini chat failure model={model_name} attempt={attempt}/{MAX_RETRY_ATTEMPTS} "
                        f"status={status_code} category={category} error_type={type(exc).__name__} "
                        f"elapsed_ms={elapsed_ms}"
                    )

                    if category == "permanent":
                        logger.error(
                            f"Permanent Gemini error on model={model_name} (status={status_code}, "
                            f"error_type={type(exc).__name__}); aborting retries"
                        )
                        raise ServiceUnavailableError(
                            "AI service configuration error. Please try again later."
                        )

                    if category == "model_unavailable":
                        # Do not waste retries on an unsupported/missing model; move to next fallback
                        break

                    if attempt < MAX_RETRY_ATTEMPTS:
                        retry_after = _extract_retry_after(exc) if status_code == 429 else None
                        delay = _compute_backoff_delay(attempt - 1, retry_after=retry_after)
                        time.sleep(delay)

        err_type = type(last_exc).__name__ if last_exc else "EmptyResponse"
        status_code = _extract_status_code(last_exc) if last_exc else None
        logger.exception(
            f"All Gemini chat models exhausted (last_model='{last_model}', status={status_code}, "
            f"error_type={err_type})"
        )
        if saw_rate_limit:
            raise ServiceUnavailableError("AI service is temporarily busy. Please retry in 5 seconds.")
        raise ServiceUnavailableError("AI service is temporarily busy. Please try again.")
    finally:
        _GEMINI_SEMAPHORE.release()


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

    # 1. Weather intent: resolve district -> fetch -> validate -> NEVER fabricate on failure
    if _is_weather_question(clean_message):
        effective_district = resolve_district_slug(district) or _extract_district_from_message(clean_message)
        if not effective_district:
            reply = (
                "தயவுசெய்து தமிழ்நாடு மாவட்டத்தைத் தேர்ந்தெடுக்கவும் அல்லது உங்கள் கேள்வியில் மாவட்டப் பெயரைக் குறிப்பிடவும் (எ.கா. சென்னை, மதுரை, கோயம்புத்தூர்)."
                if norm_lang == "ta"
                else "Please select or mention a Tamil Nadu district (for example: Chennai, Madurai, or Coimbatore) so I can share live weather data."
            )
            return {
                "reply": reply,
                "source_flag": "ai_generated",
                "sources": [],
                "suggested_questions": _default_suggested_questions(norm_lang),
            }

        try:
            w = get_weather(effective_district, norm_lang)
        except Exception as exc:
            logger.exception(
                f"Chat weather lookup failed for '{effective_district}' "
                f"({type(exc).__name__}): {str(exc)[:200]}"
            )
            reply = (
                "தற்போது நேரடி வானிலை தரவு கிடைக்கவில்லை. துல்லியமான வானிலை விவரங்களைச் சரிபார்க்க IMD/RMC சென்னை அல்லது வானிலை பிரிவில் மீண்டும் முயற்சிக்கவும்."
                if norm_lang == "ta"
                else "Live weather data is currently unavailable. Please retry in the Weather section or check IMD/RMC Chennai rather than relying on estimated values."
            )
            return {
                "reply": reply,
                "source_flag": "ai_generated",
                "sources": [],
                "suggested_questions": _default_suggested_questions(norm_lang),
            }

        if not validate_weather_payload(w):
            logger.error(f"Invalid weather payload returned for district='{effective_district}'")
            reply = (
                "தற்போது நேரடி வானிலை தரவு செல்லுபடியாகாத நிலையில் உள்ளது. தயவுசெய்து சிறிது நேரம் கழித்து மீண்டும் முயற்சிக்கவும்."
                if norm_lang == "ta"
                else "Live weather data could not be validated right now. Please retry shortly rather than relying on estimated values."
            )
            return {
                "reply": reply,
                "source_flag": "ai_generated",
                "sources": [],
                "suggested_questions": _default_suggested_questions(norm_lang),
            }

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
        "Use ONLY the provided verified context when available; NEVER invent or guess weather values.\n"
        "If no verified DB/weather context is present, clearly state it is general AI advice "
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

    reply_text = _call_gemini_with_retry_and_fallback(full_prompt, api_key)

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
