"""
LeafLens AI - FastAPI Application Entry Point
"""
import logging
import os
from contextlib import asynccontextmanager
from pathlib import Path
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from app.api.v1.router import api_router
from app.core.config import settings
from app.services.classifier import classifier_service

logger = logging.getLogger("LeafLensApp")


@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Application lifespan context manager.
    Loads the trained MobileNetV3-Small model once at startup into CPU memory.
    """
    logger.info("LeafLens AI application starting up...")
    import importlib.util
    from app.services.gemini_service import is_gemini_configured

    if is_gemini_configured() or importlib.util.find_spec("torch") is None:
        logger.info("Skipping eager PyTorch checkpoint load (Gemini active or torch not installed).")
    elif classifier_service.is_checkpoint_available():
        try:
            classifier_service.load_model()
            logger.info("✓ Trained MobileNetV3-Small model loaded once at startup.")
        except Exception as exc:
            logger.warning(f"Could not load model checkpoint at startup: {exc}")
    else:
        logger.info("Trained model checkpoint not yet available at startup.")
    yield
    logger.info("LeafLens AI application shutting down...")


app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    description=settings.DESCRIPTION,
    docs_url="/docs",
    redoc_url="/redoc",
    lifespan=lifespan,
)

# Configure CORS Middleware for Frontend Integration
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register API v1 Routers
app.include_router(api_router, prefix=settings.API_V1_STR)

SERVE_FRONTEND = os.getenv("LEAFLENS_SERVE_FRONTEND", "false").lower() in ("1", "true", "yes")
_frontend_dist = Path(__file__).resolve().parent.parent.parent / "frontend" / "dist"
if not _frontend_dist.exists():
    _frontend_dist = Path(__file__).resolve().parent.parent / "frontend" / "dist"

if SERVE_FRONTEND and _frontend_dist.exists():
    app.mount("/", StaticFiles(directory=str(_frontend_dist), html=True), name="frontend")
else:
    @app.get("/", summary="Root Endpoint")
    async def root():
        return {
            "service": settings.PROJECT_NAME,
            "version": settings.VERSION,
            "docs": "/docs",
            "health": f"{settings.API_V1_STR}/health",
            "scanner_upload": f"{settings.API_V1_STR}/scan/upload",
            "status": "operational",
        }


if __name__ == "__main__":
    import uvicorn
    port = int(os.environ.get("PORT", 8000))
    uvicorn.run(app, host="0.0.0.0", port=port)
