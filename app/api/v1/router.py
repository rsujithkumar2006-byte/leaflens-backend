from fastapi import APIRouter
from app.api.v1.endpoints import health, scan, tts

api_router = APIRouter()

api_router.include_router(health.router, tags=["Health"])
api_router.include_router(scan.router, prefix="/scan", tags=["Scanner"])
api_router.include_router(tts.router, tags=["TTS"])
