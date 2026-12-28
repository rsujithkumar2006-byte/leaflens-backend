-- ============================================================================
-- LeafLens AI — Phase 4A Migration 006: Create public.disease_aliases
-- Enables factual English, Tamil, and scientific alias resolution for diseases.
-- Strictly idempotent (safe to re-run).
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.disease_aliases (
    id BIGSERIAL PRIMARY KEY,
    disease_id BIGINT NOT NULL REFERENCES public.plant_diseases(id) ON DELETE CASCADE,
    alias_text TEXT NOT NULL,
    alias_lang TEXT NOT NULL DEFAULT 'en' CHECK (alias_lang IN ('en', 'ta', 'scientific')),
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Functional unique index (PostgreSQL does not allow expressions in inline UNIQUE)
CREATE UNIQUE INDEX IF NOT EXISTS uq_disease_aliases_disease_lower
    ON public.disease_aliases (disease_id, lower(alias_text));

CREATE INDEX IF NOT EXISTS idx_disease_aliases_lower
    ON public.disease_aliases (lower(alias_text));

CREATE INDEX IF NOT EXISTS idx_disease_aliases_disease_id
    ON public.disease_aliases (disease_id);

-- Read-only RLS & public SELECT grant for anon / authenticated
ALTER TABLE public.disease_aliases ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read access" ON public.disease_aliases;
CREATE POLICY "Public read access" ON public.disease_aliases FOR SELECT USING (true);
GRANT SELECT ON public.disease_aliases TO anon, authenticated;
