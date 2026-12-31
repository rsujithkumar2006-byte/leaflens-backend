"""
LeafLens AI — Supabase Verified Disease Knowledge Base Service
Provides safe, fault-tolerant RAG lookups against the normalized 13-table
Tamil Nadu agricultural schema (`plants`, `growing_guides`, `soil_requirements`,
`irrigation_guides`, `nutrient_guides`, `plant_diseases`, `treatments`,
`prevention_guides`, etc.) while preserving backward-compatible fallbacks.
Never exposes SUPABASE_URL or SUPABASE_ANON_KEY to clients or logs.
"""
import json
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
RAG_MAX_CHARS = 1500
SELECT_COLUMNS = (
    "plant_name,scientific_name,disease_name,symptoms,causes,"
    "treatment,prevention,severity,source"
)
DISEASE_RAG_COLUMNS = (
    "id,plant_id,plant_name,scientific_name,disease_name,disease_name_ta,"
    "scientific_disease_name,symptoms,causes,treatment,prevention,"
    "organic_management,biological_management,chemical_management,severity,source"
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


def compact_rag_json(data: Dict[str, Any], max_chars: int = RAG_MAX_CHARS) -> str:
    """Serializes RAG context into compact JSON strictly capped at max_chars."""
    serialized = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    if len(serialized) <= max_chars:
        return serialized

    trimmed = dict(data)
    # Drop verbose optional fields progressively until within budget
    for drop_key in (
        "prevention_guides",
        "weed_management",
        "fertilizer_schedule",
        "nutrients",
        "irrigation",
        "soil",
        "growing",
        "causes",
    ):
        if drop_key in trimmed:
            trimmed.pop(drop_key, None)
            serialized = json.dumps(trimmed, ensure_ascii=False, separators=(",", ":"))
            if len(serialized) <= max_chars:
                return serialized

    return serialized[:max_chars]


def normalize_disease_name(s: str) -> str:
    """Normalizes a disease name or alias for matching (lowercase, stripped)."""
    return str(s or "").strip().lower()


def _lookup_disease_ids_by_alias(client: Any, disease_name: str) -> List[int]:
    """Resolves candidate disease_ids via `public.disease_aliases` using case-insensitive ILIKE."""
    clean = normalize_disease_name(disease_name)
    if not clean:
        return []
    try:
        alias_resp = (
            client.table("disease_aliases")
            .select("disease_id")
            .ilike("alias_text", f"%{clean}%")
            .limit(10)
            .execute()
        )
        rows = getattr(alias_resp, "data", None) or []
        ids: List[int] = []
        for r in rows:
            did = r.get("disease_id")
            if did is not None and did not in ids:
                ids.append(did)
        return ids
    except Exception as exc:
        logger.warning(f"Supabase alias lookup failed ({type(exc).__name__}): {exc}")
        return []


def _lookup_disease_id_by_alias(
    client: Any,
    disease_name: str,
    plant_id: Optional[int] = None,
    plant_name: Optional[str] = None,
) -> Optional[int]:
    """
    Resolves a disease_id via `public.disease_aliases`, strictly scoped to the
    target plant (by plant_id or plant_name). Never returns another crop's disease.
    """
    if plant_id is None and not (plant_name and plant_name.strip()):
        logger.warning("Refusing unscoped disease alias lookup without plant_id or plant_name.")
        return None

    candidate_ids = _lookup_disease_ids_by_alias(client, disease_name)
    if not candidate_ids:
        return None

    norm_plant_name = (plant_name or "").strip().lower()
    for cid in candidate_ids:
        try:
            check_resp = (
                client.table(TABLE_NAME)
                .select("id,plant_id,plant_name")
                .eq("id", cid)
                .limit(1)
                .execute()
            )
            check_rows = getattr(check_resp, "data", None) or []
            if not check_rows:
                continue
            row = check_rows[0]
            if plant_id is not None:
                if row.get("plant_id") == plant_id:
                    return cid
            elif norm_plant_name:
                row_plant = str(row.get("plant_name") or "").strip().lower()
                if row_plant and (norm_plant_name in row_plant or row_plant in norm_plant_name):
                    return cid
        except Exception as exc:
            logger.warning(f"Supabase alias scope verification failed ({type(exc).__name__}): {exc}")
            continue
    return None


def _safe_count(client: Any, table_name: str, col: str = "id") -> int:
    resp = client.table(table_name).select(col, count="exact").limit(1).execute()
    count = getattr(resp, "count", None)
    if count is None:
        data = getattr(resp, "data", None) or []
        return len(data)
    return int(count)


def resolve_plant(query: str) -> Optional[Dict[str, Any]]:
    """
    Normalizes crop query and matches `public.plants` across:
    english_name, tamil_name, scientific_name, or common_aliases (case-insensitive).
    """
    if not query or not is_supabase_configured():
        return None

    norm = query.strip().lower()
    if not norm:
        return None

    try:
        client = _get_client()
        if client is None:
            return None
        resp = (
            client.table("plants")
            .select("id,slug,english_name,tamil_name,scientific_name,family,category,common_aliases,source")
            .limit(50)
            .execute()
        )
        rows = getattr(resp, "data", None) or []
        for row in rows:
            english = str(row.get("english_name") or "").strip().lower()
            tamil = str(row.get("tamil_name") or "").strip().lower()
            scientific = str(row.get("scientific_name") or "").strip().lower()
            slug = str(row.get("slug") or "").strip().lower()
            aliases = [str(a).strip().lower() for a in (row.get("common_aliases") or []) if a]
            if norm in (english, tamil, scientific, slug) or norm in aliases:
                return {
                    "id": row.get("id"),
                    "slug": row.get("slug"),
                    "english_name": row.get("english_name"),
                    "tamil_name": row.get("tamil_name"),
                    "scientific_name": row.get("scientific_name"),
                    "family": row.get("family"),
                    "category": row.get("category"),
                    "source": row.get("source"),
                }
        # Fallback: exact case-insensitive lookup in public.plant_aliases
        try:
            alias_resp = (
                client.table("plant_aliases")
                .select("plant_id")
                .ilike("alias_text", norm)
                .limit(1)
                .execute()
            )
            alias_rows = getattr(alias_resp, "data", None) or []
            if alias_rows and alias_rows[0].get("plant_id") is not None:
                pid = alias_rows[0]["plant_id"]
                matched_row = next((r for r in rows if r.get("id") == pid), None)
                if matched_row is None:
                    p_resp = (
                        client.table("plants")
                        .select("id,slug,english_name,tamil_name,scientific_name,family,category,source")
                        .eq("id", pid)
                        .limit(1)
                        .execute()
                    )
                    p_rows = getattr(p_resp, "data", None) or []
                    matched_row = p_rows[0] if p_rows else None
                if matched_row is not None:
                    return {
                        "id": matched_row.get("id"),
                        "slug": matched_row.get("slug"),
                        "english_name": matched_row.get("english_name"),
                        "tamil_name": matched_row.get("tamil_name"),
                        "scientific_name": matched_row.get("scientific_name"),
                        "family": matched_row.get("family"),
                        "category": matched_row.get("category"),
                        "source": matched_row.get("source"),
                    }
        except Exception as alias_exc:
            logger.warning(f"Supabase plant_aliases lookup failed ({type(alias_exc).__name__}): {alias_exc}")

        # Soft substring fallback (e.g., "Tomato plant" -> "Tomato")
        for row in rows:
            english = str(row.get("english_name") or "").strip().lower()
            tamil = str(row.get("tamil_name") or "").strip().lower()
            if (english and english in norm) or (tamil and tamil in norm):
                return {
                    "id": row.get("id"),
                    "slug": row.get("slug"),
                    "english_name": row.get("english_name"),
                    "tamil_name": row.get("tamil_name"),
                    "scientific_name": row.get("scientific_name"),
                    "family": row.get("family"),
                    "category": row.get("category"),
                    "source": row.get("source"),
                }
        return None
    except Exception as exc:
        logger.warning(f"Supabase resolve_plant failed ({type(exc).__name__}): {exc}")
        return None


def lookup_plant_profile(plant_id: int) -> Dict[str, Any]:
    """Fetches compact growing, soil, irrigation, and nutrient guides for a plant_id."""
    if not plant_id or not is_supabase_configured():
        return {}

    try:
        client = _get_client()
        if client is None:
            return {}

        def _fetch_one(table: str, cols: str) -> Optional[Dict[str, Any]]:
            resp = client.table(table).select(cols).eq("plant_id", plant_id).limit(1).execute()
            rows = getattr(resp, "data", None) or []
            return rows[0] if rows else None

        growing = _fetch_one("growing_guides", "climate,sunlight,season,spacing,sowing_method,source")
        soil = _fetch_one("soil_requirements", "soil_type,drainage,organic_matter_notes,source")
        irrigation = _fetch_one("irrigation_guides", "water_requirement,frequency,methods,critical_stages,source")
        nutrients = _fetch_one("nutrient_guides", "macro_nutrients_npk,organic_inputs,fertilizer_notes,source")
        fert_resp = (
            client.table("fertilizer_schedule")
            .select("stage,nutrient_focus,organic_option,chemical_note,source")
            .eq("plant_id", plant_id)
            .limit(5)
            .execute()
        )
        fert_rows = getattr(fert_resp, "data", None) or []
        weed = _fetch_one("weed_management", "common_weeds,organic_control,chemical_note,source")

        source = None
        for rec in (growing, soil, irrigation, nutrients, weed):
            if rec and rec.get("source"):
                source = rec.get("source")
                break

        profile: Dict[str, Any] = {}
        if growing:
            profile["growing"] = growing
        if soil:
            profile["soil"] = soil
        if irrigation:
            profile["irrigation"] = irrigation
        if nutrients:
            profile["nutrients"] = nutrients
        if fert_rows:
            profile["fertilizer_schedule"] = fert_rows
        if weed:
            profile["weed_management"] = weed
        if source:
            profile["source"] = source
        return profile
    except Exception as exc:
        logger.warning(f"Supabase lookup_plant_profile failed ({type(exc).__name__}): {exc}")
        return {}


def _treatment_priority(item: Dict[str, Any]) -> int:
    t = str(item.get("type") or "").strip().lower()
    if t == "organic":
        return 0
    if t == "biological":
        return 1
    return 2


def lookup_disease_rag(plant_id: int, disease_name: Optional[str]) -> Optional[Dict[str, Any]]:
    """
    Fetches verified disease row by plant_id + disease name (English or Tamil),
    plus up to 3 treatments (Organic/Biological first) and up to 2 prevention_guides.
    """
    if not plant_id or not disease_name or not is_supabase_configured():
        return None

    clean_disease = disease_name.strip()
    if not clean_disease:
        return None

    try:
        client = _get_client()
        if client is None:
            return None

        resp = (
            client.table(TABLE_NAME)
            .select(DISEASE_RAG_COLUMNS)
            .eq("plant_id", plant_id)
            .or_(f"disease_name.ilike.%{clean_disease}%,disease_name_ta.ilike.%{clean_disease}%")
            .limit(1)
            .execute()
        )
        rows = getattr(resp, "data", None) or []
        if not rows:
            alias_disease_id = _lookup_disease_id_by_alias(client, clean_disease, plant_id=plant_id)
            if alias_disease_id is not None:
                alias_row_resp = (
                    client.table(TABLE_NAME)
                    .select(DISEASE_RAG_COLUMNS)
                    .eq("id", alias_disease_id)
                    .limit(1)
                    .execute()
                )
                alias_rows = getattr(alias_row_resp, "data", None) or []
                rows = [r for r in alias_rows if r.get("plant_id") == plant_id]
        if not rows:
            return None

        disease_row = rows[0]
        # Defensive cross-plant isolation check
        if disease_row.get("plant_id") is not None and disease_row.get("plant_id") != plant_id:
            logger.warning(
                f"Rejected cross-plant disease row id={disease_row.get('id')} "
                f"(row.plant_id={disease_row.get('plant_id')} != requested plant_id={plant_id})"
            )
            return None

        disease_id = disease_row.get("id")
        treat_query = (
            client.table("treatments")
            .select("type,name,purpose,safe_usage_note,safety_note,source,plant_id,disease_id")
            .eq("plant_id", plant_id)
        )
        if disease_id is not None:
            treat_query = treat_query.eq("disease_id", disease_id)
        treat_resp = treat_query.limit(6).execute()
        raw_treatments = getattr(treat_resp, "data", None) or []

        # Defensive disease-scoping verification: never attach treatments from another disease/crop
        scoped_treatments: List[Dict[str, Any]] = []
        for t in raw_treatments:
            t_pid = t.get("plant_id")
            t_did = t.get("disease_id")
            if t_pid is not None and t_pid != plant_id:
                continue
            if disease_id is not None and t_did is not None and t_did != disease_id:
                continue
            scoped_treatments.append(t)
        ordered_treatments = sorted(scoped_treatments, key=_treatment_priority)[:3]

        prev_query = (
            client.table("prevention_guides")
            .select("category,guidance,source")
            .eq("plant_id", plant_id)
        )
        if disease_id is not None:
            prev_query = prev_query.eq("disease_id", disease_id)
        prev_resp = prev_query.limit(2).execute()
        prevention_rows = getattr(prev_resp, "data", None) or []

        return {
            "source": disease_row.get("source"),
            "disease_id": disease_id,
            "disease_name": disease_row.get("disease_name"),
            "disease_name_ta": disease_row.get("disease_name_ta"),
            "symptoms": disease_row.get("symptoms"),
            "causes": disease_row.get("causes"),
            "treatment": disease_row.get("treatment"),
            "prevention": disease_row.get("prevention"),
            "organic_management": disease_row.get("organic_management"),
            "biological_management": disease_row.get("biological_management"),
            "chemical_management": disease_row.get("chemical_management"),
            "severity": disease_row.get("severity"),
            "treatments": ordered_treatments,
            "prevention_guides": prevention_rows,
        }
    except Exception as exc:
        logger.warning(f"Supabase lookup_disease_rag failed ({type(exc).__name__}): {exc}")
        return None


def lookup_disease(plant_name: str, disease_name: Optional[str]) -> Optional[Dict[str, Any]]:
    """Case-insensitive fallback lookup in `plant_diseases` matching plant_name and disease_name."""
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
        if rows:
            return rows[0]

        alias_disease_id = _lookup_disease_id_by_alias(client, clean_disease, plant_name=clean_plant)
        if alias_disease_id is not None:
            alias_row_resp = (
                client.table(TABLE_NAME)
                .select(SELECT_COLUMNS)
                .eq("id", alias_disease_id)
                .limit(1)
                .execute()
            )
            alias_rows = getattr(alias_row_resp, "data", None) or []
            if alias_rows:
                row_plant = str(alias_rows[0].get("plant_name") or "").strip().lower()
                clean_p_low = clean_plant.lower()
                if row_plant and (clean_p_low in row_plant or row_plant in clean_p_low):
                    return alias_rows[0]
        return None
    except Exception as exc:
        logger.warning(f"Supabase lookup_disease failed ({type(exc).__name__}): {exc}")
        return None


def lookup_healthy_care(plant_name: str) -> Optional[Dict[str, Any]]:
    """Case-insensitive fallback lookup in `plant_diseases` for healthy care info of a plant."""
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
    """Checks Supabase configuration and table counts (backward-compatible row_count)."""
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

        disease_count = _safe_count(client, TABLE_NAME, "plant_name")
        counts: Dict[str, int] = {"plant_diseases": disease_count}
        for tbl in ("plants", "treatments", "growth_stages", "plant_varieties", "disease_aliases"):
            try:
                counts[tbl] = _safe_count(client, tbl, "id")
            except Exception:
                counts[tbl] = -1

        return {
            "supabase_configured": True,
            "table_reachable": True,
            "row_count": disease_count,
            "counts": counts,
        }
    except Exception as exc:
        logger.warning(f"Supabase health check failed ({type(exc).__name__}): {exc}")
        return {
            "supabase_configured": True,
            "table_reachable": False,
            "row_count": -1,
        }
