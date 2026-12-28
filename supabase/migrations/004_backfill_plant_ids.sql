-- ============================================================================
-- LeafLens AI — Phase 2 Migration 004: Backfill plant_diseases.plant_id
-- Matches existing plant_diseases rows against public.plants using:
--   1. lower(trim(plant_name)) = lower(english_name)
--   2. trim(plant_name) = tamil_name
--   3. lower(trim(plant_name)) = ANY(common_aliases)
-- Unmatched rows safely remain plant_id IS NULL (zero deletions/overwrites).
-- ============================================================================

UPDATE public.plant_diseases pd
SET plant_id = p.id
FROM public.plants p
WHERE pd.plant_id IS NULL
  AND (
      lower(trim(pd.plant_name)) = lower(p.english_name)
      OR trim(pd.plant_name) = p.tamil_name
      OR lower(trim(pd.plant_name)) = ANY(
          SELECT lower(a) FROM unnest(p.common_aliases) AS a
      )
  );

-- Optional diagnostic query (read-only) to inspect any unmatched rows:
-- SELECT id, plant_name, disease_name, plant_id
-- FROM public.plant_diseases
-- WHERE plant_id IS NULL;
