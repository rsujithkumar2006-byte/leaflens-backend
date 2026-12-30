"""
LeafLens AI — Government Schemes Information Directory Endpoint (Read-Only)
Provides strictly informational, publicly sourced scheme summaries for Tamil Nadu farmers.
NO application forms, NO personal data collection, NO eligibility guarantees.
"""
import logging
from typing import Any, Dict, List, Optional

from fastapi import APIRouter, HTTPException, Query, status

from app.services.supabase_service import _get_client, is_supabase_configured

logger = logging.getLogger("LeafLensSchemes")

router = APIRouter()

SCHEME_COLUMNS = (
    "slug,name_en,name_ta,scheme_type,benefit_summary_en,benefit_summary_ta,"
    "eligibility_en,eligibility_ta,documents_needed,official_source_url,"
    "official_apply_url,source_name,last_verified_date,category,is_active"
)


def _format_scheme_row(row: Dict[str, Any], lang: str) -> Dict[str, Any]:
    use_ta = lang == "ta"
    name = (row.get("name_ta") if use_ta else None) or row.get("name_en") or ""
    benefit_summary = (
        (row.get("benefit_summary_ta") if use_ta else None)
        or row.get("benefit_summary_en")
        or ""
    )
    eligibility = (
        (row.get("eligibility_ta") if use_ta else None)
        or row.get("eligibility_en")
        or ""
    )
    docs = row.get("documents_needed")
    if isinstance(docs, list):
        docs_list = [str(d) for d in docs if d]
    elif isinstance(docs, str) and docs.strip():
        docs_list = [docs.strip()]
    else:
        docs_list = []

    return {
        "slug": row.get("slug", ""),
        "name": name,
        "scheme_type": row.get("scheme_type") or "",
        "benefit_summary": benefit_summary,
        "eligibility": eligibility,
        "documents_needed": docs_list,
        "official_source_url": row.get("official_source_url") or "",
        "official_apply_url": row.get("official_apply_url") or row.get("official_source_url") or "",
        "source_name": row.get("source_name") or "Needs official verification",
        "last_verified_date": str(row.get("last_verified_date") or ""),
        "category": row.get("category") or "",
    }


def _fetch_active_schemes(category: Optional[str] = None) -> List[Dict[str, Any]]:
    if not is_supabase_configured():
        return []
    client = _get_client()
    if client is None:
        return []

    query = (
        client.table("govt_schemes")
        .select(SCHEME_COLUMNS)
        .eq("is_active", True)
        .order("id")
    )
    if category and category.strip() and category.strip().lower() != "all":
        query = query.eq("category", category.strip())

    resp = query.execute()
    return list(resp.data or [])


def _fetch_scheme_by_slug(slug: str) -> Optional[Dict[str, Any]]:
    if not is_supabase_configured():
        return None
    client = _get_client()
    if client is None:
        return None

    resp = (
        client.table("govt_schemes")
        .select(SCHEME_COLUMNS)
        .eq("slug", slug.strip())
        .eq("is_active", True)
        .limit(1)
        .execute()
    )
    rows = list(resp.data or [])
    return rows[0] if rows else None


@router.get("", summary="List active Tamil Nadu & Central agricultural schemes (info-only)")
async def list_schemes(
    lang: str = Query(default="en", pattern="^(en|ta)$"),
    category: Optional[str] = Query(default=None, max_length=64),
) -> List[Dict[str, Any]]:
    try:
        rows = _fetch_active_schemes(category=category)
        return [_format_scheme_row(row, lang) for row in rows]
    except Exception as exc:
        logger.warning(f"Failed to fetch govt_schemes list ({type(exc).__name__}): {exc}")
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Scheme directory is temporarily unavailable. Please try again later.",
        )


@router.get("/{slug}", summary="Get read-only detail for a single government scheme")
async def get_scheme_detail(
    slug: str,
    lang: str = Query(default="en", pattern="^(en|ta)$"),
) -> Dict[str, Any]:
    try:
        row = _fetch_scheme_by_slug(slug)
    except Exception as exc:
        logger.warning(f"Failed to fetch scheme '{slug}' ({type(exc).__name__}): {exc}")
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Scheme directory is temporarily unavailable. Please try again later.",
        )

    if not row:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Scheme '{slug}' not found.",
        )

    return _format_scheme_row(row, lang)
