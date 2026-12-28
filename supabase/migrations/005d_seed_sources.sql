-- ============================================================================
-- LeafLens AI — 005d_seed_sources.sql: plant_sources (4)
-- Split from 005_seed_guides_and_records.sql (exact preserved data, idempotent)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 11. plant_sources (authoritative references)
-- ----------------------------------------------------------------------------
INSERT INTO public.plant_sources (plant_id, organization, title, url, notes, verified_on)
SELECT NULL, v.organization, v.title, v.url, v.notes, NULL
FROM (VALUES
    ('TNAU Agritech Portal', 'Crop Production & Crop Protection Guides (Tamil Nadu)', 'https://agritech.tnau.ac.in/', 'Primary reference for TN crop agronomy, IPM, and verified dosages.'),
    ('ICAR', 'Indian Council of Agricultural Research Crop Institutes', 'https://icar.org.in/', 'National crop institutes (CPCRI, IIHR, IIRR, NRCB, CICR, DGR, SBI, DOGR, IISR, CTCRI, IIMR, NRCG).'),
    ('IRRI', 'Rice Knowledge Bank', 'http://www.knowledgebank.irri.org/', 'Primary reference for paddy water, nutrient, and disease management.'),
    ('Dept. of Agriculture, Tamil Nadu', 'Farmers Welfare & Krishi Vigyan Kendra (KVK)', 'https://www.tnagrisnet.tn.gov.in/', 'Always consult local agri officer / KVK before chemical sprays.')
) AS v(organization, title, url, notes)
WHERE NOT EXISTS (
    SELECT 1 FROM public.plant_sources ps
    WHERE ps.organization = v.organization AND ps.title = v.title
);
