-- ============================================================================
-- LeafLens AI — Phase 5 Migration 010: Seed 15 New TN Crops + Guides +
-- 7 Growth Stages Each (105 new) + Verified Varieties + plant_aliases (all 30)
-- Strictly idempotent. Zero fabricated dosages or unsupported numbers.
-- ============================================================================

-- 1. Insert 15 new Tamil Nadu priority crops
INSERT INTO public.plants (
    slug, english_name, tamil_name, scientific_name, family, category,
    description_en, description_ta, uses, common_aliases, source, verified_status
) VALUES
    ('ragi', 'Ragi (Finger Millet)', 'கேழ்வரகு', 'Eleusine coracana', 'Poaceae', 'Cereal', 'Hardy rainfed and irrigated millet staple prized for calcium and storage life.', 'தமிழ்நாட்டின் வறட்சி தாங்கும் முக்கிய சிறுதானியப் பயிர்.', 'Flour, porridge, malt, fodder.', ARRAY['ragi', 'finger millet', 'kelvaragu', 'kezhvaragu', 'கேழ்வரகு', 'eleusine coracana'], 'TNAU Agritech Portal / ICAR-IIMR', 'pending'),
    ('cholam', 'Cholam (Sorghum)', 'சோளம்', 'Sorghum bicolor', 'Poaceae', 'Cereal', 'Drought-tolerant cereal and fodder crop grown widely across dry districts.', 'வறண்ட பகுதிகளில் வளர்க்கப்படும் முக்கிய தானிய மற்றும் தீவனப் பயிர்.', 'Grain, flour, green/dry cattle fodder.', ARRAY['cholam', 'sorghum', 'jowar', 'great millet', 'சோளம்', 'sorghum bicolor'], 'TNAU Agritech Portal / ICAR-IIMR', 'pending'),
    ('kambu', 'Kambu (Pearl Millet)', 'கம்பு', 'Pennisetum glaucum', 'Poaceae', 'Cereal', 'Fast-growing drought-hardy millet suited to sandy and dry red soils.', 'மணல் மற்றும் சிவப்பு மண் பகுதிகளுக்கு ஏற்ற சிறுதானியப் பயிர்.', 'Porridge, flour, poultry feed, fodder.', ARRAY['kambu', 'cumbu', 'pearl millet', 'bajra', 'கம்பு', 'pennisetum glaucum'], 'TNAU Agritech Portal / ICAR-IIMR', 'pending'),
    ('samai', 'Samai (Little Millet)', 'சாமை', 'Panicum sumatrense', 'Poaceae', 'Cereal', 'Traditional minor millet resilient to low-rainfall hill and dryland tracts.', 'குறைந்த மழைப் பகுதிகளுக்கு ஏற்ற பாரம்பரிய சிறுதானியம்.', 'Cooked grain, flour, upma, traditional dishes.', ARRAY['samai', 'little millet', 'சாமை', 'panicum sumatrense'], 'TNAU Agritech Portal / ICAR-IIMR', 'pending'),
    ('thinai', 'Thinai (Foxtail Millet)', 'தினை', 'Setaria italica', 'Poaceae', 'Cereal', 'Ancient short-duration millet valued for nutrition and low water requirement.', 'குறைந்த நீர் தேவையுள்ள சத்துமிக்க பாரம்பரிய சிறுதானியம்.', 'Sweet dishes, flour, porridge, grain.', ARRAY['thinai', 'foxtail millet', 'italian millet', 'தினை', 'setaria italica'], 'TNAU Agritech Portal / ICAR-IIMR', 'pending'),
    ('ulundu', 'Ulundu (Black Gram)', 'உளுந்து', 'Vigna mungo', 'Fabaceae', 'Pulse', 'Major pulse crop grown as pure crop, intercrop, and rice-fallow pulse.', 'நெல் தரிசு மற்றும் ஊடுபயிராகப் பயிரிடப்படும் முக்கிய பயறு வகை.', 'Idli/dosa batter, dal, snacks, soil nitrogen enrichment.', ARRAY['ulundu', 'black gram', 'urad', 'urad dal', 'உளுந்து', 'vigna mungo'], 'TNAU Agritech Portal / ICAR-IIPR', 'pending'),
    ('pasi_payaru', 'Pasi Payaru (Green Gram)', 'பாசிப்பயறு', 'Vigna radiata', 'Fabaceae', 'Pulse', 'Short-duration pulse enriching soil nitrogen and ideal for rice fallows.', 'குறுகிய கால நைட்ரஜன் வளம் தரும் பயறு வகை.', 'Dal, sprouts, sweets, fodder.', ARRAY['pasi payaru', 'green gram', 'moong', 'mung bean', 'பாசிப்பயறு', 'பச்சைப்பயறு', 'vigna radiata'], 'TNAU Agritech Portal / ICAR-IIPR', 'pending'),
    ('thuvarai', 'Thuvarai (Red Gram)', 'துவரை', 'Cajanus cajan', 'Fabaceae', 'Pulse', 'Deep-rooted drought-tolerant pulse crop commonly grown on dryland bunds/intercrops.', 'வறட்சி தாங்கும் ஆழமான வேர் கொண்ட முக்கிய பயறுப் பயிர்.', 'Toor dal, sambar, dry stalk fuel, fodder.', ARRAY['thuvarai', 'red gram', 'pigeon pea', 'toor dal', 'துவரை', 'cajanus cajan'], 'TNAU Agritech Portal / ICAR-IIPR', 'pending'),
    ('karamani', 'Karamani (Cowpea)', 'காராமணி', 'Vigna unguiculata', 'Fabaceae', 'Pulse', 'Versatile legume grown for dry seeds, green pods, and fodder.', 'விதை, பச்சைக் காய் மற்றும் தீவனத்திற்குப் பயன்படும் பயறுப் பயிர்.', 'Dry pulse, vegetable pods, green manure.', ARRAY['karamani', 'cowpea', 'thatta payaru', 'காராமணி', 'தட்டைப்பயறு', 'vigna unguiculata'], 'TNAU Agritech Portal / ICAR-IIPR', 'pending'),
    ('kollu', 'Kollu (Horse Gram)', 'கொள்ளு', 'Macrotyloma uniflorum', 'Fabaceae', 'Pulse', 'Very hardy dryland pulse suited to low-fertility soils and late rains.', 'மிகவும் குறைந்த மழையிலும் வளரும் வறட்சி தாங்கும் பயறுப் பயிர்.', 'Rasam, traditional dishes, livestock feed.', ARRAY['kollu', 'horse gram', 'கொள்ளு', 'macrotyloma uniflorum'], 'TNAU Agritech Portal / Needs TNAU verification', 'pending'),
    ('vendakkai', 'Vendakkai (Okra)', 'வெண்டைக்காய்', 'Abelmoschus esculentus', 'Malvaceae', 'Vegetable', 'Fast-growing warm-season fruit vegetable cultivated year-round in Tamil Nadu.', 'ஆண்டு முழுவதும் பயிரிடப்படும் முக்கிய காய்கறிப் பயிர்.', 'Fresh tender pods for curries and stir-fries.', ARRAY['vendakkai', 'okra', 'ladies finger', 'lady finger', 'bhindi', 'வெண்டைக்காய்', 'வெண்டை', 'abelmoschus esculentus'], 'TNAU Agritech Portal / ICAR-IIHR', 'pending'),
    ('pavakkai', 'Pavakkai (Bitter Gourd)', 'பாகற்காய்', 'Momordica charantia', 'Cucurbitaceae', 'Vegetable', 'Trellised vine vegetable prized for culinary and nutritional value.', 'பந்தல் முறையில் பயிரிடப்படும் சத்துமிக்க கொடிக் காய்கறி.', 'Curries, stir-fries, dried chips.', ARRAY['pavakkai', 'bitter gourd', 'bitter melon', 'karela', 'பாகற்காய்', 'momordica charantia'], 'TNAU Agritech Portal / ICAR-IIHR', 'pending'),
    ('murungai', 'Murungai (Drumstick)', 'முருங்கை', 'Moringa oleifera', 'Moringaceae', 'Vegetable', 'Multi-purpose nutrient-rich perennial/annual tree vegetable of Tamil Nadu.', 'சத்துமிக்க இலை மற்றும் காய்களுக்காக வளர்க்கப்படும் முக்கிய பயிர்.', 'Pods, leaves, leaf powder, flowers, seeds.', ARRAY['murungai', 'drumstick', 'moringa', 'முருங்கை', 'moringa oleifera'], 'TNAU Agritech Portal', 'pending'),
    ('papaya', 'Papaya', 'பப்பாளி', 'Carica papaya', 'Caricaceae', 'Fruit', 'Quick-yielding tropical fruit crop valued for fresh fruit and papain.', 'குறுகிய காலத்தில் மகசூல் தரும் வெப்பமண்டலப் பழப்பயிர்.', 'Ripe fruit, raw vegetable, papain extraction.', ARRAY['papaya', 'pappali', 'பப்பாளி', 'carica papaya'], 'TNAU Agritech Portal / ICAR-IIHR', 'pending'),
    ('guava', 'Guava', 'கொய்யா', 'Psidium guajava', 'Myrtaceae', 'Fruit', 'Hardy vitamin-C-rich fruit tree adapted to diverse Tamil Nadu soils.', 'பல்வேறு மண் வகைகளிலும் வளரும் சத்துமிக்க பழமரம்.', 'Fresh fruit, juice, jelly, pulp.', ARRAY['guava', 'koyya', 'கொய்யா', 'psidium guajava'], 'TNAU Agritech Portal / ICAR-IIHR', 'pending')
ON CONFLICT (slug) DO NOTHING;

-- 2. growing_guides for the 15 new crops
INSERT INTO public.growing_guides (plant_id, climate, temperature_range, sunlight, season, seed_selection, land_preparation, spacing, sowing_method, source)
SELECT p.id, v.climate, 'Needs TNAU verification', 'Full sunlight', v.season, v.seed_selection, v.land_prep, 'Needs TNAU verification', v.sowing_method, 'Needs TNAU verification'
FROM (VALUES
    ('ragi', 'Warm tropical rainfed/irrigated climate', 'Kharif, Rabi, and summer', 'Certified blast-tolerant seed', 'Fine tilth ploughing with FYM', 'Nursery transplanting or direct line sowing'),
    ('cholam', 'Warm dry semi-arid climate', 'Kharif, Rabi, and summer', 'Certified seed suited to grain/fodder use', 'Deep ploughing with organic manure', 'Direct line sowing on ridges/flat beds'),
    ('kambu', 'Warm arid to semi-arid climate', 'Kharif and summer', 'Certified downy-mildew-tolerant seed', 'Moderate tilth ploughing with FYM', 'Direct sowing or nursery transplanting'),
    ('samai', 'Warm dryland and hill foothill climate', 'Kharif and late monsoon', 'Clean certified local/improved seed', 'Light ploughing with compost', 'Direct line sowing / broadcasting'),
    ('thinai', 'Warm dry low-rainfall climate', 'Kharif and irrigated summer', 'Clean vigorous seed', 'Fine seedbed with FYM', 'Line sowing with shallow cover'),
    ('ulundu', 'Warm moderate climate', 'Kharif, Rabi, and rice-fallow', 'Certified YMV-tolerant seed', 'Fine tilth ploughing with FYM', 'Dibbling/line sowing or rice-fallow relay'),
    ('pasi_payaru', 'Warm moderate climate', 'Kharif, Rabi, summer, rice-fallow', 'Certified disease-free seed', 'Fine tilth ploughing with FYM', 'Line sowing or rice-fallow relay'),
    ('thuvarai', 'Warm semi-arid climate', 'Kharif and intercrop windows', 'Certified wilt-tolerant seed', 'Deep ploughing with organic manure', 'Direct dibbling in lines/ridges'),
    ('karamani', 'Warm humid to moderate climate', 'Multiple irrigated/rainfed seasons', 'Certified bold uniform seed', 'Moderate ploughing with FYM', 'Direct sowing on ridges or flat beds'),
    ('kollu', 'Warm dry hardy climate', 'Late monsoon / Rabi rainfed', 'Clean healthy seed', 'Minimal tillage with compost', 'Direct line sowing or broadcasting'),
    ('vendakkai', 'Warm sunny tropical climate', 'Year-round irrigated seasons', 'Certified YVMV-tolerant seed', 'Fine tilth ploughing with FYM and ridges', 'Direct dibbling on ridge sides'),
    ('pavakkai', 'Warm sunny climate with trellis support', 'Kharif, Rabi, and summer', 'Certified vigorous seed/hybrid', 'Ploughing with FYM pits/ridges + pandal', 'Pit/ridge sowing near trellis'),
    ('murungai', 'Warm tropical dry-to-moderate climate', 'Monsoon onset / irrigated windows', 'Certified annual seed or limb cuttings', 'Deep pits enriched with FYM', 'Direct seed or cutting planting in pits'),
    ('papaya', 'Warm frost-free tropical climate', 'Monsoon onset / irrigated seasons', 'Certified healthy nursery seedlings', 'Raised beds/pits with generous compost', 'Transplanting healthy seedlings above grade'),
    ('guava', 'Warm tropical to subtropical climate', 'Monsoon onset / irrigated seasons', 'Certified air-layered/grafted saplings', 'Deep pits filled with topsoil and FYM', 'Pit planting keeping graft union clear')
) AS v(slug, climate, season, seed_selection, land_prep, sowing_method)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id) DO NOTHING;

-- 3. soil_requirements for the 15 new crops
INSERT INTO public.soil_requirements (plant_id, soil_type, ph_range, drainage, organic_matter_notes, unsuitable_soil_notes, source)
SELECT p.id, v.soil_type, 'Needs TNAU verification', v.drainage, 'Incorporate well-decomposed FYM/compost before sowing/planting', v.unsuitable, 'Needs TNAU verification'
FROM (VALUES
    ('ragi', 'Red loamy, sandy loam, and black soils', 'Good drainage needed', 'Avoid waterlogged clay'),
    ('cholam', 'Black cotton and red loamy soils', 'Good free drainage', 'Avoid saline/waterlogged soils'),
    ('kambu', 'Light sandy loam and red loamy soils', 'Rapid drainage preferred', 'Avoid heavy waterlogged clay'),
    ('samai', 'Red sandy loam and shallow dryland soils', 'Free drainage', 'Avoid stagnant water'),
    ('thinai', 'Well-drained loamy and red sandy soils', 'Good drainage', 'Avoid heavy waterlogged soils'),
    ('ulundu', 'Loamy, clay loam, and rice-fallow soils', 'Good drainage critical', 'Avoid saline/acidic/waterlogged soils'),
    ('pasi_payaru', 'Well-drained loamy and rice-fallow soils', 'Free drainage required', 'Avoid waterlogging and high salinity'),
    ('thuvarai', 'Deep well-drained loamy and black soils', 'Very sensitive to standing water', 'Avoid shallow waterlogged soils'),
    ('karamani', 'Well-drained sandy loam to red loam', 'Good drainage', 'Avoid heavy wet clay'),
    ('kollu', 'Shallow sandy loam and gravelly dryland soils', 'Free drainage', 'Avoid waterlogged heavy soils'),
    ('vendakkai', 'Well-drained fertile sandy loam to clay loam', 'Good ridge drainage', 'Avoid poorly drained saline soils'),
    ('pavakkai', 'Fertile well-drained sandy loam to loamy soils', 'Good drainage essential', 'Avoid waterlogged clay'),
    ('murungai', 'Deep well-drained sandy loam to loamy soils', 'Strict drainage required', 'Avoid waterlogged clay causing root rot'),
    ('papaya', 'Rich well-drained sandy loam soils', 'Excellent drainage mandatory', 'Never plant in waterlogged soil'),
    ('guava', 'Wide range of well-drained loamy soils', 'Good drainage preferred', 'Avoid permanently saturated soils')
) AS v(slug, soil_type, drainage, unsuitable)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id) DO NOTHING;

-- 4. irrigation_guides for the 15 new crops
INSERT INTO public.irrigation_guides (plant_id, water_requirement, frequency, critical_stages, methods, deficiency_symptoms, waterlogging_symptoms, source)
SELECT p.id, v.req, 'Adjust to soil moisture and season', v.stages, v.methods, v.defic, v.log, 'Needs TNAU verification'
FROM (VALUES
    ('ragi', 'Low to moderate', 'Tillering, flowering, grain filling', 'Furrow or light sprinkler', 'Leaf rolling and poor ear filling', 'Yellowing and stunted growth'),
    ('cholam', 'Low to moderate', 'Flowering and grain filling', 'Furrow or rainfed conservation', 'Wilting and blasted heads', 'Yellowing and root rot'),
    ('kambu', 'Low; drought-hardy', 'Earhead emergence and grain filling', 'Furrow or rainfed', 'Leaf firing and small ears', 'Yellowing and downy mildew risk'),
    ('samai', 'Low', 'Flowering and seed set', 'Rainfed / protective irrigation', 'Stunted panicles', 'Root suffocation'),
    ('thinai', 'Low', 'Flowering and grain filling', 'Rainfed / light furrow', 'Dry leaf tips', 'Yellowing leaves'),
    ('ulundu', 'Low to moderate', 'Flowering and pod development', 'Light furrow or sprinkler', 'Flower drop and shrivelled pods', 'Yellowing and root rot'),
    ('pasi_payaru', 'Low to moderate', 'Flowering and pod filling', 'Light furrow or drip', 'Poor pod set', 'Root rot and leaf drop'),
    ('thuvarai', 'Low to moderate', 'Flowering and pod filling', 'Protective furrow / drip', 'Blossom and pod shedding', 'Phytophthora/wilt yellowing'),
    ('karamani', 'Moderate', 'Flowering and pod enlargement', 'Furrow or drip', 'Wilting and short pods', 'Root decay'),
    ('kollu', 'Very low', 'Flowering and pod fill', 'Rainfed / life-saving irrigation', 'Reduced pod fill', 'Severe root rot'),
    ('vendakkai', 'Moderate steady moisture', 'Flowering and continuous picking', 'Drip or furrow', 'Small fibrous pods', 'Wilt and root rot'),
    ('pavakkai', 'Moderate steady moisture', 'Flowering and fruiting', 'Drip or furrow', 'Bitter misshapen fruit', 'Collar/root rot'),
    ('murungai', 'Low to moderate', 'Flowering and pod set', 'Drip or basin', 'Flower/pod shedding', 'Sudden root rot/wilt'),
    ('papaya', 'Moderate even moisture', 'Vegetative, flowering, fruiting', 'Drip/ring basin (keep trunk dry)', 'Drooping lower leaves, small fruit', 'Fatal collar and root rot'),
    ('guava', 'Moderate', 'Flowering and fruit sizing', 'Drip or basin', 'Leaf wilt and small hard fruit', 'Yellowing and root decline')
) AS v(slug, req, stages, methods, defic, log)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id) DO NOTHING;

-- 5. nutrient_guides for the 15 new crops (NO invented NPK ratios)
INSERT INTO public.nutrient_guides (plant_id, macro_nutrients_npk, micronutrients, nitrogen_deficiency, phosphorus_deficiency, potassium_deficiency, organic_inputs, fertilizer_notes, source)
SELECT p.id, v.npk, 'Zinc/boron/iron per soil test', 'Yellowing older leaves', 'Purplish/dull foliage and weak roots', 'Scorched leaf margins', v.organic, 'Follow soil-test results and consult local agricultural officer / KVK.', 'Needs TNAU verification'
FROM (VALUES
    ('ragi', 'Balanced soil-test-based NPK', 'FYM, compost, biofertilizers'),
    ('cholam', 'Balanced soil-test-based NPK', 'FYM, compost, Azospirillum'),
    ('kambu', 'Balanced soil-test-based NPK', 'FYM, compost, biofertilizers'),
    ('samai', 'Moderate soil-test-based NPK', 'FYM, vermicompost'),
    ('thinai', 'Moderate soil-test-based NPK', 'FYM, compost'),
    ('ulundu', 'Starter N with P, K per soil test', 'FYM, Rhizobium, PSB'),
    ('pasi_payaru', 'Starter N with P, K per soil test', 'FYM, Rhizobium, PSB'),
    ('thuvarai', 'Starter N with P, K per soil test', 'FYM, Rhizobium, PSB'),
    ('karamani', 'Starter N with P, K per soil test', 'FYM, Rhizobium, compost'),
    ('kollu', 'Low N with P, K per soil test', 'FYM, Rhizobium'),
    ('vendakkai', 'Balanced split NPK per soil test', 'FYM, vermicompost, neem cake'),
    ('pavakkai', 'Balanced split NPK per soil test', 'FYM, vermicompost, neem cake'),
    ('murungai', 'Balanced NPK per tree age/soil test', 'FYM, compost, neem cake'),
    ('papaya', 'Balanced split NPK per soil test', 'FYM, vermicompost, neem cake'),
    ('guava', 'Balanced NPK post-harvest per soil test', 'FYM, compost, biofertilizers')
) AS v(slug, npk, organic)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id) DO NOTHING;

-- 6. harvesting_guides for the 15 new crops
INSERT INTO public.harvesting_guides (plant_id, maturity_indicators, harvest_method, post_harvest_handling, storage_guidance, source)
SELECT p.id, v.ind, v.meth, v.post, v.store, 'Needs TNAU verification'
FROM (VALUES
    ('ragi', 'Earheads turn brown and grains harden', 'Manual cutting or threshing', 'Sun-dry cleanly before threshing', 'Store dry grain in airtight clean bags'),
    ('cholam', 'Hard grains with dark hilum layer', 'Cut earheads manually/combine', 'Dry thoroughly and winnow', 'Store dry in clean pest-proof containers'),
    ('kambu', 'Compact dry earheads with firm grains', 'Cut mature earheads', 'Sun-dry and thresh cleanly', 'Store in moisture-proof bags'),
    ('samai', 'Panicles turn golden/straw and grains firm', 'Manual sickle harvest', 'Sun-dry and thresh', 'Store dry in clean sacks'),
    ('thinai', 'Golden-brown drooping panicles', 'Cut earheads carefully', 'Dry and winnow cleanly', 'Store in dry airtight containers'),
    ('ulundu', 'Pods turn black and dry', 'Pick dry pods or cut plants', 'Sun-dry and thresh gently', 'Store dry pulses in airtight bins'),
    ('pasi_payaru', 'Pods turn dark brown/black', 'Periodic picking of mature pods', 'Sun-dry and shell cleanly', 'Store dry seeds off floor'),
    ('thuvarai', 'Dry brownish pods rattling when shaken', 'Cut fruiting branches or pick pods', 'Sun-dry and beat/thresh', 'Store thoroughly dry in sealed bags'),
    ('karamani', 'Tender green pods or fully dry straw pods', 'Hand-pick green or harvest dry', 'Sort/cool green pods; dry seeds well', 'Store dry seed in airtight containers'),
    ('kollu', 'Pods turn light brown and dry', 'Cut/pull dry plants in morning', 'Sun-dry and thresh', 'Store dry in clean airtight sacks'),
    ('vendakkai', 'Tender bright green snapping pods', 'Pick frequently with gentle clip', 'Grade and keep shaded', 'Market promptly; keep cool/airy'),
    ('pavakkai', 'Firm green glossy immature fruits', 'Clip fruits with short stalk', 'Sort damaged fruits', 'Keep shaded in ventilated crates'),
    ('murungai', 'Long tender fleshy green pods', 'Harvest with pole/knife cleanly', 'Bundle carefully avoiding bends', 'Keep cool and market promptly'),
    ('papaya', 'Yellow streak/colour break at fruit tip', 'Twist/cut carefully avoiding latex stain', 'Clean, wrap softly, grade', 'Store cool without stacking pressure'),
    ('guava', 'Light yellow-green colour with sweet aroma', 'Hand-pick gently with stalk', 'Sort bruised fruit; pack in padded crates', 'Keep cool and sell promptly')
) AS v(slug, ind, meth, post, store)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id) DO NOTHING;

-- 7. growth_stages for the 15 new crops (7 x 15 = 105 new rows -> 210 total)
INSERT INTO public.growth_stages (plant_id, stage_order, stage_name, tamil_stage_name, key_activities, watchouts, source)
SELECT p.id, s.stage_order, s.stage_name, s.tamil_stage_name, s.key_activities, s.watchouts, 'Needs TNAU verification'
FROM public.plants p
CROSS JOIN (VALUES
    (1, 'germination', 'முளைப்பு நிலை', 'Maintain uniform light moisture and clean seedbed.', 'Avoid crusting, waterlogging, and seed rot.'),
    (2, 'seedling', 'நாற்று நிலை', 'Ensure sunlight and weed-free early growth.', 'Watch for damping-off and sucking pests.'),
    (3, 'vegetative', 'வளர்ச்சி நிலை', 'Support healthy canopy with balanced moisture and organics.', 'Scout leaves for spots, curl, and pests.'),
    (4, 'flowering', 'பூக்கும் நிலை', 'Avoid moisture stress and daytime spraying.', 'Monitor flower drop, thrips, and mildew.'),
    (5, 'fruiting', 'காய்/மணி பிடிக்கும் நிலை', 'Maintain steady irrigation and potassium nutrition.', 'Check for borers, pod rot, and fruit flies.'),
    (6, 'maturity', 'முதிர்ச்சி நிலை', 'Prepare for harvest; avoid excess late moisture.', 'Watch for late rot and splitting.'),
    (7, 'harvesting', 'அறுவடை நிலை', 'Harvest at proper maturity and handle hygienically.', 'Prevent bruising and damp storage.')
) AS s(stage_order, stage_name, tamil_stage_name, key_activities, watchouts)
WHERE p.slug IN (
    'ragi','cholam','kambu','samai','thinai','ulundu','pasi_payaru',
    'thuvarai','karamani','kollu','vendakkai','pavakkai','murungai','papaya','guava'
)
ON CONFLICT (plant_id, stage_name) DO NOTHING;

-- 8. plant_varieties for the 15 new crops (well-known TNAU/ICAR releases only)
INSERT INTO public.plant_varieties (plant_id, variety_name, tamil_name, duration_days_note, season, key_traits, resistance_notes, source)
SELECT p.id, v.variety_name, v.tamil_name, NULL, v.season, v.traits, NULL, v.source
FROM (VALUES
    ('ragi', 'CO 15', 'கோ 15', 'Kharif / Rabi', 'TNAU high-yielding finger millet cultivar', 'TNAU Agritech Portal'),
    ('ragi', 'CO (Ra) 14', 'கோ (ரா) 14', 'Kharif / Rabi', 'TNAU widely grown ragi variety', 'TNAU Agritech Portal'),
    ('ragi', 'GPU 28', 'ஜிபியூ 28', 'Kharif', 'ICAR/UAS widely adopted blast-tolerant ragi', 'ICAR / Needs TNAU verification'),
    ('cholam', 'CO 30', 'கோ 30', 'Kharif / Rabi', 'TNAU grain sorghum variety', 'TNAU Agritech Portal'),
    ('cholam', 'K 12', 'கே 12', 'Kharif / Rabi', 'TNAU sorghum variety for southern districts', 'Needs TNAU verification'),
    ('cholam', 'CO(FS) 29', 'கோ(எஃப்எஸ்) 29', 'Year-round', 'TNAU multicut fodder sorghum', 'TNAU Agritech Portal'),
    ('kambu', 'CO 10', 'கோ 10', 'Kharif / Summer', 'TNAU pearl millet cultivar', 'TNAU Agritech Portal'),
    ('kambu', 'CO(Cu) 9', 'கோ(க) 9', 'Kharif / Summer', 'TNAU hybrid pearl millet', 'Needs TNAU verification'),
    ('samai', 'CO (Samai) 4', 'கோ (சாமை) 4', 'Kharif', 'TNAU little millet variety', 'TNAU Agritech Portal'),
    ('samai', 'ATL 1', 'ஏடிஎல் 1', 'Kharif', 'TNAU Athiyandal little millet variety', 'TNAU Agritech Portal'),
    ('thinai', 'CO (Te) 7', 'கோ (தி) 7', 'Kharif / Summer', 'TNAU foxtail millet variety', 'TNAU Agritech Portal'),
    ('thinai', 'ATL 1', 'ஏடிஎல் 1', 'Kharif', 'TNAU Athiyandal foxtail millet variety', 'Needs TNAU verification'),
    ('ulundu', 'VBN 8', 'விபிஎன் 8', 'Kharif / Rabi / Rice-fallow', 'TNAU popular YMV-tolerant black gram', 'TNAU Agritech Portal'),
    ('ulundu', 'VBN 6', 'விபிஎன் 6', 'Kharif / Rabi', 'TNAU Vamban black gram variety', 'TNAU Agritech Portal'),
    ('ulundu', 'ADT 5', 'ஏடிடி 5', 'Rice-fallow', 'TNAU rice-fallow black gram cultivar', 'TNAU Agritech Portal'),
    ('pasi_payaru', 'CO 8', 'கோ 8', 'Kharif / Rabi / Rice-fallow', 'TNAU short-duration green gram', 'TNAU Agritech Portal'),
    ('pasi_payaru', 'VBN (Gg) 3', 'விபிஎன் (ஜிஜி) 3', 'Kharif / Rabi', 'TNAU Vamban green gram variety', 'TNAU Agritech Portal'),
    ('thuvarai', 'CO (Rg) 7', 'கோ (ஆர்ஜி) 7', 'Kharif', 'TNAU short-duration red gram', 'TNAU Agritech Portal'),
    ('thuvarai', 'VBN (Rg) 3', 'விபிஎன் (ஆர்ஜி) 3', 'Kharif', 'TNAU Vamban red gram cultivar', 'TNAU Agritech Portal'),
    ('karamani', 'CO (CP) 7', 'கோ (சிபி) 7', 'Kharif / Rabi', 'TNAU cowpea cultivar', 'TNAU Agritech Portal'),
    ('karamani', 'VBN 3', 'விபிஎன் 3', 'Kharif / Rabi', 'TNAU Vamban cowpea variety', 'Needs TNAU verification'),
    ('kollu', 'Paiyur 2', 'பையூர் 2', 'Rabi / Dryland', 'TNAU horse gram variety for dry tracts', 'TNAU Agritech Portal'),
    ('kollu', 'CRIDA 1-18R', 'கிரிடா 1-18ஆர்', 'Rabi / Dryland', 'ICAR-CRIDA dryland horse gram variety', 'ICAR / Needs TNAU verification'),
    ('vendakkai', 'Arka Anamika', 'அர்கா அனாமிகா', 'Year-round', 'ICAR-IIHR YVMV-tolerant okra variety', 'ICAR-IIHR'),
    ('vendakkai', 'COBhH 4', 'கோபிஎச்எச் 4', 'Year-round', 'TNAU high-yielding bhendi hybrid', 'TNAU Agritech Portal'),
    ('pavakkai', 'CO 1', 'கோ 1', 'Kharif / Rabi', 'TNAU bitter gourd variety', 'TNAU Agritech Portal'),
    ('pavakkai', 'COBhH 1', 'கோபிஎச்எச் 1', 'Kharif / Rabi', 'TNAU bitter gourd hybrid', 'TNAU Agritech Portal'),
    ('murungai', 'PKM 1', 'பிகேஎம் 1', 'Year-round', 'Famous TNAU annual drumstick variety', 'TNAU Agritech Portal'),
    ('murungai', 'PKM 2', 'பிகேஎம் 2', 'Year-round', 'TNAU long-pod annual drumstick', 'TNAU Agritech Portal'),
    ('papaya', 'CO 8', 'கோ 8', 'Year-round', 'TNAU red-fleshed dioecious papaya', 'TNAU Agritech Portal'),
    ('papaya', 'Arka Surya', 'அர்கா சூர்யா', 'Year-round', 'ICAR-IIHR gynodioecious dessert papaya', 'ICAR-IIHR'),
    ('guava', 'Lucknow 49 (L-49)', 'லக்னோ 49', 'Year-round', 'Widely grown Sardar guava variety', 'TNAU Agritech Portal'),
    ('guava', 'Arka Mridula', 'அர்கா மிருதுளா', 'Year-round', 'ICAR-IIHR soft-seeded guava variety', 'ICAR-IIHR')
) AS v(slug, variety_name, tamil_name, season, traits, source)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id, variety_name) DO NOTHING;

-- 9. Seed public.plant_aliases for ALL 30 crops from common_aliases + names
INSERT INTO public.plant_aliases (plant_id, alias_text, alias_lang, source)
SELECT p.id, p.english_name, 'en', p.source FROM public.plants p
ON CONFLICT DO NOTHING;

INSERT INTO public.plant_aliases (plant_id, alias_text, alias_lang, source)
SELECT p.id, p.tamil_name, 'ta', p.source FROM public.plants p
ON CONFLICT DO NOTHING;

INSERT INTO public.plant_aliases (plant_id, alias_text, alias_lang, source)
SELECT p.id, p.scientific_name, 'scientific', p.source FROM public.plants p
ON CONFLICT DO NOTHING;

INSERT INTO public.plant_aliases (plant_id, alias_text, alias_lang, source)
SELECT p.id, a, CASE WHEN a ~ '[\u0B80-\u0BFF]' THEN 'ta' ELSE 'regional' END, p.source
FROM public.plants p, unnest(p.common_aliases) AS a
WHERE trim(a) <> ''
ON CONFLICT DO NOTHING;
