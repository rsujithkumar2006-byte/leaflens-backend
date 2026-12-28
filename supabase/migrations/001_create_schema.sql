-- ============================================================================
-- LeafLens AI — Phase 2 Migration 001: Normalized Agricultural Schema
-- Creates 12 new tables linked to public.plants(id), plus indexes & RLS.
-- Strictly idempotent (safe to re-run). Preserves public.plant_diseases.
-- ============================================================================

-- 1. plants (Core Crop Entity)
CREATE TABLE IF NOT EXISTS public.plants (
    id BIGSERIAL PRIMARY KEY,
    slug TEXT NOT NULL UNIQUE,
    english_name TEXT NOT NULL UNIQUE,
    tamil_name TEXT NOT NULL,
    scientific_name TEXT NOT NULL,
    family TEXT NOT NULL,
    category TEXT NOT NULL CHECK (
        category IN ('Cereal', 'Pulse', 'Oilseed', 'Cash Crop', 'Fruit', 'Vegetable', 'Spice', 'Tuber')
    ),
    description_en TEXT,
    description_ta TEXT,
    uses TEXT,
    common_aliases TEXT[] NOT NULL DEFAULT '{}'::TEXT[],
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    verified_status TEXT NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_plants_english_lower ON public.plants (lower(english_name));
CREATE INDEX IF NOT EXISTS idx_plants_tamil ON public.plants (tamil_name);
CREATE INDEX IF NOT EXISTS idx_plants_scientific_lower ON public.plants (lower(scientific_name));
CREATE INDEX IF NOT EXISTS idx_plants_aliases_gin ON public.plants USING GIN (common_aliases);

-- 2. plant_varieties
CREATE TABLE IF NOT EXISTS public.plant_varieties (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL REFERENCES public.plants(id) ON DELETE RESTRICT,
    variety_name TEXT NOT NULL,
    tamil_name TEXT,
    duration_days_note TEXT,
    season TEXT,
    key_traits TEXT,
    resistance_notes TEXT,
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (plant_id, variety_name)
);

CREATE INDEX IF NOT EXISTS idx_plant_varieties_plant_id ON public.plant_varieties (plant_id);

-- 3. growing_guides
CREATE TABLE IF NOT EXISTS public.growing_guides (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL UNIQUE REFERENCES public.plants(id) ON DELETE RESTRICT,
    climate TEXT,
    temperature_range TEXT,
    sunlight TEXT,
    season TEXT,
    seed_selection TEXT,
    land_preparation TEXT,
    spacing TEXT,
    sowing_method TEXT,
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_growing_guides_plant_id ON public.growing_guides (plant_id);

-- 4. soil_requirements
CREATE TABLE IF NOT EXISTS public.soil_requirements (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL UNIQUE REFERENCES public.plants(id) ON DELETE RESTRICT,
    soil_type TEXT,
    ph_range TEXT,
    drainage TEXT,
    organic_matter_notes TEXT,
    unsuitable_soil_notes TEXT,
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_soil_requirements_plant_id ON public.soil_requirements (plant_id);

-- 5. irrigation_guides
CREATE TABLE IF NOT EXISTS public.irrigation_guides (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL UNIQUE REFERENCES public.plants(id) ON DELETE RESTRICT,
    water_requirement TEXT,
    frequency TEXT,
    critical_stages TEXT,
    methods TEXT,
    deficiency_symptoms TEXT,
    waterlogging_symptoms TEXT,
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_irrigation_guides_plant_id ON public.irrigation_guides (plant_id);

-- 6. nutrient_guides
CREATE TABLE IF NOT EXISTS public.nutrient_guides (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL UNIQUE REFERENCES public.plants(id) ON DELETE RESTRICT,
    macro_nutrients_npk TEXT,
    micronutrients TEXT,
    nitrogen_deficiency TEXT,
    phosphorus_deficiency TEXT,
    potassium_deficiency TEXT,
    organic_inputs TEXT,
    fertilizer_notes TEXT,
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_nutrient_guides_plant_id ON public.nutrient_guides (plant_id);

-- 7. growth_stages
CREATE TABLE IF NOT EXISTS public.growth_stages (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL REFERENCES public.plants(id) ON DELETE RESTRICT,
    stage_order INT NOT NULL,
    stage_name TEXT NOT NULL CHECK (
        stage_name IN ('germination', 'seedling', 'vegetative', 'flowering', 'fruiting', 'maturity', 'harvesting')
    ),
    tamil_stage_name TEXT,
    key_activities TEXT,
    watchouts TEXT,
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (plant_id, stage_name)
);

CREATE INDEX IF NOT EXISTS idx_growth_stages_plant_id ON public.growth_stages (plant_id);

-- 8. plant_pests
CREATE TABLE IF NOT EXISTS public.plant_pests (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL REFERENCES public.plants(id) ON DELETE RESTRICT,
    pest_name TEXT NOT NULL,
    tamil_name TEXT,
    scientific_name TEXT,
    damage_symptoms TEXT,
    identification TEXT,
    prevention TEXT,
    ipm_practices TEXT,
    management_notes TEXT,
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (plant_id, pest_name)
);

CREATE INDEX IF NOT EXISTS idx_plant_pests_plant_id ON public.plant_pests (plant_id);
CREATE INDEX IF NOT EXISTS idx_plant_pests_name_lower ON public.plant_pests (lower(pest_name));

-- 9. treatments (linked to diseases and/or pests; Organic/Biological first)
-- NOTE: public.plant_diseases already exists and is altered in 002_alter_plant_diseases.sql.
CREATE TABLE IF NOT EXISTS public.treatments (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL REFERENCES public.plants(id) ON DELETE RESTRICT,
    disease_id BIGINT REFERENCES public.plant_diseases(id) ON DELETE SET NULL,
    pest_id BIGINT REFERENCES public.plant_pests(id) ON DELETE SET NULL,
    type TEXT NOT NULL CHECK (type IN ('Organic', 'Biological', 'Chemical')),
    name TEXT NOT NULL,
    purpose TEXT,
    safe_usage_note TEXT,
    safety_note TEXT NOT NULL DEFAULT 'Use as per label; consult local agricultural officer / KVK before spraying.',
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_treatments_plant_id ON public.treatments (plant_id);
CREATE INDEX IF NOT EXISTS idx_treatments_disease_id ON public.treatments (disease_id);
CREATE INDEX IF NOT EXISTS idx_treatments_pest_id ON public.treatments (pest_id);

-- 10. prevention_guides
CREATE TABLE IF NOT EXISTS public.prevention_guides (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL REFERENCES public.plants(id) ON DELETE RESTRICT,
    disease_id BIGINT REFERENCES public.plant_diseases(id) ON DELETE SET NULL,
    category TEXT NOT NULL CHECK (
        category IN ('cultural', 'sanitation', 'resistant_variety', 'moisture', 'vector_control')
    ),
    guidance TEXT NOT NULL,
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_prevention_guides_plant_id ON public.prevention_guides (plant_id);
CREATE INDEX IF NOT EXISTS idx_prevention_guides_disease_id ON public.prevention_guides (disease_id);

-- 11. harvesting_guides
CREATE TABLE IF NOT EXISTS public.harvesting_guides (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT NOT NULL UNIQUE REFERENCES public.plants(id) ON DELETE RESTRICT,
    maturity_indicators TEXT,
    harvest_method TEXT,
    post_harvest_handling TEXT,
    storage_guidance TEXT,
    source TEXT NOT NULL DEFAULT 'Needs TNAU verification',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_harvesting_guides_plant_id ON public.harvesting_guides (plant_id);

-- 12. plant_sources
CREATE TABLE IF NOT EXISTS public.plant_sources (
    id BIGSERIAL PRIMARY KEY,
    plant_id BIGINT REFERENCES public.plants(id) ON DELETE SET NULL,
    organization TEXT NOT NULL,
    title TEXT NOT NULL,
    url TEXT,
    notes TEXT,
    verified_on DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_plant_sources_plant_id ON public.plant_sources (plant_id);

-- ============================================================================
-- Row Level Security (RLS) & Read-Only Grants for anon / authenticated
-- ============================================================================
DO $$
DECLARE
    tbl TEXT;
    tables TEXT[] := ARRAY[
        'plants',
        'plant_varieties',
        'growing_guides',
        'soil_requirements',
        'irrigation_guides',
        'nutrient_guides',
        'growth_stages',
        'plant_pests',
        'treatments',
        'prevention_guides',
        'harvesting_guides',
        'plant_sources'
    ];
BEGIN
    FOREACH tbl IN ARRAY tables LOOP
        EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', tbl);
        EXECUTE format('DROP POLICY IF EXISTS "Public read access" ON public.%I;', tbl);
        EXECUTE format('CREATE POLICY "Public read access" ON public.%I FOR SELECT USING (true);', tbl);
        EXECUTE format('GRANT SELECT ON public.%I TO anon, authenticated;', tbl);
    END LOOP;
END $$;
