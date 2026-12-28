-- ============================================================================
-- LeafLens AI — Phase 4A Migration 008: Seed Factual disease_aliases
-- Dynamically links English, Tamil, and scientific aliases to existing
-- rows in public.plant_diseases (zero fabricated names).
-- Strictly idempotent via ON CONFLICT DO NOTHING on functional unique index.
-- ============================================================================

INSERT INTO public.disease_aliases (disease_id, alias_text, alias_lang, source)
SELECT pd.id, pd.scientific_disease_name, 'scientific', COALESCE(NULLIF(pd.source, ''), 'Needs TNAU verification')
FROM public.plant_diseases pd
WHERE pd.scientific_disease_name IS NOT NULL
  AND trim(pd.scientific_disease_name) <> ''
ON CONFLICT DO NOTHING;

INSERT INTO public.disease_aliases (disease_id, alias_text, alias_lang, source)
SELECT pd.id, pd.disease_name_ta, 'ta', COALESCE(NULLIF(pd.source, ''), 'Needs TNAU verification')
FROM public.plant_diseases pd
WHERE pd.disease_name_ta IS NOT NULL
  AND trim(pd.disease_name_ta) <> ''
ON CONFLICT DO NOTHING;

INSERT INTO public.disease_aliases (disease_id, alias_text, alias_lang, source)
SELECT pd.id, v.alias_text, v.alias_lang, v.source
FROM (VALUES
    -- Common English / scientific / Tamil variants (matched case-insensitively to disease_name)
    ('Early Blight', 'Alternaria blight', 'en', 'Needs TNAU verification'),
    ('Early Blight', 'Target spot blight', 'en', 'Needs TNAU verification'),
    ('Early Blight', 'Alternaria solani', 'scientific', 'Needs TNAU verification'),
    ('Early Blight', 'ஆரம்பகால கருகல்', 'ta', 'Needs TNAU verification'),

    ('Late Blight', 'Phytophthora blight', 'en', 'Needs TNAU verification'),
    ('Late Blight', 'Potato late blight', 'en', 'Needs TNAU verification'),
    ('Late Blight', 'Tomato late blight', 'en', 'Needs TNAU verification'),
    ('Late Blight', 'Phytophthora infestans', 'scientific', 'Needs TNAU verification'),
    ('Late Blight', 'பிற்கால கருகல்', 'ta', 'Needs TNAU verification'),

    ('Rice Blast', 'Paddy blast', 'en', 'TNAU Agritech Portal / IRRI'),
    ('Rice Blast', 'Leaf blast', 'en', 'TNAU Agritech Portal / IRRI'),
    ('Rice Blast', 'Neck blast', 'en', 'TNAU Agritech Portal / IRRI'),
    ('Rice Blast', 'Magnaporthe oryzae', 'scientific', 'TNAU Agritech Portal / IRRI'),
    ('Rice Blast', 'நெல் குலை நோய்', 'ta', 'TNAU Agritech Portal / IRRI'),

    ('Bacterial Leaf Blight', 'BLB', 'en', 'TNAU Agritech Portal / IRRI'),
    ('Bacterial Leaf Blight', 'Xanthomonas oryzae', 'scientific', 'TNAU Agritech Portal / IRRI'),
    ('Bacterial Leaf Blight', 'பாக்டீரியா இலை கருகல்', 'ta', 'TNAU Agritech Portal / IRRI'),

    ('Sheath Blight', 'Rhizoctonia sheath blight', 'en', 'TNAU Agritech Portal / IRRI'),
    ('Sheath Blight', 'இலை உறை கருகல்', 'ta', 'TNAU Agritech Portal / IRRI'),

    ('Powdery Mildew', 'White powder disease', 'en', 'Needs TNAU verification'),
    ('Powdery Mildew', 'சாம்பல் நோய்', 'ta', 'Needs TNAU verification'),

    ('Downy Mildew', 'அடிச்சாம்பல் நோய்', 'ta', 'Needs TNAU verification'),

    ('Leaf Blight', 'இலை கருகல்', 'ta', 'Needs TNAU verification'),
    ('Bud Rot', 'Crown rot', 'en', 'Needs TNAU verification'),
    ('Bud Rot', 'குருத்து அழுகல்', 'ta', 'Needs TNAU verification'),
    ('Basal Stem Rot', 'Ganoderma wilt', 'en', 'Needs TNAU verification'),
    ('Basal Stem Rot', 'தண்டு அழுகல்', 'ta', 'Needs TNAU verification'),

    ('Anthracnose', 'Black spot fruit rot', 'en', 'Needs TNAU verification'),
    ('Anthracnose', 'கரும்புள்ளி', 'ta', 'Needs TNAU verification'),
    ('Anthracnose / Dieback', 'Fruit rot dieback', 'en', 'Needs TNAU verification'),

    ('Panama Wilt', 'Fusarium wilt of banana', 'en', 'Needs TNAU verification'),
    ('Panama Wilt', 'பனாமா வாடல்', 'ta', 'Needs TNAU verification'),
    ('Sigatoka Leaf Spot', 'Yellow Sigatoka', 'en', 'Needs TNAU verification'),
    ('Sigatoka Leaf Spot', 'Black Sigatoka', 'en', 'Needs TNAU verification'),

    ('Leaf Curl Complex', 'Chilli leaf curl', 'en', 'Needs TNAU verification'),
    ('Leaf Curl Complex', 'இலை சுருட்டு', 'ta', 'Needs TNAU verification'),

    ('Tikka Leaf Spot', 'Early and late leaf spot', 'en', 'Needs TNAU verification'),
    ('Tikka Leaf Spot', 'Cercospora leaf spot', 'en', 'Needs TNAU verification'),

    ('Red Rot', 'Colletotrichum red rot', 'en', 'Needs TNAU verification'),
    ('Red Rot', 'செவ்வழுகல்', 'ta', 'Needs TNAU verification'),
    ('Smut', 'Sugarcane whip smut', 'en', 'Needs TNAU verification'),
    ('Smut', 'கரிப்பூட்டை', 'ta', 'Needs TNAU verification'),

    ('Bacterial Wilt', 'Ralstonia wilt', 'en', 'Needs TNAU verification'),
    ('Purple Blotch', 'Alternaria porri blotch', 'en', 'Needs TNAU verification'),
    ('Basal Rot', 'Onion basal plate rot', 'en', 'Needs TNAU verification'),
    ('Rhizome Rot', 'Soft rot of turmeric', 'en', 'Needs TNAU verification'),
    ('Leaf Blotch', 'Taphrina leaf blotch', 'en', 'Needs TNAU verification'),

    ('Cassava Mosaic Disease', 'CMD', 'en', 'Needs TNAU verification'),
    ('Cassava Mosaic Disease', 'Tapioca mosaic', 'en', 'Needs TNAU verification'),
    ('Tuber Rot', 'Root rot of tapioca', 'en', 'Needs TNAU verification'),
    ('Turcicum Leaf Blight', 'Northern corn leaf blight', 'en', 'Needs TNAU verification'),
    ('Alternaria Leaf Spot', 'Cotton leaf spot', 'en', 'Needs TNAU verification'),
    ('Bacterial Blight', 'Angular leaf spot', 'en', 'Needs TNAU verification')
) AS v(disease_name_match, alias_text, alias_lang, source)
JOIN public.plant_diseases pd
  ON lower(trim(pd.disease_name)) = lower(trim(v.disease_name_match))
ON CONFLICT DO NOTHING;
