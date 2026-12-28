-- ============================================================================
-- LeafLens AI — Phase 5 Migration 011: Expand Diseases, Pests, Treatments,
-- Prevention Guides, Disease Aliases, Fertilizer Schedule & Weed Management.
-- Zero invented chemical dosages (no ml/L, no g/L) or brand names.
-- Strictly idempotent (WHERE NOT EXISTS / ON CONFLICT DO NOTHING).
-- ============================================================================

-- 1. Diseases for the 15 new crops (2 each = 30 rows) + extra diseases for existing crops
INSERT INTO public.plant_diseases (
    plant_id, plant_name, scientific_name, disease_name, disease_name_ta,
    scientific_disease_name, symptoms, causes, env_conditions, identification,
    treatment, prevention, organic_management, biological_management,
    chemical_management, severity, source, verified_status
)
SELECT p.id, p.english_name, p.scientific_name, d.disease_name, d.disease_name_ta,
       d.sci, ARRAY[d.sym], ARRAY[d.cause], d.env, d.sym,
       ARRAY[d.treat], ARRAY[d.prev], d.org, d.bio,
       'Consult local agri officer / KVK before any chemical spray; follow label.',
       d.sev, d.src, 'pending'
FROM (VALUES
    -- Existing 15 crop expansions
    ('tomato', 'Leaf Mold', 'இலைப் பூஞ்சை', 'Passalora fulva', 'Pale yellow upper leaf patches with olive-brown velvety underside', 'Fungus', 'High humidity and poor airflow', 'Remove lower infected leaves and ventilate canopy.', 'Avoid wet leaves and ensure wide spacing.', 'Sanitation and spacing', 'Consult KVK for bio-fungicide options', 'Moderate', 'Needs TNAU verification'),
    ('tomato', 'Septoria Leaf Spot', 'செப்டோரியா இலைப் புள்ளி', 'Septoria lycopersici', 'Small circular grey-centred spots with dark margins on older leaves', 'Fungus', 'Warm wet weather', 'Prune spotted lower leaves and mulch soil.', 'Crop rotation and drip irrigation.', 'Mulching and sanitation', 'Consult KVK for biocontrol', 'Moderate', 'Needs TNAU verification'),
    ('tomato', 'Yellow Leaf Curl Virus', 'மஞ்சள் இலை சுருட்டு வைரஸ்', 'TYLCV (Whitefly vector)', 'Upward curling, yellowing leaf margins, stunted shoots', 'Virus via whitefly', 'Hot dry weather with whiteflies', 'Remove severely infected plants; control whiteflies.', 'Insect-proof nursery nets and sticky traps.', 'Yellow sticky traps and neem deterrence', 'Conserve natural enemies', 'High', 'Needs TNAU verification'),
    ('tomato', 'Bacterial Spot', 'பாக்டீரியா புள்ளி நோய்', 'Xanthomonas spp.', 'Small water-soaked dark greasy spots on leaves and fruit', 'Bacterium', 'Warm rainy wind-splash weather', 'Avoid working in wet foliage and remove infected debris.', 'Certified disease-free seed and rotation.', 'Field hygiene', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),
    ('tomato', 'Target Spot', 'டார்கெட் புள்ளி நோய்', 'Corynespora cassiicola', 'Concentric ring spots on leaves, stems, and fruits', 'Fungus', 'Warm humid conditions', 'Prune dense lower canopy and keep foliage dry.', 'Good spacing and sanitation.', 'Sanitation and airflow', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),

    ('paddy', 'Rice Tungro Disease', 'நெல் துங்ரோ நோய்', 'RTBV / RTSV (GLH vector)', 'Yellow-orange leaf discoloration starting from tips and severe stunting', 'Virus via green leafhopper', 'Vector buildup and overlapping crops', 'Rogue infected clumps early and manage leafhoppers.', 'Synchronous planting and tolerant varieties.', 'Light traps and weed clearance', 'Conserve natural enemies', 'High', 'TNAU Agritech Portal / IRRI'),
    ('paddy', 'Brown Spot', 'பழுப்புப் புள்ளி நோய்', 'Bipolaris oryzae', 'Oval brown lesions with yellow halos on leaves and grains', 'Fungus', 'Nutrient-deficient soils and humidity', 'Improve balanced potassium and organic soil health.', 'Certified healthy seeds and balanced nutrition.', 'Organic matter enrichment', 'Consult TNAU/IRRI on biocontrol', 'Moderate', 'TNAU Agritech Portal / IRRI'),

    ('coconut', 'Leaf Rot', 'இலை அழுகல்', 'Colletotrichum / Exserohilum', 'Blackening and rotting of tender spindle leaflet tips', 'Fungi', 'High humidity and root wilt stress', 'Cleanly remove rotten spindle tips and improve nutrition.', 'Balanced palm nutrition and crown hygiene.', 'Crown sanitation', 'Consult CPCRI/KVK', 'High', 'Needs TNAU verification'),
    ('coconut', 'Stem Bleeding', 'தண்டு இரத்தப்போக்கு நோய்', 'Thielaviopsis paradoxa', 'Dark reddish-brown liquid oozing from longitudinal trunk cracks', 'Fungus', 'Trunk injury and moisture imbalance', 'Avoid trunk wounds and improve drainage.', 'Organic enrichment and basin care.', 'Neem cake basin application', 'Trichoderma bio-care via KVK', 'High', 'Needs TNAU verification'),
    ('coconut', 'Root Wilt', 'வேர் வாடல் நோய்', 'Phytoplasma (vector-borne)', 'Flaccid ribbed drooping leaflets, yellowing, reduced nuts', 'Phytoplasma', 'Regional endemic spread', 'Support palm vigour with balanced organics and drainage.', 'Monitor early and follow CPCRI/TNAU guidance.', 'Integrated basin nutrition', 'Consult CPCRI/KVK', 'High', 'Needs TNAU verification'),

    ('banana', 'Bunchy Top', 'குலை தள்ளா வாழை வைரஸ்', 'BBTV (Banana aphid)', 'Dark green streak markings and narrow upright bunched top leaves', 'Virus via aphid', 'Infected suckers and aphid vectors', 'Destroy infected mats safely; never take suckers from them.', 'Certified tissue-culture plants and aphid control.', 'Sanitation and clean planting stock', 'Conserve aphid predators', 'High', 'Needs TNAU verification'),
    ('banana', 'Moko Wilt', 'மோகோ பாக்டீரியா வாடல்', 'Ralstonia solanacearum', 'Yellowing/wilting inner leaves and dark vascular discolouration', 'Bacterium', 'Infected tools and wet soils', 'Sanitize cutting tools and remove infected clumps.', 'Clean suckers and strict field sanitation.', 'Tool hygiene and drainage', 'Consult NRCB/KVK', 'High', 'Needs TNAU verification'),

    ('chilli', 'Powdery Mildew', 'சாம்பல் நோய்', 'Leveillula taurica', 'White powdery patches on lower leaves causing leaf drop', 'Fungus', 'Warm dry days and humid nights', 'Improve canopy airflow and scout undersides early.', 'Balanced spacing and avoiding excess N.', 'Canopy airflow', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),
    ('chilli', 'Cercospora Leaf Spot', 'செர்கோஸ்போரா இலைப் புள்ளி', 'Cercospora capsici', 'Circular frog-eye spots with grey centre and dark border', 'Fungus', 'Warm humid rainy periods', 'Remove infected leaves and avoid overhead watering.', 'Clean seed and crop rotation.', 'Sanitation and mulching', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),
    ('chilli', 'Bacterial Wilt', 'பாக்டீரியா வாடல்', 'Ralstonia solanacearum', 'Sudden green wilting without yellowing', 'Bacterium', 'Warm waterlogged soils', 'Remove wilted plants and improve drainage.', 'Crop rotation and raised beds.', 'Drainage and soil solarization', 'Consult KVK', 'High', 'Needs TNAU verification'),

    ('mango', 'Bacterial Canker', 'பாக்டீரியா கான்கர்', 'Xanthomonas citri pv. mangiferaeindicae', 'Angular raised black cracked spots on leaves and gummy fruit lesions', 'Bacterium', 'Wind-driven rain and humidity', 'Prune infected twigs and avoid wounding.', 'Orchard hygiene and windbreaks.', 'Sanitation pruning', 'Consult IIHR/KVK', 'Moderate', 'Needs TNAU verification'),
    ('mango', 'Sooty Mold', 'கரும்பூஞ்சை', 'Capnodium spp.', 'Black velvety coating covering upper leaf surfaces blocking sunlight', 'Fungus on honeydew', 'Hopper/scale insect infestation', 'Manage sucking pests producing honeydew.', 'Prune dense canopy for sunlight and airflow.', 'Control honeydew-producing insects', 'Conserve beneficial insects', 'Low', 'Needs TNAU verification'),

    ('brinjal', 'Little Leaf', 'சிறு இலை நோய்', 'Phytoplasma (Leafhopper vector)', 'Extremely small pale leaves clustered in bushy stunted shoots', 'Phytoplasma', 'Leafhopper vectors', 'Remove infected plants early and manage hoppers.', 'Weed-free bunds and clean nursery.', 'Sticky traps and neem deterrence', 'Conserve predators', 'High', 'Needs TNAU verification'),

    ('sugarcane', 'Sugarcane Wilt', 'கரும்பு வாடல்', 'Fusarium / Acremonium spp.', 'Yellowing crown leaves and hollow pithy discoloured cane interior', 'Fungi', 'Drought/waterlogging stress and infected setts', 'Use healthy setts and avoid moisture stress.', 'Drainage and crop rotation.', 'Healthy sett selection', 'Consult SBI/KVK for Trichoderma', 'High', 'Needs TNAU verification'),

    -- 15 new TN crops (2 diseases each = 30 rows)
    ('ragi', 'Blast', 'கேழ்வரகு குலை நோய்', 'Magnaporthe oryzae', 'Spindle-shaped grey-centred lesions on leaves, neck, and fingers', 'Fungus', 'High humidity and cloudy weather', 'Avoid excess N; plant tolerant varieties.', 'Certified seed and balanced nutrition.', 'Organic balance', 'Consult KVK', 'High', 'TNAU Agritech Portal'),
    ('ragi', 'Blight', 'இலை கருகல்', 'Helminthosporium nodulosum', 'Dark brown oval spots spreading across leaf blades', 'Fungus', 'Humid monsoon weather', 'Remove residue and maintain spacing.', 'Clean seed and crop rotation.', 'Sanitation', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),

    ('cholam', 'Grain Mold', 'தானியப் பூஞ்சை', 'Fusarium / Curvularia spp.', 'Black, pink, or white fungal coating on developing grains', 'Fungi', 'Rains during grain maturity', 'Harvest promptly and dry grains thoroughly.', 'Use tolerant cultivars and timely harvest.', 'Timely drying', 'Consult KVK', 'High', 'Needs TNAU verification'),
    ('cholam', 'Downy Mildew', 'அடிச்சாம்பல் நோய்', 'Peronosclerospora sorghi', 'Pale stripes with white downy growth beneath leaves', 'Oomycete', 'Cool humid mornings', 'Rogue infected seedlings immediately.', 'Resistant varieties and clean seed.', 'Sanitation', 'Consult KVK', 'High', 'Needs TNAU verification'),

    ('kambu', 'Downy Mildew', 'அடிச்சாம்பல் நோய்', 'Sclerospora graminicola', 'Yellow-green leaf streaks and leafy green ear (green ear)', 'Oomycete', 'High humidity in young crop', 'Rogue affected plants early.', 'Use tolerant hybrids and crop rotation.', 'Sanitation', 'Consult KVK', 'High', 'Needs TNAU verification'),
    ('kambu', 'Ergot', 'எர்காட் நோய்', 'Claviceps fusiformis', 'Sticky pinkish honeydew drops turning dark hard sclerotia on ears', 'Fungus', 'Humid flowering weather', 'Remove infected earheads safely.', 'Early sowing and resistant hybrids.', 'Sanitation', 'Consult KVK', 'High', 'Needs TNAU verification'),

    ('samai', 'Rust', 'துரு நோய்', 'Uromyces spp.', 'Reddish-brown powdery pustules on leaves', 'Fungus', 'Cool humid weather', 'Monitor early and maintain airflow.', 'Clean cultivation and rotation.', 'Field hygiene', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),
    ('samai', 'Leaf Spot', 'இலைப் புள்ளி', 'Bipolaris / Cercospora', 'Small brown spots drying leaf tips', 'Fungus', 'High humidity', 'Ensure balanced nutrition and spacing.', 'Crop rotation and debris removal.', 'Sanitation', 'Consult KVK', 'Low', 'Needs TNAU verification'),

    ('thinai', 'Blast', 'குலை நோய்', 'Pyricularia setariae', 'Diamond-shaped grey-brown spots on leaves', 'Fungus', 'Humid weather and excess N', 'Avoid excessive nitrogen.', 'Clean seed and balanced nutrition.', 'Balanced organics', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),
    ('thinai', 'Downy Mildew', 'அடிச்சாம்பல் நோய்', 'Sclerospora graminicola', 'Pale chlorotic leaf streaks and malformed heads', 'Oomycete', 'Cool damp conditions', 'Remove affected plants promptly.', 'Certified seed and rotation.', 'Sanitation', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),

    ('ulundu', 'Yellow Mosaic Virus', 'மஞ்சள் தேமல் வைரஸ்', 'MYMV (Whitefly vector)', 'Bright yellow mosaic patches turning entire leaves golden', 'Virus via whitefly', 'Warm dry weather with whiteflies', 'Rogue early infected plants; control whiteflies.', 'Resistant varieties like VBN 8.', 'Yellow sticky traps and neem', 'Conserve natural enemies', 'High', 'TNAU Agritech Portal'),
    ('ulundu', 'Powdery Mildew', 'சாம்பல் நோய்', 'Erysiphe polygoni', 'White powdery layer covering upper leaf surfaces', 'Fungus', 'Cool dry nights and humid mornings', 'Maintain airflow and monitor early.', 'Tolerant varieties and clean spacing.', 'Sanitation', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),

    ('pasi_payaru', 'Yellow Mosaic Virus', 'மஞ்சள் தேமல் வைரஸ்', 'MYMV (Whitefly vector)', 'Scattered bright yellow patches spreading across canopy', 'Virus via whitefly', 'Whitefly vector pressure', 'Remove infected plants and manage whiteflies.', 'Use tolerant varieties and sticky traps.', 'Sticky traps and neem deterrence', 'Conserve predators', 'High', 'TNAU Agritech Portal'),
    ('pasi_payaru', 'Cercospora Leaf Spot', 'செர்கோஸ்போரா இலைப் புள்ளி', 'Cercospora canescens', 'Circular spots with pale grey centre and reddish border', 'Fungus', 'Warm humid weather', 'Remove heavily spotted debris.', 'Crop rotation and good spacing.', 'Sanitation', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),

    ('thuvarai', 'Fusarium Wilt', 'வாடல் நோய்', 'Fusarium udum', 'Gradual yellowing, drooping, and drying of branches on one side', 'Soil-borne fungus', 'Warm dry-to-wet soil stress', 'Remove infected plants; avoid waterlogging.', 'Crop rotation and wilt-tolerant varieties.', 'Organic matter enrichment', 'Trichoderma bio-care via KVK', 'High', 'Needs TNAU verification'),
    ('thuvarai', 'Sterility Mosaic Disease', 'மலட்டுத் தேமல் நோய்', 'PPSMV (Eriophyid mite)', 'Pale green mosaic, small bushy leaves, no flowering', 'Virus via mite', 'Dry warm conditions', 'Destroy infected bushes early.', 'Resistant varieties and weed clearance.', 'Field sanitation', 'Consult KVK', 'High', 'Needs TNAU verification'),

    ('karamani', 'Cowpea Mosaic', 'காராமணி தேமல் நோய்', 'Mosaic virus (Aphid/vector)', 'Light and dark green mottling with slight leaf puckering', 'Virus', 'Sucking pest buildup', 'Rogue infected plants and manage aphids.', 'Certified clean seed and sticky traps.', 'Neem-based vector deterrence', 'Conserve ladybugs/predators', 'Moderate', 'Needs TNAU verification'),
    ('karamani', 'Anthracnose', 'ஆந்த்ராக்னோஸ்', 'Colletotrichum lindemuthianum', 'Dark sunken lesions on pods, stems, and veins', 'Fungus', 'Cool wet rainy weather', 'Avoid working in wet crops.', 'Clean seed and crop rotation.', 'Sanitation', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),

    ('kollu', 'Powdery Mildew', 'சாம்பல் நோய்', 'Erysiphe polygoni', 'White dusty fungal coating on leaves and stems', 'Fungus', 'Cool dry spells', 'Ensure open airflow and timely scouting.', 'Proper spacing and residue removal.', 'Sanitation', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),
    ('kollu', 'Root Rot', 'வேர் அழுகல்', 'Macrophomina phaseolina', 'Sudden wilting with shredded dark dry roots', 'Soil-borne fungus', 'Moisture stress and high soil heat', 'Ensure balanced moisture and organic soil health.', 'Crop rotation and FYM enrichment.', 'Organic amendments', 'Trichoderma via KVK', 'Moderate', 'Needs TNAU verification'),

    ('vendakkai', 'Yellow Vein Mosaic Virus', 'மஞ்சள் நரம்பு தேமல்', 'YVMV (Whitefly vector)', 'Bright yellowing network of veins turning whole leaf yellow', 'Virus via whitefly', 'High whitefly population', 'Rogue infected plants and control whiteflies.', 'Tolerant varieties (e.g. Arka Anamika).', 'Yellow sticky traps and neem', 'Conserve natural enemies', 'High', 'TNAU Agritech Portal / ICAR-IIHR'),
    ('vendakkai', 'Powdery Mildew', 'சாம்பல் நோய்', 'Erysiphe cichoracearum', 'White powdery growth on upper and lower leaf faces', 'Fungus', 'Warm dry shaded canopy', 'Prune old lower leaves for airflow.', 'Good spacing and balanced watering.', 'Sanitation', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),

    ('pavakkai', 'Downy Mildew', 'அடிச்சாம்பல் நோய்', 'Pseudoperonospora cubensis', 'Angular yellow upper spots with purplish-grey underside growth', 'Oomycete', 'High humidity and morning dew', 'Prune dense vines and avoid evening wetness.', 'Open pandal airflow and rotation.', 'Canopy airflow', 'Consult KVK', 'High', 'Needs TNAU verification'),
    ('pavakkai', 'Powdery Mildew', 'சாம்பல் நோய்', 'Podosphaera xanthii', 'White dusty coating across older leaves', 'Fungus', 'Warm humid shaded vines', 'Remove severely coated leaves safely.', 'Sunlight penetration and spacing.', 'Sanitation', 'Consult KVK', 'Moderate', 'Needs TNAU verification'),

    ('murungai', 'Leaf Spot', 'இலைப் புள்ளி', 'Cercospora / Septoria', 'Small brown circular spots causing premature leaf drop', 'Fungus', 'High humidity and rain', 'Prune affected shoots for airflow.', 'Balanced soil moisture and drainage.', 'Canopy hygiene', 'Consult KVK', 'Low', 'Needs TNAU verification'),
    ('murungai', 'Pod Rot / Root Rot', 'வேர் / காய் அழுகல்', 'Fusarium / Phytophthora', 'Yellowing foliage and soft rot at base in wet soil', 'Soil-borne pathogens', 'Waterlogged soil', 'Restore drainage immediately and remove rotten parts.', 'Strict drainage on planting beds.', 'Drainage and neem cake', 'Trichoderma via KVK', 'Moderate', 'Needs TNAU verification'),

    ('papaya', 'Ring Spot Virus', 'பப்பாளி வளையப் புள்ளி வைரஸ்', 'PRSV (Aphid vector)', 'Mottled distorted leaves and dark green concentric rings on fruit', 'Virus via aphid', 'Aphid vectors and nearby cucurbits', 'Rogue infected trees early; never intercrop with cucurbits.', 'Insect-proof nursery and reflective/sticky traps.', 'Field hygiene and vector management', 'Conserve aphid predators', 'High', 'Needs TNAU verification'),
    ('papaya', 'Foot / Collar Rot', 'தண்டு / வேர் அழுகல்', 'Pythium aphanidermatum', 'Water-soaked soft stem base causing tree collapse', 'Oomycete', 'Waterlogged soil around trunk', 'Prevent water touching trunk; improve drainage.', 'Raised beds and ring-basin irrigation.', 'Strict drainage and organic care', 'Trichoderma via KVK', 'High', 'Needs TNAU verification'),

    ('guava', 'Guava Wilt', 'கொய்யா வாடல் நோய்', 'Fusarium oxysporum f. sp. psidii', 'Yellowing and drying of branches leading to whole-tree decline', 'Soil-borne fungus', 'Waterlogged or stressed root zone', 'Remove dead trees/roots and improve orchard drainage.', 'Healthy saplings and balanced organics.', 'Organic amendments and drainage', 'Trichoderma via KVK', 'High', 'Needs TNAU verification'),
    ('guava', 'Anthracnose', 'ஆந்த்ராக்னோஸ்', 'Colletotrichum gloeosporioides', 'Dark sunken spots on mature fruits and twig dieback', 'Fungus', 'Warm wet rainy weather', 'Prune dead twigs and harvest gently.', 'Open canopy airflow and sanitation.', 'Sanitation pruning', 'Consult KVK', 'Moderate', 'Needs TNAU verification')
) AS d(slug, disease_name, disease_name_ta, sci, sym, cause, env, treat, prev, org, bio, sev, src)
JOIN public.plants p ON p.slug = d.slug
WHERE NOT EXISTS (
    SELECT 1 FROM public.plant_diseases e
    WHERE lower(trim(e.plant_name)) = lower(trim(p.english_name))
      AND lower(trim(e.disease_name)) = lower(trim(d.disease_name))
);

-- 2. Expand plant_pests (27+ new pests across crops)
INSERT INTO public.plant_pests (
    plant_id, pest_name, tamil_name, scientific_name, damage_symptoms,
    identification, prevention, ipm_practices, management_notes, source
)
SELECT p.id, v.pest_name, v.ta, v.sci, v.sym, v.ident, v.prev, v.ipm, 'Use IPM first and consult local agri officer / KVK.', v.src
FROM (VALUES
    ('coconut', 'Red Palm Weevil', 'சிவப்பு கூன்வண்டு', 'Rhynchophorus ferrugineus', 'Chewing sound inside trunk, oozing brown sap, drooping crown', 'Large reddish-brown snout weevil', 'Avoid trunk wounds and treat beetle cuts', 'Pheromone traps and early monitoring', 'Needs TNAU verification'),
    ('paddy', 'Leaf Folder', 'இலைச் சுருட்டுப் புழு', 'Cnaphalocrocis medinalis', 'Folded stitched leaves with white scraped streaks', 'Slender green caterpillar inside folded blade', 'Avoid excessive nitrogen', 'Light traps and natural parasitoid conservation', 'TNAU Agritech Portal / IRRI'),
    ('paddy', 'Rice Hispa', 'நெல் ஹிஸ்பா', 'Dicladispa armigera', 'Parallel white scraped streaks turning withered patches', 'Small shiny black spiny beetle', 'Avoid close spacing and excess N', 'Clip infested leaf tips early', 'TNAU Agritech Portal / IRRI'),
    ('mango', 'Fruit Fly', 'பழ ஈ', 'Bactrocera dorsalis', 'Soft rotting spots with maggots inside ripening fruit', 'Yellow-brown striped fly', 'Collect and bury fallen infested fruits', 'Methyl eugenol pheromone traps (TNAU/IIHR)', 'Needs TNAU verification'),
    ('banana', 'Banana Aphid', 'வாழை அசுவினி', 'Pentalonia nigronervosa', 'Vector of Bunchy Top virus clustered inside leaf sheaths', 'Small dark brown aphids', 'Remove virus-infected plants promptly', 'Conserve ladybugs/predators', 'Needs TNAU verification'),
    ('chilli', 'Yellow Mite', 'மஞ்சள் சிலந்தி', 'Polyphagotarsonemus latus', 'Downward leaf curling and bronzed narrow shoots', 'Tiny yellowish mite on leaf undersides', 'Avoid dry dust stress', 'Monitor early; neem-based eco options per KVK', 'Needs TNAU verification'),
    ('tomato', 'Leaf Miner', 'இலை துளைப்பான்', 'Tuta absoluta / Liriomyza', 'Winding pale mines/blotches inside leaf blade', 'Tiny larvae tunnelling inside leaf tissue', 'Use insect-proof nets and remove mined leaves', 'Pheromone/yellow sticky traps', 'Needs TNAU verification'),
    ('cotton', 'Whitefly', 'வெள்ளை ஈ', 'Bemisia tabaci', 'Honeydew, sooty mould, yellowing leaves', 'Tiny white winged insects', 'Avoid excess N and clean weeds', 'Yellow sticky traps and neem deterrence', 'Needs TNAU verification'),
    ('cotton', 'American Bollworm', 'காய்ப்புழு', 'Helicoverpa armigera', 'Damaged squares and bored cotton bolls', 'Striped caterpillar on bolls', 'Trap crop monitoring', 'Pheromone traps and biological Trichogramma', 'Needs TNAU verification'),
    ('groundnut', 'Leaf Miner', 'இலை துளைப்பான்', 'Aproaerema modicella', 'Webbed folded leaves turning brown and scorched', 'Tiny dark larvae inside folded leaflets', 'Crop rotation and clean bunds', 'Light/pheromone traps', 'Needs TNAU verification'),
    ('sugarcane', 'Internode Borer', 'கணுத் துளைப்பான்', 'Chilo sacchariphagus indicus', 'Bored internodes with frass reducing cane weight', 'Cream-spotted larva inside cane joints', 'Avoid late excess nitrogen', 'Trash mulching and Trichogramma release', 'Needs TNAU verification'),
    ('brinjal', 'Whitefly', 'வெள்ளை ஈ', 'Bemisia tabaci', 'Yellowing, honeydew, sooty mould', 'Tiny white flies under leaves', 'Nursery net protection', 'Yellow sticky traps and neem options', 'Needs TNAU verification'),
    ('ragi', 'Pink Stem Borer', 'இளஞ்சிவப்பு தண்டுத் துளைப்பான்', 'Sesamia inferens', 'Dead hearts in young shoots', 'Pinkish caterpillar inside stem', 'Clean stubble removal', 'Light traps and timely scouting', 'Needs TNAU verification'),
    ('cholam', 'Shoot Fly', 'குருத்து ஈ', 'Atherigona soccata', 'Dead heart in young seedlings with foul odour', 'Small grey fly laying eggs beneath leaves', 'Timely synchronous sowing', 'Fishmeal/sticky traps and tolerant varieties', 'Needs TNAU verification'),
    ('kambu', 'Shoot Fly', 'குருத்து ஈ', 'Atherigona approximata', 'Withered central shoot in young crop', 'Small fly attacking seedling whorl', 'Early sowing', 'Field hygiene and monitoring', 'Needs TNAU verification'),
    ('samai', 'Shoot Fly', 'குருத்து ஈ', 'Atherigona spp.', 'Dead heart in seedlings', 'Tiny fly larvae in shoot', 'Early uniform sowing', 'Sanitation and monitoring', 'Needs TNAU verification'),
    ('thinai', 'Aphids', 'அசுவினி', 'Rhopalosiphum maidis', 'Clusters inside leaf whorl causing yellowing', 'Soft green/dark aphids', 'Weed-free borders', 'Conserve ladybirds and neem eco options', 'Needs TNAU verification'),
    ('ulundu', 'Pod Borer', 'காய் துளைப்பான்', 'Maruca / Helicoverpa', 'Webbed flowers and bored developing pods', 'Caterpillar inside flowers/pods', 'Deep summer ploughing', 'Pheromone traps and hand-picking', 'Needs TNAU verification'),
    ('ulundu', 'Whitefly', 'வெள்ளை ஈ', 'Bemisia tabaci', 'Vector of Yellow Mosaic Virus', 'Tiny white flies beneath leaves', 'Remove alternate weed hosts', 'Yellow sticky traps and neem deterrence', 'Needs TNAU verification'),
    ('pasi_payaru', 'Pod Borer', 'காய் துளைப்பான்', 'Maruca vitrata', 'Webbed blossoms and chewed pods', 'Spotted larva inside webbed flowers', 'Timely scouting', 'Light/pheromone traps', 'Needs TNAU verification'),
    ('thuvarai', 'Pod Fly', 'காய் ஈ', 'Melanagromyza obtusa', 'Shrivelled damaged seeds inside closed pods', 'Tiny maggot inside pods', 'Early synchronous sowing', 'Monitor flowering and consult KVK', 'Needs TNAU verification'),
    ('karamani', 'Aphids', 'அசுவினி', 'Aphis craccivora', 'Curled tender shoots covered in dark aphids', 'Dark shiny aphid colonies', 'Clean bunds', 'Conserve ladybird predators', 'Needs TNAU verification'),
    ('kollu', 'Pod Borer', 'காய் துளைப்பான்', 'Etiella / Helicoverpa', 'Small holes in ripening dry pods', 'Small larvae inside pods', 'Clean field prep', 'Timely harvest and scouting', 'Needs TNAU verification'),
    ('vendakkai', 'Shoot & Fruit Borer', 'தண்டு மற்றும் காய் துளைப்பான்', 'Earias vittella', 'Drooping shoots and bored curved pods', 'Spotted caterpillar inside pods', 'Prune/destroy affected tips', 'Pheromone traps and sanitation', 'Needs TNAU verification'),
    ('pavakkai', 'Fruit Fly', 'பழ ஈ', 'Bactrocera cucurbitae', 'Distorted rotting fruits with maggots', 'Reddish-brown fly on developing gourds', 'Collect fallen damaged fruits', 'Cue-lure pheromone traps', 'Needs TNAU verification'),
    ('murungai', 'Hairy Caterpillar', 'கம்பளிப் பூச்சி', 'Eupterote mollifera', 'Defoliated branches covered in clustered larvae', 'Brownish hairy caterpillars on trunk', 'Scout trunk crevices regularly', 'Mechanical removal/safe destruction', 'Needs TNAU verification'),
    ('papaya', 'Mealybug', 'மாவுப்பூச்சி', 'Paracoccus marginatus', 'White cottony clusters on stems, leaves, and fruit', 'Oval white waxy soft insects', 'Control ant movement around trunk', 'Conserve Acerophagus parasitoid (TNAU)', 'TNAU Agritech Portal'),
    ('guava', 'Fruit Fly', 'பழ ஈ', 'Bactrocera dorsalis', 'Soft punctured fruit with internal maggots', 'Small striped fruit fly', 'Pick ripe fruits promptly and bury drops', 'Methyl eugenol pheromone traps', 'Needs TNAU verification')
) AS v(slug, pest_name, ta, sci, sym, ident, prev, ipm, src)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id, pest_name) DO NOTHING;

-- 3. Expand treatments (26+ Organic/Biological/IPM treatments — zero ml/L or g/L)
INSERT INTO public.treatments (
    plant_id, disease_id, pest_id, type, name, purpose, safe_usage_note, safety_note, source
)
SELECT p.id, NULL, NULL, v.type, v.name, v.purpose, v.usage,
       'Use as per label; consult local agricultural officer / KVK before spraying.', v.src
FROM (VALUES
    ('ragi', 'Biological', 'Pseudomonas fluorescens seed care', 'Helps suppress blast and seed-borne fungi', 'Follow certified bio-input label instructions', 'TNAU Agritech Portal'),
    ('cholam', 'Biological', 'Trichoderma viride soil enrichment', 'Supports root health against soil-borne fungi', 'Mix with well-decomposed organic manure', 'Needs TNAU verification'),
    ('kambu', 'Organic', 'Healthy certified seed & rogueing', 'Reduces downy mildew and ergot spread', 'Remove infected seedlings/ears early', 'Needs TNAU verification'),
    ('samai', 'Organic', 'Crop rotation & clean field sanitation', 'Lowers rust and leaf spot carryover', 'Clear dry crop residue after harvest', 'Needs TNAU verification'),
    ('thinai', 'Organic', 'Balanced organic compost & airflow', 'Prevents blast and mildew buildup', 'Avoid excess single nitrogen feeding', 'Needs TNAU verification'),
    ('ulundu', 'Organic', 'Yellow sticky traps', 'Monitors and suppresses whitefly vectors', 'Place slightly above crop canopy', 'TNAU Agritech Portal'),
    ('pasi_payaru', 'Biological', 'Rhizobium & PSB biofertilizers', 'Strengthens root nodulation and vigour', 'Follow certified bio-input instructions', 'TNAU Agritech Portal'),
    ('thuvarai', 'Biological', 'Trichoderma viride enriched FYM', 'Reduces Fusarium wilt risk in root zone', 'Apply with moist organic manure', 'Needs TNAU verification'),
    ('karamani', 'Organic', 'Pongamia / neem oil deterrence', 'Reduces aphid colonies safely', 'Spray in evening on undersides per label', 'Needs TNAU verification'),
    ('kollu', 'Organic', 'Timely sowing & field sanitation', 'Minimizes powdery mildew and pod borer stress', 'Clear weeds before sowing', 'Needs TNAU verification'),
    ('vendakkai', 'Organic', 'Yellow sticky traps & pheromone traps', 'Reduces whitefly and borer pressure', 'Inspect traps weekly', 'TNAU Agritech Portal'),
    ('pavakkai', 'Organic', 'Cue-lure pheromone traps', 'Tracks and reduces cucurbit fruit fly', 'Replace lure as per label', 'Needs TNAU verification'),
    ('murungai', 'Organic', 'Mechanical trunk cleaning & neem cake', 'Controls hairy caterpillars and root rot', 'Keep orchard floor clean and drained', 'Needs TNAU verification'),
    ('papaya', 'Biological', 'Beneficial parasitoid conservation', 'Suppresses papaya mealybug sustainably', 'Avoid broad-spectrum sprays that kill predators', 'TNAU Agritech Portal'),
    ('guava', 'Organic', 'Methyl eugenol pheromone traps', 'Reduces fruit fly damage safely', 'Hang traps inside orchard canopy', 'Needs TNAU verification'),
    ('tomato', 'Biological', 'Beauveria bassiana (bio-insecticide)', 'Helps manage whiteflies and soft-bodied pests', 'Follow label instructions; apply in evening', 'Needs TNAU verification'),
    ('tomato', 'Biological', 'Bacillus thuringiensis (Bt)', 'Targets fruit borer caterpillars safely', 'Apply in evening on young larvae per label', 'Needs TNAU verification'),
    ('paddy', 'Organic', 'Light traps & pheromone traps', 'Tracks stem borer and leaf folder moths', 'Operate during dusk/night per TNAU IPM', 'TNAU Agritech Portal / IRRI'),
    ('coconut', 'Biological', 'Metarhizium anisopliae (in manure pits)', 'Targets rhinoceros beetle grubs naturally', 'Apply in decaying organic breeding pits per label', 'TNAU Agritech Portal / CPCRI'),
    ('cotton', 'Biological', 'Verticillium lecanii (bio-control)', 'Helps suppress sucking pests like whiteflies', 'Follow label; spray in cool evening hours', 'Needs TNAU verification'),
    ('chilli', 'Organic', 'Blue & yellow sticky traps', 'Tracks and lowers thrips and whiteflies', 'Maintain trap height just above tips', 'Needs TNAU verification'),
    ('brinjal', 'Biological', 'Pseudomonas fluorescens soil care', 'Supports root health against bacterial/fungal wilt', 'Apply with organic compost per label', 'Needs TNAU verification'),
    ('banana', 'Biological', 'Trichoderma viride corm/basin care', 'Reduces soil-borne fungal pressure', 'Apply around moist healthy root zone', 'Needs TNAU verification'),
    ('mango', 'Organic', 'Light traps & fallen-fruit burial', 'Lowers mango hopper and fruit fly carryover', 'Remove fallen fruit from orchard floor', 'Needs TNAU verification'),
    ('maize', 'Biological', 'Bt / Beauveria bio-IPM options', 'Helps manage young fall armyworm larvae safely', 'Follow label and consult local KVK', 'Needs TNAU verification'),
    ('sugarcane', 'Biological', 'Trichoderma viride sett/soil care', 'Reduces wilt and soil-borne rot pressure', 'Use only healthy certified setts', 'Needs TNAU verification')
) AS v(slug, type, name, purpose, usage, src)
JOIN public.plants p ON p.slug = v.slug
WHERE NOT EXISTS (
    SELECT 1 FROM public.treatments t
    WHERE t.plant_id = p.id AND lower(t.name) = lower(v.name)
);

-- 4. prevention_guides for the 15 new crops
INSERT INTO public.prevention_guides (plant_id, disease_id, category, guidance, source)
SELECT p.id, NULL, v.cat, v.guide, 'Needs TNAU verification'
FROM (VALUES
    ('ragi', 'resistant_variety', 'Use blast-tolerant certified seed and avoid excess nitrogen.'),
    ('cholam', 'cultural', 'Sow synchronously to avoid shoot fly and harvest promptly before rain.'),
    ('kambu', 'sanitation', 'Rogue downy-mildew-infected seedlings early and rotate crops.'),
    ('samai', 'cultural', 'Maintain weed-free lines and balanced organic nutrition.'),
    ('thinai', 'cultural', 'Use clean seed and ensure good drainage and spacing.'),
    ('ulundu', 'vector_control', 'Install yellow sticky traps and select YMV-tolerant varieties.'),
    ('pasi_payaru', 'vector_control', 'Manage whiteflies early and remove alternate weed hosts.'),
    ('thuvarai', 'moisture', 'Ensure deep drainage and rotate away from wilt-prone fields.'),
    ('karamani', 'cultural', 'Use clean seed and avoid excess humidity around pods.'),
    ('kollu', 'cultural', 'Maintain good airflow and harvest dry pods promptly.'),
    ('vendakkai', 'vector_control', 'Rogue YVMV-infected plants and manage whiteflies with sticky traps.'),
    ('pavakkai', 'moisture', 'Keep pandal canopy open for airflow and avoid evening leaf wetness.'),
    ('murungai', 'moisture', 'Ensure free drainage around the trunk to prevent root/collar rot.'),
    ('papaya', 'vector_control', 'Never intercrop papaya with cucurbits; keep ring-basin dry at trunk.'),
    ('guava', 'sanitation', 'Collect fallen fruits promptly and prune dead twigs after harvest.')
) AS v(slug, cat, guide)
JOIN public.plants p ON p.slug = v.slug
WHERE NOT EXISTS (
    SELECT 1 FROM public.prevention_guides pg
    WHERE pg.plant_id = p.id AND pg.category = v.cat AND pg.guidance = v.guide
);

-- 5. Seed disease_aliases for all newly added diseases
INSERT INTO public.disease_aliases (disease_id, alias_text, alias_lang, source)
SELECT pd.id, pd.scientific_disease_name, 'scientific', COALESCE(NULLIF(pd.source, ''), 'Needs TNAU verification')
FROM public.plant_diseases pd
WHERE pd.scientific_disease_name IS NOT NULL AND trim(pd.scientific_disease_name) <> ''
ON CONFLICT DO NOTHING;

INSERT INTO public.disease_aliases (disease_id, alias_text, alias_lang, source)
SELECT pd.id, pd.disease_name_ta, 'ta', COALESCE(NULLIF(pd.source, ''), 'Needs TNAU verification')
FROM public.plant_diseases pd
WHERE pd.disease_name_ta IS NOT NULL AND trim(pd.disease_name_ta) <> ''
ON CONFLICT DO NOTHING;

INSERT INTO public.disease_aliases (disease_id, alias_text, alias_lang, source)
SELECT pd.id, pd.disease_name, 'en', COALESCE(NULLIF(pd.source, ''), 'Needs TNAU verification')
FROM public.plant_diseases pd
WHERE pd.disease_name IS NOT NULL AND trim(pd.disease_name) <> ''
ON CONFLICT DO NOTHING;

-- 6. Seed qualitative fertilizer_schedule (basal + flowering across all 30 crops)
INSERT INTO public.fertilizer_schedule (plant_id, stage, nutrient_focus, organic_option, chemical_note, source)
SELECT p.id, s.stage, s.focus, s.org,
       'Follow soil-test results and consult local agricultural officer / KVK.', 'Needs TNAU verification'
FROM public.plants p
CROSS JOIN (VALUES
    ('Basal / Land preparation', 'Phosphorus, potassium, organic carbon foundation', 'Well-decomposed FYM, compost, biofertilizers'),
    ('Vegetative / Active growth', 'Balanced nitrogen for canopy development', 'Vermicompost, green leaf manure, neem cake'),
    ('Flowering / Fruit-grain set', 'Potassium and required micronutrients', 'Organic compost tea / foliar care per KVK')
) AS s(stage, focus, org)
ON CONFLICT (plant_id, lower(stage)) DO NOTHING;

-- 7. Seed qualitative weed_management (all 30 crops)
INSERT INTO public.weed_management (plant_id, common_weeds, organic_control, chemical_note, source)
SELECT p.id,
       'Seasonal grasses, sedges, and broadleaf weeds',
       'Stale seedbed, timely hand weeding, inter-row cultivation, and organic mulching',
       'Consult local agricultural officer / KVK before using any herbicide; follow label.',
       'Needs TNAU verification'
FROM public.plants p
ON CONFLICT (plant_id) DO NOTHING;
