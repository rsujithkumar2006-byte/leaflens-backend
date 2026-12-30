"""
LeafLens AI — RAG-Connected Agricultural AI Chatbot Service
Uses existing Supabase helpers + Gemini text models + optional Weather context.
Strictly enforces: <= 1500 char RAG context, last 6 history messages,
no torch fallback, no fabricated dosages/brands, honest db_verified vs ai_generated flag.
"""
import json
import logging
from typing import Any, Dict, List, Optional

from app.services.classifier import ServiceUnavailableError
from app.services.gemini_service import get_gemini_api_key
from app.services.supabase_service import (
    compact_rag_json,
    lookup_disease_rag,
    lookup_plant_profile,
    resolve_plant,
)
from app.services.weather_service import get_weather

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


def _is_weather_question(message: str) -> bool:
    low = (message or "").lower()
    return any(kw in low for kw in WEATHER_KEYWORDS)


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

    # 1. Optional weather context
    if district and _is_weather_question(clean_message):
        try:
            w = get_weather(district, norm_lang)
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
        except Exception as exc:
            logger.warning(f"Chat weather lookup skipped: {exc}")

    # 2. Supabase RAG lookup (reusing existing resolve_plant + profile + disease_rag)
    resolved = resolve_plant(clean_message)
    if resolved and resolved.get("id") is not None:
        pid = resolved["id"]
        rag_bundle["plant"] = {
            "english_name": resolved.get("english_name"),
            "tamil_name": resolved.get("tamil_name"),
            "scientific_name": resolved.get("scientific_name"),
        }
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
    last_exc: Optional[Exception] = None
    for model_name in CANDIDATE_MODELS:
        try:
            model = genai.GenerativeModel(model_name)
            resp = model.generate_content(full_prompt)
            reply_text = (getattr(resp, "text", "") or "").strip()
            if reply_text:
                break
        except Exception as exc:
            last_exc = exc
            logger.warning(f"Chat model '{model_name}' failed ({type(exc).__name__}): {exc}")

    if not reply_text:
        logger.error(f"All Gemini chat models failed; last error: {last_exc}")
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
