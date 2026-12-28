"""
Run LeafLens AI Supabase SQL migration files (005a-005d) directly via Postgres (psycopg2).
Reads connection string from SUPABASE_DB_URL environment variable (or .env).
Never prints or commits the connection string / password.
"""
import os
import sys
from pathlib import Path
from urllib.parse import urlparse

from dotenv import load_dotenv

SCRIPT_DIR = Path(__file__).resolve().parent
MIGRATIONS_DIR = SCRIPT_DIR / "migrations"

# Load optional .env files without overriding existing env vars
for env_path in (SCRIPT_DIR / ".env", SCRIPT_DIR.parent / "backend" / ".env"):
    if env_path.exists():
        load_dotenv(dotenv_path=env_path, override=False)

MIGRATION_FILES = [
    "005a_seed_guides_core.sql",
    "005b_seed_growth_and_diseases.sql",
    "005c_seed_pests_and_treatments.sql",
    "005d_seed_sources.sql",
]

COUNT_QUERY = """
SELECT 'plants' AS tbl, count(*) AS cnt FROM public.plants
UNION ALL SELECT 'plant_diseases', count(*) FROM public.plant_diseases
UNION ALL SELECT 'backfilled_plant_id', count(*) FROM public.plant_diseases WHERE plant_id IS NOT NULL
UNION ALL SELECT 'growing_guides', count(*) FROM public.growing_guides
UNION ALL SELECT 'soil_requirements', count(*) FROM public.soil_requirements
UNION ALL SELECT 'irrigation_guides', count(*) FROM public.irrigation_guides
UNION ALL SELECT 'nutrient_guides', count(*) FROM public.nutrient_guides
UNION ALL SELECT 'growth_stages', count(*) FROM public.growth_stages
UNION ALL SELECT 'plant_pests', count(*) FROM public.plant_pests
UNION ALL SELECT 'treatments', count(*) FROM public.treatments
UNION ALL SELECT 'prevention_guides', count(*) FROM public.prevention_guides
UNION ALL SELECT 'harvesting_guides', count(*) FROM public.harvesting_guides
UNION ALL SELECT 'plant_sources', count(*) FROM public.plant_sources;
"""


def redact_url(db_url: str) -> str:
    try:
        parsed = urlparse(db_url)
        host = parsed.hostname or "unknown-host"
        port = f":{parsed.port}" if parsed.port else ""
        db = parsed.path or "/postgres"
        return f"{parsed.scheme}://***@{host}{port}{db}"
    except Exception:
        return "postgresql://***@redacted"


def print_counts(cur, label: str) -> None:
    print(f"\n--- {label} ---")
    cur.execute(COUNT_QUERY)
    for tbl, cnt in cur.fetchall():
        print(f"  {tbl:22s}: {cnt}")


def main() -> None:
    db_url = (os.getenv("SUPABASE_DB_URL") or "").strip()
    if not db_url:
        print(
            "ERROR: SUPABASE_DB_URL is not set.\n"
            "Set it in your shell (do NOT commit it):\n"
            '  $env:SUPABASE_DB_URL="postgresql://..."\n'
            "Then run:\n"
            r"  D:\LeafLens-AI\backend\.venv\Scripts\python.exe D:\LeafLens-AI\supabase\run_migrations.py"
        )
        sys.exit(1)

    try:
        import psycopg2
    except ImportError:
        print("ERROR: psycopg2 is not installed. Run: pip install psycopg2-binary")
        sys.exit(1)

    print(f"Connecting to: {redact_url(db_url)}")
    conn = psycopg2.connect(db_url)
    conn.autocommit = False

    try:
        with conn.cursor() as cur:
            for fname in MIGRATION_FILES:
                fpath = MIGRATIONS_DIR / fname
                if not fpath.exists():
                    raise FileNotFoundError(f"Missing migration file: {fpath}")
                sql = fpath.read_text(encoding="utf-8")
                print(f"\nRunning {fname} ({len(sql.encode('utf-8'))} bytes)...")
                cur.execute(sql)
                conn.commit()
                print(f"SUCCESS: {fname}")
                print_counts(cur, f"Counts after {fname}")

            print("\n=== FINAL VERIFICATION ===")
            print_counts(cur, "Final Table Counts")
    except Exception as exc:
        conn.rollback()
        print(f"\nFAILED ({type(exc).__name__}): {exc}")
        sys.exit(1)
    finally:
        conn.close()


if __name__ == "__main__":
    main()
