"""
LeafLens AI — RAG-Connected Agricultural AI Chat Endpoint
"""
import asyncio
from typing import List, Literal, Optional
from fastapi import APIRouter, HTTPException, status
from pydantic import BaseModel, Field

from app.services.chat_service import answer_agri_question
from app.services.classifier import ServiceUnavailableError

router = APIRouter()


class ChatHistoryMessage(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(..., max_length=1000)


class ChatRequest(BaseModel):
    message: str = Field(..., min_length=1, max_length=1000)
    language: Literal["en", "ta"] = Field(default="en")
    district: Optional[str] = Field(default=None, max_length=64)
    history: Optional[List[ChatHistoryMessage]] = Field(default=None, max_length=6)


@router.post("/chat", summary="Ask the Tamil Nadu Agricultural AI Assistant")
async def chat_endpoint(payload: ChatRequest):
    try:
        hist_dicts = (
            [{"role": m.role, "content": m.content} for m in payload.history[-6:]]
            if payload.history
            else []
        )
        return await asyncio.to_thread(
            answer_agri_question,
            message=payload.message,
            language=payload.language,
            district=payload.district,
            history=hist_dicts,
        )
    except ServiceUnavailableError as exc:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=str(exc),
        )
