-- ============================================================================
-- LeafLens AI — Phase 5 Migration 009: Create plant_aliases,
-- fertilizer_schedule, and weed_management tables (Priority 2).
-- Strictly idempotent (safe to re-run).
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.plant_aliases (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL REFERENCES public.plants(id) ON DELETE CASCADE,
    alias_text TEXT NOT NULL,
    alias_lang TEXT NOT NULL DEFAULT 'en' CHECK (alias_lang IN ('en', 'ta', 'scientific', 'regional')),
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_plant_aliases_plant_lower
    ON public.plant_aliases (plant_id, lower(alias_text));

CREATE INDEX IF NOT EXISTS idx_plant_aliases_lower
    ON public.plant_aliases (lower(alias_text));

CREATE INDEX IF NOT EXISTS idx_plant_aliases_plant_id
    ON public.plant_aliases (plant_id);

CREATE TABLE IF NOT EXISTS public.fertilizer_schedule (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL REFERENCES public.plants(id) ON DELETE CASCADE,
    stage TEXT NOT NULL,
    nutrient_focus TEXT NOT NULL,
    organic_option TEXT,
    chemical_note TEXT NOT NULL DEFAULT 'Follow soil-test results and consult local agricultural officer / KVK.',
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_fertilizer_schedule_plant_stage
    ON public.fertilizer_schedule (plant_id, lower(stage));

CREATE INDEX IF NOT EXISTS idx_fertilizer_schedule_plant_id
    ON public.fertilizer_schedule (plant_id);

CREATE TABLE IF NOT EXISTS public.weed_management (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL UNIQUE REFERENCES public.plants(id) ON DELETE CASCADE,
    common_weeds TEXT,
    organic_control TEXT,
    chemical_note TEXT NOT NULL DEFAULT 'Consult local agricultural officer / KVK before using any herbicide; follow label.',
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_weed_management_plant_id
    ON public.weed_management (plant_id);

DO $$
DECLARE
    tbl TEXT;
    tables TEXT[] := ARRAY['plant_aliases', 'fertilizer_schedule', 'weed_management'];
BEGIN
    FOREACH tbl IN ARRAY tables LOOP
        EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', tbl);
        EXECUTE format('DROP POLICY IF EXISTS "Public read access" ON public.%I;', tbl);
        EXECUTE format('CREATE POLICY "Public read access" ON public.%I FOR SELECT USING (true);', tbl);
        EXECUTE format('GRANT SELECT ON public.%I TO anon, authenticated;', tbl);
    END LOOP;
END $$;
