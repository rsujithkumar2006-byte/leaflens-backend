from datetime import datetime, timezone
import platform
import sys
from fastapi import APIRouter
from app.core.config import settings

router = APIRouter()


@router.get("/health", summary="Service Health Check")
async def health_check():
    """
    Returns system status, API version, and runtime diagnostics.
    Used by frontend monitor and infrastructure probes.
    """
    return {
        "status": "healthy",
        "service": settings.PROJECT_NAME,
        "version": settings.VERSION,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "runtime": {
            "python_version": sys.version.split()[0],
            "platform": platform.platform(),
        },
        "cors_origins": settings.CORS_ORIGINS,
        "phase": "Phase 1 - Foundation & Core Architecture",
    }


@router.get("/health/db", summary="Supabase Database Health Check")
async def database_health_check():
    """Returns Supabase configuration status, table reachability, and row count."""
    from app.services.supabase_service import get_db_health

    return get_db_health()
