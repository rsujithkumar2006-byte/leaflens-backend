from fastapi import APIRouter
from app.api.v1.endpoints import chat, health, scan, schemes, tts, weather

api_router = APIRouter()

api_router.include_router(health.router, tags=["Health"])
api_router.include_router(scan.router, prefix="/scan", tags=["Scanner"])
api_router.include_router(tts.router, tags=["TTS"])
api_router.include_router(weather.router, prefix="/weather", tags=["Weather"])
api_router.include_router(chat.router, tags=["Chat"])
api_router.include_router(schemes.router, prefix="/schemes", tags=["Schemes"])
