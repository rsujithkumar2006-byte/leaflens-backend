-- ============================================================================
-- LeafLens AI — 005c_seed_pests_and_treatments.sql: plant_pests (18) + treatments (15) + prevention_guides (15)
-- Split from 005_seed_guides_and_records.sql (exact preserved data, idempotent)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 8. plant_pests (1-2 common pests per crop; 22 rows)
-- ----------------------------------------------------------------------------
INSERT INTO public.plant_pests (
    plant_id, pest_name, tamil_name, scientific_name, damage_symptoms,
    identification, prevention, ipm_practices, management_notes, source
)
SELECT p.id, v.pest_name, v.tamil_name, v.scientific_name, v.damage_symptoms,
       v.identification, v.prevention, v.ipm_practices, v.management_notes, v.source
FROM (VALUES
    ('coconut', 'Rhinoceros Beetle', 'காண்டாமிருக வண்டு', 'Oryctes rhinoceros', 'V-shaped geometric cuts on unfolded fronds; bored holes near crown', 'Large dark brown beetle with curved horn', 'Keep manure pits covered and remove rotting logs', 'Hook out beetles manually; pheromone traps per TNAU/CPCRI', 'Use organic sanitation and consult KVK for IPM.', 'Needs TNAU verification'),
    ('coconut', 'Eriophyid Mite', 'எரியோபைட் சிலந்திப் பூச்சி', 'Aceria guerreronis', 'Triangular yellowish-brown scarred patches beneath perianth on young nuts', 'Microscopic mite hiding under nut bracts', 'Maintain balanced irrigation and nutrition', 'Conserve predatory mites; neem-based eco options per KVK', 'Consult local agri officer / KVK.', 'Needs TNAU verification'),
    ('mango', 'Mango Hopper', 'மா தத்துப்பூச்சி', 'Idioscopus spp.', 'Drying blossoms, sticky honeydew, and black sooty mould on leaves', 'Small wedge-shaped jumping insects on flowers', 'Prune crowded canopy for sunlight and airflow', 'Early blossom monitoring and yellow sticky traps', 'Consult KVK before spraying during flowering to protect bees.', 'Needs TNAU verification'),
    ('paddy', 'Stem Borer', 'தண்டுத் துளைப்பான்', 'Scirpophaga incertulas', 'Dead heart in young plants and white earhead at panicle stage', 'Straw-coloured moth; caterpillar inside stem', 'Clip seedling tips before transplanting; clear stubble', 'Light/pheromone traps and egg-parasitoid conservation', 'Follow TNAU/IRRI IPM thresholds.', 'TNAU Agritech Portal / IRRI'),
    ('paddy', 'Brown Planthopper', 'புகையான்', 'Nilaparvata lugens', 'Circular patches of drying yellow-brown plants (hopper burn)', 'Small brownish hoppers clustered at stem base', 'Avoid excess nitrogen and continuous deep standing water', 'AWD irrigation, alleyways, conserve spiders/mirid bugs', 'Consult local agri officer / IRRI guidance.', 'TNAU Agritech Portal / IRRI'),
    ('banana', 'Pseudostem Weevil', 'தண்டுக் கூன்வண்டு', 'Odoiporus longicollis', 'Jelly-like exudate and bore holes on pseudostem; broken stalks', 'Dark snout beetle laying eggs in leaf sheaths', 'Clean garden sanitation; remove harvested stumps promptly', 'Longitudinal split pseudostem traps per NRCB', 'Consult local agri officer / KVK.', 'Needs TNAU verification'),
    ('chilli', 'Thrips', 'இலைப் பேன்', 'Scirtothrips dorsalis', 'Upward leaf curling, bronzing, and scarred fruit', 'Tiny slender yellowish-brown insects inside buds', 'Avoid excessive nitrogen; maintain weed-free borders', 'Blue/yellow sticky traps and neem-based eco spray', 'Consult KVK for safe IPM schedule.', 'Needs TNAU verification'),
    ('tomato', 'Fruit Borer', 'காய் துளைப்பான்', 'Helicoverpa armigera', 'Circular bored holes in green/ripe fruits with frass', 'Striped caterpillar feeding inside tomato fruit', 'Remove damaged fruits and use marigold trap crop', 'Pheromone traps and biological Trichogramma release', 'Consult local agri officer / KVK.', 'Needs TNAU verification'),
    ('tomato', 'Whitefly', 'வெள்ளை ஈ', 'Bemisia tabaci', 'Yellowing leaves, sticky honeydew, virus transmission', 'Tiny white winged insects fluttering beneath leaves', 'Use insect-proof nursery nets and remove alternate weeds', 'Yellow sticky traps and neem-based preventive care', 'Consult KVK for safe IPM.', 'Needs TNAU verification'),
    ('cotton', 'Pink Bollworm', 'இளஞ்சிவப்பு காய்ப்புழு', 'Pectinophora gossypiella', 'Rosette flowers and damaged lint/seeds inside bolls', 'Pinkish larva inside developing cotton bolls', 'Follow timely crop termination and clear stalks', 'Pheromone traps and trap crop monitoring', 'Consult TNAU/CICR/KVK guidelines.', 'Needs TNAU verification'),
    ('groundnut', 'Red Hairy Caterpillar', 'சிகப்பு கம்பளிப் பூச்சி', 'Amsacta albistriga', 'Severe defoliation of seedlings by migrating larvae', 'Reddish-brown hairy caterpillars feeding in groups', 'Summer deep ploughing to expose pupae', 'Light traps and trenching around fields', 'Consult local agri officer / KVK.', 'Needs TNAU verification'),
    ('sugarcane', 'Early Shoot Borer', 'ஆரம்பகால தண்டுத் துளைப்பான்', 'Chilo infuscatellus', 'Dead heart in young shoots that pulls out easily', 'Creamish larva boring into base of young shoots', 'Early planting and trash mulching between rows', 'Earthing up and biological parasitoid support', 'Consult TNAU/SBI/KVK.', 'Needs TNAU verification'),
    ('brinjal', 'Shoot and Fruit Borer', 'தண்டு மற்றும் காய் துளைப்பான்', 'Leucinodes orbonalis', 'Drooping withered shoots and bored fruits with holes', 'Pinkish caterpillar inside shoot tips and fruits', 'Prune/destroy drooping shoots and bored fruits regularly', 'Pheromone traps and net/clean cultivation', 'Consult local agri officer / KVK.', 'Needs TNAU verification'),
    ('onion', 'Onion Thrips', 'வெங்காய இலைப் பேன்', 'Thrips tabaci', 'Silvery-white streaks and curled drying leaf tips', 'Tiny pale yellow/brown insects tucked inside leaf folds', 'Avoid dry stress and remove weed hosts', 'Blue sticky traps and neem-based eco options', 'Consult KVK for safe IPM.', 'Needs TNAU verification'),
    ('turmeric', 'Shoot Borer', 'தண்டுத் துளைப்பான்', 'Conogethes punctiferalis', 'Dead heart and frass protruding from bored pseudostem', 'Orange-spotted yellow moth; caterpillar inside shoot', 'Prune and safely destroy infested shoots early', 'Light traps and field hygiene', 'Consult TNAU/IISR/KVK.', 'Needs TNAU verification'),
    ('tapioca', 'Spiralling Whitefly', 'சுருள் வெள்ளை ஈ', 'Aleurodicus dispersus', 'White waxy spiral rings on lower leaves with sooty mould', 'White moth-like flies leaving concentric waxy trails', 'Remove heavily infested lower leaves safely', 'Yellow sticky traps and conserve natural predators', 'Consult TNAU/CTCRI/KVK.', 'Needs TNAU verification'),
    ('maize', 'Fall Armyworm', 'படைப்புழு', 'Spodoptera frugiperda', 'Window-pane scraping and ragged holes in central whorl with sawdust-like frass', 'Brown-green caterpillar with inverted Y mark on head', 'Early sowing and clean field preparation', 'Pheromone traps, hand-picking egg masses, biological options', 'Consult local agri officer / KVK for TNAU IPM.', 'Needs TNAU verification'),
    ('grapes', 'Flea Beetle', 'வண்டு / இலைப்பேன்', 'Scelodonta strigicollis', 'Shot-holes and scraped buds/young shoots right after pruning', 'Shiny bronze jumping beetle active at dusk', 'Scrape loose bark and clear fallen leaves after pruning', 'Regular evening monitoring and organic sanitation', 'Consult NRCG/KVK for safe IPM.', 'Needs TNAU verification')
) AS v(slug, pest_name, tamil_name, scientific_name, damage_symptoms, identification, prevention, ipm_practices, management_notes, source)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id, pest_name) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 9. treatments (Organic/Biological first; Chemical as category + KVK note)
-- Zero exact ml/L or g/L dosages!
-- ----------------------------------------------------------------------------
INSERT INTO public.treatments (
    plant_id, disease_id, pest_id, type, name, purpose, safe_usage_note, safety_note, source
)
SELECT p.id, NULL, NULL, v.type, v.name, v.purpose, v.safe_usage_note,
       'Use as per label; consult local agricultural officer / KVK before spraying.', v.source
FROM (VALUES
    ('coconut', 'Organic', 'Neem cake basin application', 'Supports soil health and suppresses soil-borne pathogens/pests', 'Mix into moist basin soil around root zone', 'Needs TNAU verification'),
    ('mango', 'Organic', 'Sanitation pruning & compost', 'Reduces fungal inoculum and improves airflow', 'Remove dead/diseased twigs cleanly after harvest', 'Needs TNAU verification'),
    ('paddy', 'Biological', 'Biocontrol agents (Trichoderma / Pseudomonas)', 'Helps suppress fungal and bacterial diseases sustainably', 'Consult TNAU/IRRI guide for safe application method', 'TNAU Agritech Portal / IRRI'),
    ('banana', 'Organic', 'De-suckering & neem cake soil enrichment', 'Reduces fungal pressure and supports strong root growth', 'Apply around healthy root zone with good drainage', 'Needs TNAU verification'),
    ('chilli', 'Organic', 'Neem oil (eco-friendly vector deterrence)', 'Helps reduce thrips/whitefly vector buildup', 'Spray lightly in evening on leaf undersides; follow label', 'Needs TNAU verification'),
    ('tomato', 'Organic', 'Neem oil & straw mulching', 'Reduces soil splash and slows pest/fungal spread', 'Apply mulch around base; spray neem product in evening per label', 'Needs TNAU verification'),
    ('cotton', 'Organic', 'Yellow/blue sticky traps & sanitation', 'Tracks and lowers sucking pest vector numbers', 'Install traps just above canopy level', 'Needs TNAU verification'),
    ('groundnut', 'Biological', 'Rhizobium & Trichoderma seed care', 'Supports root nodulation and reduces seed/root rot', 'Follow certified bio-input label instructions', 'Needs TNAU verification'),
    ('sugarcane', 'Organic', 'Trash mulching & clean sett selection', 'Conserves moisture and limits shoot borer/disease spread', 'Use only healthy disease-free planting setts', 'Needs TNAU verification'),
    ('brinjal', 'Organic', 'Pheromone traps & shoot pruning', 'Reduces shoot and fruit borer pressure without harsh chemicals', 'Prune drooping shoots promptly and seal/dispose safely', 'Needs TNAU verification'),
    ('onion', 'Organic', 'Raised-bed drainage & neem deterrence', 'Helps prevent bulb rot and thrips buildup', 'Keep irrigation light and avoid evening leaf wetness', 'Needs TNAU verification'),
    ('turmeric', 'Biological', 'Trichoderma-enriched organic manure', 'Protects rhizomes against soil-borne rot pathogens', 'Incorporate into well-drained raised beds', 'Needs TNAU verification'),
    ('tapioca', 'Organic', 'Virus-free setts & sticky traps', 'Prevents mosaic spread and suppresses whitefly vectors', 'Rogue infected plants immediately', 'Needs TNAU verification'),
    ('maize', 'Biological', 'Hand-picking & biological pest control', 'Reduces fall armyworm damage safely in early stages', 'Consult TNAU/KVK for recommended biological options', 'Needs TNAU verification'),
    ('grapes', 'Organic', 'Open-canopy pruning & sunlight exposure', 'Lowers downy/powdery mildew humidity inside vine', 'Maintain airy trellis spacing and clean vineyard floor', 'Needs TNAU verification')
) AS v(slug, type, name, purpose, safe_usage_note, source)
JOIN public.plants p ON p.slug = v.slug
WHERE NOT EXISTS (
    SELECT 1 FROM public.treatments t
    WHERE t.plant_id = p.id AND lower(t.name) = lower(v.name)
);

-- ----------------------------------------------------------------------------
-- 10. prevention_guides (15 rows — 1 per crop)
-- ----------------------------------------------------------------------------
INSERT INTO public.prevention_guides (
    plant_id, disease_id, category, guidance, source
)
SELECT p.id, NULL, v.category, v.guidance, v.source
FROM (VALUES
    ('coconut', 'sanitation', 'Clear dead fronds, decaying logs, and weeds to deny breeding sites for beetles and fungi.', 'Needs TNAU verification'),
    ('mango', 'cultural', 'Annual post-harvest pruning opens the canopy for sunlight and lowers blossom disease pressure.', 'Needs TNAU verification'),
    ('paddy', 'cultural', 'Use certified resistant seeds, balanced split nitrogen, and alternate wetting and drying where suited.', 'TNAU Agritech Portal / IRRI'),
    ('banana', 'moisture', 'Ensure reliable field drainage and use healthy tissue-culture planting material.', 'Needs TNAU verification'),
    ('chilli', 'vector_control', 'Raise seedlings under insect-proof nets and remove alternate weed hosts around bunds.', 'Needs TNAU verification'),
    ('tomato', 'cultural', 'Stake plants, mulch soil, avoid overhead irrigation, and rotate away from solanaceous crops.', 'Needs TNAU verification'),
    ('cotton', 'sanitation', 'Promptly clear crop stalks after final picking to break pink bollworm carryover.', 'Needs TNAU verification'),
    ('groundnut', 'cultural', 'Rotate with cereals and avoid continuous groundnut cropping on the same field.', 'Needs TNAU verification'),
    ('sugarcane', 'resistant_variety', 'Select clean certified setts of locally recommended tolerant varieties.', 'Needs TNAU verification'),
    ('brinjal', 'sanitation', 'Regularly clip withered drooping shoots and destroy bored fruits away from the field.', 'Needs TNAU verification'),
    ('onion', 'moisture', 'Use raised beds with strict drainage and cure bulbs thoroughly before storage.', 'Needs TNAU verification'),
    ('turmeric', 'moisture', 'Maintain raised well-drained beds and select plump disease-free seed rhizomes.', 'Needs TNAU verification'),
    ('tapioca', 'vector_control', 'Never propagate cuttings from mosaic-infected plants; control whitefly vectors early.', 'Needs TNAU verification'),
    ('maize', 'cultural', 'Ensure uniform germination, clean field edges, and scout central whorls regularly.', 'Needs TNAU verification'),
    ('grapes', 'cultural', 'Schedule pruning to avoid heavy rain during flowering and ensure strong trellis airflow.', 'Needs TNAU verification')
) AS v(slug, category, guidance, source)
JOIN public.plants p ON p.slug = v.slug
WHERE NOT EXISTS (
    SELECT 1 FROM public.prevention_guides pg
    WHERE pg.plant_id = p.id AND pg.category = v.category AND pg.guidance = v.guidance
);
