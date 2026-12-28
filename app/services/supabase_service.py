"""
LeafLens AI — Supabase Verified Disease Knowledge Base Service
Provides safe, fault-tolerant RAG lookups against the `plant_diseases` table.
Never exposes SUPABASE_URL or SUPABASE_ANON_KEY to clients or logs.
"""
import logging
import os
from pathlib import Path
from typing import Any, Dict, List, Optional

from dotenv import load_dotenv

logger = logging.getLogger("LeafLensSupabase")

_BACKEND_ENV_PATH = Path(__file__).resolve().parent.parent.parent / ".env"
if _BACKEND_ENV_PATH.exists():
    load_dotenv(dotenv_path=_BACKEND_ENV_PATH, override=False)

TABLE_NAME = "plant_diseases"
SELECT_COLUMNS = (
    "plant_name,scientific_name,disease_name,symptoms,causes,"
    "treatment,prevention,severity,source"
)


def _get_credentials() -> tuple[str, str]:
    url = (os.getenv("SUPABASE_URL") or "").strip()
    key = (os.getenv("SUPABASE_ANON_KEY") or "").strip()
    if not url or not key or key.startswith("your_"):
        return "", ""
    return url, key


def is_supabase_configured() -> bool:
    url, key = _get_credentials()
    return bool(url and key)


def _get_client() -> Any:
    url, key = _get_credentials()
    if not url or not key:
        return None
    from supabase import create_client

    return create_client(url, key)


def normalize_text_list(value: Any) -> Optional[List[str]]:
    """Normalizes DB list/string field into a clean list of non-empty strings."""
    if value is None:
        return None
    if isinstance(value, list):
        items = [str(v).strip() for v in value if str(v).strip()]
        return items or None
    text = str(value).strip()
    if not text:
        return None
    parts = [p.strip(" -•\t") for p in text.replace("\n", ";").split(";") if p.strip(" -•\t")]
    return parts or None


def lookup_disease(plant_name: str, disease_name: Optional[str]) -> Optional[Dict[str, Any]]:
    """Case-insensitive lookup in `plant_diseases` matching plant_name and disease_name."""
    if not plant_name or not disease_name:
        return None
    if not is_supabase_configured():
        return None

    clean_plant = plant_name.strip()
    clean_disease = disease_name.strip()
    if not clean_plant or not clean_disease:
        return None

    try:
        client = _get_client()
        if client is None:
            return None
        resp = (
            client.table(TABLE_NAME)
            .select(SELECT_COLUMNS)
            .ilike("plant_name", f"%{clean_plant}%")
            .ilike("disease_name", f"%{clean_disease}%")
            .limit(1)
            .execute()
        )
        rows = getattr(resp, "data", None) or []
        return rows[0] if rows else None
    except Exception as exc:
        logger.warning(f"Supabase lookup_disease failed ({type(exc).__name__}): {exc}")
        return None


def lookup_healthy_care(plant_name: str) -> Optional[Dict[str, Any]]:
    """Case-insensitive lookup in `plant_diseases` for healthy care info of a plant."""
    if not plant_name:
        return None
    if not is_supabase_configured():
        return None

    clean_plant = plant_name.strip()
    if not clean_plant:
        return None

    try:
        client = _get_client()
        if client is None:
            return None
        resp = (
            client.table(TABLE_NAME)
            .select(SELECT_COLUMNS)
            .ilike("plant_name", f"%{clean_plant}%")
            .ilike("disease_name", "%healthy%")
            .limit(1)
            .execute()
        )
        rows = getattr(resp, "data", None) or []
        return rows[0] if rows else None
    except Exception as exc:
        logger.warning(f"Supabase lookup_healthy_care failed ({type(exc).__name__}): {exc}")
        return None


def get_db_health() -> Dict[str, Any]:
    """Checks Supabase configuration and `plant_diseases` reachability."""
    configured = is_supabase_configured()
    if not configured:
        return {
            "supabase_configured": False,
            "table_reachable": False,
            "row_count": -1,
        }

    try:
        client = _get_client()
        if client is None:
            return {
                "supabase_configured": False,
                "table_reachable": False,
                "row_count": -1,
            }
        resp = client.table(TABLE_NAME).select("plant_name", count="exact").limit(1).execute()
        count = getattr(resp, "count", None)
        if count is None:
            data = getattr(resp, "data", None) or []
            count = len(data)
        return {
            "supabase_configured": True,
            "table_reachable": True,
            "row_count": int(count),
        }
    except Exception as exc:
        logger.warning(f"Supabase health check failed ({type(exc).__name__}): {exc}")
        return {
            "supabase_configured": True,
            "table_reachable": False,
            "row_count": -1,
        }
