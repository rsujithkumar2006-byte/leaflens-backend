-- ============================================================================
-- LeafLens AI — Phase 2 Migration 002: Additive Alterations to plant_diseases
-- Strictly preserves all existing columns and all 16 existing rows.
-- NO DROP, NO RENAME, NO NOT NULL constraints on new columns.
-- ============================================================================

ALTER TABLE public.plant_diseases
    ADD COLUMN IF NOT EXISTS plant_id BIGINT REFERENCES public.plants(id) ON DELETE RESTRICT;

ALTER TABLE public.plant_diseases
    ADD COLUMN IF NOT EXISTS disease_name_ta TEXT;

ALTER TABLE public.plant_diseases
    ADD COLUMN IF NOT EXISTS scientific_disease_name TEXT;

ALTER TABLE public.plant_diseases
    ADD COLUMN IF NOT EXISTS env_conditions TEXT;

ALTER TABLE public.plant_diseases
    ADD COLUMN IF NOT EXISTS identification TEXT;

ALTER TABLE public.plant_diseases
    ADD COLUMN IF NOT EXISTS organic_management TEXT;

ALTER TABLE public.plant_diseases
    ADD COLUMN IF NOT EXISTS biological_management TEXT;

ALTER TABLE public.plant_diseases
    ADD COLUMN IF NOT EXISTS chemical_management TEXT;

ALTER TABLE public.plant_diseases
    ADD COLUMN IF NOT EXISTS reference_url TEXT;

ALTER TABLE public.plant_diseases
    ADD COLUMN IF NOT EXISTS verified_status TEXT DEFAULT 'pending';

CREATE INDEX IF NOT EXISTS idx_plant_diseases_plant_id
    ON public.plant_diseases (plant_id);

CREATE INDEX IF NOT EXISTS idx_plant_diseases_plant_disease
    ON public.plant_diseases (plant_id, lower(disease_name));

-- Ensure read-only RLS grant remains enabled on public.plant_diseases
ALTER TABLE public.plant_diseases ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read access" ON public.plant_diseases;
CREATE POLICY "Public read access" ON public.plant_diseases FOR SELECT USING (true);
GRANT SELECT ON public.plant_diseases TO anon, authenticated;
