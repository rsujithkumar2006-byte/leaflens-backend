"""
LeafLens AI — Neural Text-to-Speech (TTS) Endpoint
Generates clear Tamil/English male & female audio using Microsoft Edge neural voices (edge-tts).
"""
import io
import logging
from typing import Literal

from fastapi import APIRouter, HTTPException, status
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field

logger = logging.getLogger("LeafLensTTS")

router = APIRouter()

VOICE_MAP = {
    ("ta", "male"): "ta-IN-ValluvarNeural",
    ("ta", "female"): "ta-IN-PallaviNeural",
    ("en", "male"): "en-IN-PrabhatNeural",
    ("en", "female"): "en-IN-NeerjaNeural",
}


class TTSRequest(BaseModel):
    text: str = Field(..., min_length=1, max_length=2000, description="Text to synthesize into speech")
    lang: Literal["ta", "en"] = Field(default="en", description="Language code: 'ta' or 'en'")
    gender: Literal["male", "female"] = Field(default="female", description="Voice gender: 'male' or 'female'")


def resolve_voice_name(lang: str, gender: str) -> str:
    norm_lang = "ta" if str(lang).lower().startswith("ta") else "en"
    norm_gender = "male" if str(gender).lower() == "male" else "female"
    return VOICE_MAP[(norm_lang, norm_gender)]


@router.post("/tts", summary="Synthesize Tamil or English Neural Speech (MP3)")
async def synthesize_speech(payload: TTSRequest):
    text = payload.text.strip()
    if not text:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Text for speech synthesis must not be empty.",
        )

    voice = resolve_voice_name(payload.lang, payload.gender)

    try:
        import edge_tts

        communicate = edge_tts.Communicate(text, voice)
        audio_buffer = io.BytesIO()
        async for chunk in communicate.stream():
            if chunk.get("type") == "audio":
                audio_buffer.write(chunk["data"])

        audio_bytes = audio_buffer.getvalue()
        if not audio_bytes:
            raise RuntimeError("No audio bytes returned by edge-tts.")

        return StreamingResponse(
            io.BytesIO(audio_bytes),
            media_type="audio/mpeg",
            headers={
                "X-LeafLens-TTS-Voice": voice,
                "Cache-Control": "no-store",
            },
        )
    except Exception as exc:
        logger.warning(f"Neural TTS failed for voice '{voice}' ({type(exc).__name__}): {exc}")
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Neural TTS service is temporarily unavailable.",
        )
