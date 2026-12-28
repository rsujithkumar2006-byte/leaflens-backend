-- ============================================================================
-- LeafLens AI — 005a_seed_guides_core.sql: growing, soil, irrigation, nutrient, harvesting guides
-- Split from 005_seed_guides_and_records.sql (exact preserved data, idempotent)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. growing_guides (15 rows — 1 per crop)
-- ----------------------------------------------------------------------------
INSERT INTO public.growing_guides (
    plant_id, climate, temperature_range, sunlight, season,
    seed_selection, land_preparation, spacing, sowing_method, source
)
SELECT p.id, v.climate, v.temperature_range, v.sunlight, v.season,
       v.seed_selection, v.land_preparation, v.spacing, v.sowing_method, v.source
FROM (VALUES
    ('coconut', 'Warm humid tropical climate', 'Needs TNAU verification', 'Full sunlight throughout the day', 'Planting suited to monsoon onset and irrigated windows', 'Healthy certified mother-palm seedlings', 'Deep pits filled with topsoil and well-decomposed organic manure', 'Needs TNAU verification', 'Pit planting with crown above ground level', 'Needs TNAU verification'),
    ('mango', 'Tropical to subtropical with distinct dry flowering period', 'Needs TNAU verification', 'Full direct sunlight', 'Planting during monsoon season', 'Certified grafted saplings from reliable nursery', 'Deep ploughing and pit preparation with compost', 'Needs TNAU verification', 'Pit planting keeping graft union above soil', 'Needs TNAU verification'),
    ('paddy', 'Warm humid tropical climate with adequate water', 'Needs TNAU verification', 'Full sunlight', 'Kuruvai, Samba, Thaladi, Navarai (region dependent)', 'Certified disease-free quality seeds', 'Puddling and levelling for uniform standing water', 'Needs TNAU verification', 'Transplanting seedlings or direct seeding (SRI/line planting)', 'TNAU Agritech Portal / IRRI'),
    ('banana', 'Warm humid tropical climate protected from strong wind', 'Needs TNAU verification', 'Full sunlight with windbreaks', 'Planting windows vary by wetland/gardenland system', 'Healthy disease-free suckers or tissue-culture plants', 'Deep ploughing and raised bed/pit preparation with FYM', 'Needs TNAU verification', 'Sucker or tissue-culture planting in pits', 'Needs TNAU verification'),
    ('chilli', 'Warm climate without heavy waterlogging during flowering', 'Needs TNAU verification', 'Full sunlight', 'Kharif, Rabi, and irrigated summer seasons', 'Certified high-vigour disease-tolerant seeds', 'Fine tilth ploughing with well-decomposed FYM and ridges/furrows', 'Needs TNAU verification', 'Nursery raising followed by transplanting', 'Needs TNAU verification'),
    ('tomato', 'Warm moderate climate; avoid extreme heat during fruit set', 'Needs TNAU verification', 'Full sunlight', 'June-July, Nov-Dec, Feb-March (region dependent)', 'Certified hybrid or open-pollinated disease-tolerant seeds', 'Fine tilth ploughing with organic manure and raised beds/ridges', 'Needs TNAU verification', 'Nursery transplanting onto ridges or raised beds', 'Needs TNAU verification'),
    ('cotton', 'Warm dry-to-moderate climate with dry harvest period', 'Needs TNAU verification', 'Full sunlight', 'Irrigated and rainfed seasons per district', 'Certified delinted seeds suited to local zone', 'Deep ploughing and ridge-furrow formation with organic manure', 'Needs TNAU verification', 'Direct dibbling on ridges', 'Needs TNAU verification'),
    ('groundnut', 'Warm sunny climate with well-distributed rainfall', 'Needs TNAU verification', 'Full sunlight', 'Kharif and irrigated Rabi/summer seasons', 'Bold, undamaged certified kernels', 'Fine tilth ploughing; incorporate organic manure before sowing', 'Needs TNAU verification', 'Line sowing / dibbling in flat beds or ridges', 'Needs TNAU verification'),
    ('sugarcane', 'Warm sunny tropical climate with ample moisture', 'Needs TNAU verification', 'Full sunlight', 'Early, mid, late, and special seasons per mill zone', 'Healthy disease-free two-bud or three-bud setts / chip bud seedlings', 'Deep ploughing, subsoiling, and trench/furrow preparation', 'Needs TNAU verification', 'Sett planting in furrows or pit method', 'Needs TNAU verification'),
    ('brinjal', 'Warm tropical climate year-round', 'Needs TNAU verification', 'Full sunlight', 'Multiple irrigated seasons throughout the year', 'Certified vigorous seeds of local preferred types', 'Fine tilth ploughing with FYM and ridge-furrow layout', 'Needs TNAU verification', 'Nursery raising followed by transplanting', 'Needs TNAU verification'),
    ('onion', 'Cool-to-warm dry climate favorable for bulb formation', 'Needs TNAU verification', 'Full sunlight', 'Kharif, Rabi, and irrigated summer seasons', 'Certified seed bulbs (shallot) or healthy true seeds', 'Fine tilth ploughing with organic manure and raised beds/ridges', 'Needs TNAU verification', 'Direct bulb planting or seedling transplanting', 'Needs TNAU verification'),
    ('turmeric', 'Warm humid climate with moderate shade tolerance early on', 'Needs TNAU verification', 'Full sunlight to light partial shade', 'Planting around onset of southwest monsoon', 'Healthy plump disease-free mother/finger rhizomes', 'Deep ploughing and raised beds/ridges with generous FYM', 'Needs TNAU verification', 'Rhizome planting on ridges or broad beds', 'Needs TNAU verification'),
    ('tapioca', 'Warm tropical drought-tolerant climate', 'Needs TNAU verification', 'Full sunlight', 'Irrigated and rainfed planting windows', 'Healthy mature stem cuttings (setts) free of mosaic', 'Deep ploughing and ridge-furrow preparation with FYM', 'Needs TNAU verification', 'Vertical planting of stem setts on ridges', 'Needs TNAU verification'),
    ('maize', 'Warm sunny climate with well-drained conditions', 'Needs TNAU verification', 'Full sunlight', 'Kharif, Rabi, and irrigated summer seasons', 'Certified hybrid/composite seeds', 'Deep ploughing and ridge-furrow formation with organic manure', 'Needs TNAU verification', 'Direct dibbling on ridge sides', 'Needs TNAU verification'),
    ('grapes', 'Warm dry semi-arid climate ideal during ripening', 'Needs TNAU verification', 'Full direct sunlight', 'Pruning cycles scheduled to avoid heavy rain at flowering/ripening', 'Healthy rooted cuttings/grafts of suited varieties', 'Deep trenching with abundant organic manure and trellis setup', 'Needs TNAU verification', 'Rooted cutting planting in prepared trenches', 'Needs TNAU verification')
) AS v(slug, climate, temperature_range, sunlight, season, seed_selection, land_preparation, spacing, sowing_method, source)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 2. soil_requirements (15 rows — 1 per crop)
-- ----------------------------------------------------------------------------
INSERT INTO public.soil_requirements (
    plant_id, soil_type, ph_range, drainage, organic_matter_notes, unsuitable_soil_notes, source
)
SELECT p.id, v.soil_type, v.ph_range, v.drainage, v.organic_matter_notes, v.unsuitable_soil_notes, v.source
FROM (VALUES
    ('coconut', 'Deep sandy loam, red loamy, and alluvial soils', 'Needs TNAU verification', 'Good free drainage required', 'Incorporate compost, green manure, and coir pith compost in basins', 'Avoid heavy waterlogged clay and shallow rocky soils', 'Needs TNAU verification'),
    ('mango', 'Well-drained deep loamy to red lateritic soils', 'Needs TNAU verification', 'Good drainage essential', 'Enrich planting pits with well-decomposed FYM or compost', 'Avoid poorly drained saline or alkaline soils', 'Needs TNAU verification'),
    ('paddy', 'Clay loam and alluvial wetland soils with water retention', 'Needs TNAU verification', 'Controlled puddling with periodic drainage capability', 'Apply green leaf manure and FYM prior to puddling', 'Avoid highly porous sandy soils that cannot retain moisture', 'TNAU Agritech Portal / IRRI'),
    ('banana', 'Deep fertile loamy and alluvial soils', 'Needs TNAU verification', 'Excellent drainage is critical', 'High organic matter (FYM/vermicompost) improves root health', 'Avoid waterlogged, saline, and highly calcareous soils', 'Needs TNAU verification'),
    ('chilli', 'Well-drained sandy loam to black loam', 'Needs TNAU verification', 'Well-drained raised beds/ridges needed', 'Incorporate FYM before final ploughing', 'Avoid waterlogged heavy clay soils prone to root rot/wilt', 'Needs TNAU verification'),
    ('tomato', 'Well-drained sandy loam to clay loam', 'Needs TNAU verification', 'Free drainage required to prevent wilt and root rot', 'Add well-decomposed FYM/compost before transplanting', 'Avoid waterlogged and nematode-infested soils', 'Needs TNAU verification'),
    ('cotton', 'Deep black cotton soils and well-drained red loamy soils', 'Needs TNAU verification', 'Good drainage necessary during heavy rains', 'Apply FYM or compost during land preparation', 'Avoid shallow, waterlogged, or highly saline soils', 'Needs TNAU verification'),
    ('groundnut', 'Loose, friable, well-drained sandy loam soils', 'Needs TNAU verification', 'Good drainage essential for pegging and pod development', 'Well-decomposed FYM supports loose pod-zone texture', 'Avoid heavy sticky clay that restricts peg penetration and harvesting', 'Needs TNAU verification'),
    ('sugarcane', 'Deep fertile loamy to clay loam soils', 'Needs TNAU verification', 'Good drainage with adequate moisture retention', 'Trash mulching and FYM sustain soil organic carbon', 'Avoid saline, alkaline, and waterlogged soils', 'Needs TNAU verification'),
    ('brinjal', 'Fertile well-drained sandy loam to silt loam', 'Needs TNAU verification', 'Good drainage on ridges/furrows', 'Add decomposed FYM/compost before planting', 'Avoid waterlogged low-lying soils', 'Needs TNAU verification'),
    ('onion', 'Friable well-drained sandy loam to loamy soils', 'Needs TNAU verification', 'Strict drainage needed to prevent bulb rot', 'Incorporate well-rotted FYM/vermicompost prior to bed prep', 'Avoid heavy clay and saline soils', 'Needs TNAU verification'),
    ('turmeric', 'Fertile well-drained loamy or sandy loam soils', 'Needs TNAU verification', 'Excellent drainage on raised beds is essential', 'High organic manure and green leaf mulching improve rhizome growth', 'Avoid heavy clay and waterlogged fields', 'Needs TNAU verification'),
    ('tapioca', 'Well-drained red lateritic or sandy loam soils', 'Needs TNAU verification', 'Good drainage mandatory to prevent tuber rot', 'Moderate FYM supports tuber bulking', 'Avoid waterlogged clay soils', 'Needs TNAU verification'),
    ('maize', 'Fertile well-drained loamy and black soils', 'Needs TNAU verification', 'Very sensitive to standing water; ensure field drainage', 'Apply FYM/compost during ploughing', 'Avoid waterlogged, saline, and acidic soils', 'Needs TNAU verification'),
    ('grapes', 'Well-drained sandy loam to red loamy soils', 'Needs TNAU verification', 'High drainage needed for root aeration', 'Generous well-rotted FYM/compost in trenches', 'Avoid heavy poorly drained clay and high-salinity soils', 'Needs TNAU verification')
) AS v(slug, soil_type, ph_range, drainage, organic_matter_notes, unsuitable_soil_notes, source)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 3. irrigation_guides (15 rows — 1 per crop)
-- ----------------------------------------------------------------------------
INSERT INTO public.irrigation_guides (
    plant_id, water_requirement, frequency, critical_stages,
    methods, deficiency_symptoms, waterlogging_symptoms, source
)
SELECT p.id, v.water_requirement, v.frequency, v.critical_stages,
       v.methods, v.deficiency_symptoms, v.waterlogging_symptoms, v.source
FROM (VALUES
    ('coconut', 'Moderate to high steady moisture', 'Adjust by soil type and dry season', 'Seedling establishment, button formation, nut development', 'Drip irrigation or basin irrigation with mulching', 'Drooping lower fronds, button shedding, reduced nut size', 'Yellowing fronds, root decay, stagnant water around bole', 'Needs TNAU verification'),
    ('mango', 'Moderate; withhold briefly before flowering where advised', 'Periodic during fruit set and development', 'Flowering, fruit set, fruit enlargement', 'Basin or drip irrigation', 'Leaf wilting, flower/fruit drop, shrivelled fruit', 'Root suffocation, dieback, leaf yellowing', 'Needs TNAU verification'),
    ('paddy', 'High water demand in wetland cultivation', 'Alternate wetting and drying (AWD) where suitable', 'Active tillering, panicle initiation, flowering, grain filling', 'Controlled flooding or AWD', 'Leaf rolling, stunted tillering, unfilled grains', 'Prolonged deep flooding can suppress tillering and root health', 'TNAU Agritech Portal / IRRI'),
    ('banana', 'High continuous soil moisture', 'Frequent light irrigation based on soil moisture', 'Vegetative growth, shooting/flowering, bunch filling', 'Drip irrigation preferred; furrow irrigation', 'Yellowing/drying leaf margins, choked bunch, small fingers', 'Yellowing leaves, corm/root rot, plant toppling', 'Needs TNAU verification'),
    ('chilli', 'Moderate steady moisture without saturation', 'Based on soil moisture and weather', 'Transplanting, flowering, fruit set', 'Drip or furrow irrigation (avoid overhead leaf wetting)', 'Flower/fruit drop, wilting, curling leaves', 'Damping off, wilt, yellowing lower leaves', 'Needs TNAU verification'),
    ('tomato', 'Moderate even moisture', 'Regular schedule avoiding dry-wet swings', 'Flowering, fruit set, fruit enlargement', 'Drip irrigation preferred at soil base', 'Wilting, blossom-end stress, fruit drop', 'Root rot, yellowing, fungal leaf disease spread', 'Needs TNAU verification'),
    ('cotton', 'Moderate; sensitive to both stress and excess water', 'Schedule according to rainfall and soil type', 'Squaring, flowering, boll development', 'Furrow or drip irrigation', 'Wilting, square/boll shedding', 'Yellowing, stunned growth, boll rot', 'Needs TNAU verification'),
    ('groundnut', 'Moderate; avoid wet soil near maturity', 'As needed in light soils', 'Flowering, pegging, pod development', 'Sprinkler or furrow/drip irrigation', 'Drooping leaves, poor pegging, shrivelled pods', 'Yellowing leaves, pod rot, fungal diseases', 'Needs TNAU verification'),
    ('sugarcane', 'High overall seasonal demand', 'Regular intervals adjusted to growth stage', 'Germination, tillering, grand growth phase', 'Drip or furrow irrigation with trash mulch', 'Leaf rolling, drying tips, shortened internodes', 'Yellowing foliage, stunted canes, root rot', 'Needs TNAU verification'),
    ('brinjal', 'Moderate consistent moisture', 'Regular light irrigation', 'Transplanting, flowering, fruiting', 'Drip or furrow irrigation', 'Wilted foliage, bitter/small fruit, flower drop', 'Root rot, bacterial/fungal wilt susceptibility', 'Needs TNAU verification'),
    ('onion', 'Light frequent irrigation; stop near maturity', 'Avoid moisture stress during bulbing', 'Bulb initiation and bulb enlargement', 'Drip or light furrow irrigation', 'Tip drying, small split bulbs', 'Purple blotch, basal/bulb rot, poor storage life', 'Needs TNAU verification'),
    ('turmeric', 'Moderate consistent moisture with drainage', 'Adjust to rainfall and soil type', 'Sprouting, rhizome initiation, rhizome bulking', 'Drip or light furrow irrigation', 'Leaf curling, stunted rhizomes', 'Rhizome rot, yellowing leaves, collapsed stems', 'Needs TNAU verification'),
    ('tapioca', 'Low to moderate; drought-tolerant once established', 'Life-saving/periodic during dry spells', 'Establishment and tuber bulking', 'Furrow or drip irrigation', 'Leaf shedding, reduced tuber yield', 'Severe tuber rot and stem decay', 'Needs TNAU verification'),
    ('maize', 'Moderate; avoid standing water', 'Schedule by growth stage and soil', 'Knee-high, tasseling, silking, grain filling', 'Furrow or drip irrigation', 'Leaf rolling, poor cob filling', 'Yellowing leaves, stunted roots, stalk rot', 'Needs TNAU verification'),
    ('grapes', 'Moderate controlled irrigation by pruning phase', 'Drip irrigation timed to canopy demand', 'Shoot growth, fruit set, berry sizing', 'Drip irrigation', 'Leaf droop, small berries, poor vine vigour', 'Root rot, fungal pressure, poor fruit quality', 'Needs TNAU verification')
) AS v(slug, water_requirement, frequency, critical_stages, methods, deficiency_symptoms, waterlogging_symptoms, source)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 4. nutrient_guides (15 rows — 1 per crop; NO invented NPK ratios)
-- ----------------------------------------------------------------------------
INSERT INTO public.nutrient_guides (
    plant_id, macro_nutrients_npk, micronutrients, nitrogen_deficiency,
    phosphorus_deficiency, potassium_deficiency, organic_inputs, fertilizer_notes, source
)
SELECT p.id, v.macro_nutrients_npk, v.micronutrients, v.nitrogen_deficiency,
       v.phosphorus_deficiency, v.potassium_deficiency, v.organic_inputs, v.fertilizer_notes, v.source
FROM (VALUES
    ('coconut', 'Balanced soil-test-based NPK; avoid excess single nutrient', 'Boron, magnesium, and zinc as indicated by soil/leaf test', 'Uniform yellowing of older fronds', 'Poor root growth and reduced frond production', 'Yellowing/necrosis along older leaflet tips and margins', 'FYM, compost, green leaf manure, vermicompost, coir pith compost', 'Follow TNAU/CPCRI soil-test-based schedule; consult local agricultural officer.', 'Needs TNAU verification'),
    ('mango', 'Balanced NPK applied post-harvest and per orchard age', 'Zinc and boron per deficiency symptoms/soil test', 'Pale green older leaves and weak shoot growth', 'Dull dark leaves and poor flowering/rooting', 'Scorched leaf margins on older foliage', 'Well-decomposed FYM, compost, biofertilizers', 'Follow soil-test recommendations and consult local agricultural officer / KVK.', 'Needs TNAU verification'),
    ('paddy', 'Split nitrogen with balanced P and K per soil test', 'Zinc (important in wetland soils)', 'Yellowing starting from older lower leaves', 'Stunted dark-green plants with reduced tillering', 'Yellow/brown scorching at leaf tips and margins', 'Green leaf manure, FYM, Azolla/biofertilizers', 'Use Leaf Colour Chart (LCC) for nitrogen management where advised; confirm with TNAU/IRRI.', 'TNAU Agritech Portal / IRRI'),
    ('banana', 'High potassium demand alongside balanced N and P', 'Zinc, boron, magnesium if deficient', 'Pale yellowish leaves and slender pseudostem', 'Poor root vigour and delayed shooting', 'Orange-yellow yellowing and drying of older leaf margins', 'FYM, vermicompost, neem cake, biofertilizers', 'Follow split soil-test-based fertigation/application; consult local agri officer.', 'Needs TNAU verification'),
    ('chilli', 'Balanced NPK based on soil test', 'Calcium, boron, zinc if deficient', 'Pale older leaves and slow vegetative growth', 'Purplish tint and weak root/flower set', 'Scorched margins and poor fruit quality', 'FYM, vermicompost, neem cake, biofertilizers', 'Avoid excess nitrogen which promotes succulent pest-prone growth; consult KVK.', 'Needs TNAU verification'),
    ('tomato', 'Balanced NPK with split top-dressing', 'Calcium, boron, magnesium if deficient', 'Yellowing of older lower leaves', 'Purplish undersides and stunted growth', 'Marginal scorching and uneven fruit ripening', 'FYM, compost, vermicompost, biofertilizers', 'Apply based on soil test; follow label/KVK advice.', 'Needs TNAU verification'),
    ('cotton', 'Balanced NPK based on soil test and irrigated/rainfed status', 'Boron, zinc, magnesium if deficient', 'Yellowing of lower leaves and poor canopy', 'Stunted growth and delayed flowering', 'Reddish-brown leaf edges and premature shedding', 'FYM, compost, green manuring, biofertilizers', 'Follow TNAU/CICR soil-test guidance; avoid excessive N.', 'Needs TNAU verification'),
    ('groundnut', 'Starter N with adequate P, K, and calcium for pod filling', 'Calcium, sulphur, boron, zinc as indicated', 'Pale yellowing (check nodulation)', 'Weak root system and poor pod development', 'Marginal yellowing/necrosis of older leaves', 'FYM, Rhizobium/PSB biofertilizers', 'Confirm gypsum/calcium and NPK schedule with TNAU/local agri officer.', 'Needs TNAU verification'),
    ('sugarcane', 'Balanced NPK with split application during tillering', 'Iron and zinc in calcareous/alkaline soils', 'Pale green/yellow leaves and thin canes', 'Poor root growth and delayed tillering', 'Yellowing/drying of older leaf margins', 'FYM, pressmud compost, trash mulching, biofertilizers', 'Follow soil-test-based schedule; consult local agri officer / sugar mill agronomist.', 'Needs TNAU verification'),
    ('brinjal', 'Balanced NPK split across growth and harvest', 'Boron, zinc, calcium if deficient', 'Pale older leaves and weak branching', 'Dark dull leaves and reduced flowering', 'Marginal leaf scorch and small fruit', 'FYM, vermicompost, neem cake', 'Base doses strictly on soil test and TNAU guide.', 'Needs TNAU verification'),
    ('onion', 'Balanced NPK with sulphur importance for bulbs', 'Sulphur and zinc per soil test', 'Uniform pale yellowing of older leaves', 'Poor root/bulb formation', 'Tip yellowing and poor storage durability', 'Well-rotted FYM, vermicompost, biofertilizers', 'Avoid late excess nitrogen near maturity; consult local agri officer.', 'Needs TNAU verification'),
    ('turmeric', 'Balanced NPK rich in organic matter and potassium', 'Zinc, iron, boron if deficient', 'Pale yellowing of lower leaves', 'Stunted shoots and weak rhizomes', 'Marginal scorching on older leaves', 'Generous FYM, green leaf mulch, vermicompost, neem cake', 'Follow soil-test-based split application per TNAU/IISR.', 'Needs TNAU verification'),
    ('tapioca', 'Balanced NPK with potassium emphasis for tuber bulking', 'Zinc/iron if deficiency symptoms appear', 'Pale yellow older leaves and thin stems', 'Poor root and tuber initiation', 'Marginal scorching and small starchy tubers', 'FYM, compost, green manuring', 'Confirm exact local recommendations via soil test / TNAU.', 'Needs TNAU verification'),
    ('maize', 'Balanced NPK with split nitrogen application', 'Zinc (common deficiency in maize)', 'V-shaped yellowing starting at older leaf tips', 'Purplish tint on young leaves/stems', 'Yellow/brown margins on lower leaves', 'FYM, compost, biofertilizers', 'Follow soil-test-based split schedule; consult local KVK.', 'Needs TNAU verification'),
    ('grapes', 'Balanced NPK aligned with foundation and fruit pruning', 'Zinc, boron, iron, magnesium per petiole/soil test', 'Pale shoots and weak vine growth', 'Poor root and cluster development', 'Marginal necrosis and poor berry sweetness/colour', 'Well-rotted FYM, compost, neem cake, biofertilizers', 'Follow petiole/soil test guidance; consult local agri officer / NRCG.', 'Needs TNAU verification')
) AS v(slug, macro_nutrients_npk, micronutrients, nitrogen_deficiency, phosphorus_deficiency, potassium_deficiency, organic_inputs, fertilizer_notes, source)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 5. harvesting_guides (15 rows — 1 per crop)
-- ----------------------------------------------------------------------------
INSERT INTO public.harvesting_guides (
    plant_id, maturity_indicators, harvest_method, post_harvest_handling, storage_guidance, source
)
SELECT p.id, v.maturity_indicators, v.harvest_method, v.post_harvest_handling, v.storage_guidance, v.source
FROM (VALUES
    ('coconut', 'Bunches show brown husk colour and hollow sound on tapping (dry nuts)', 'Manual climbing or pole harvesting by trained workers', 'Dehusk and grade based on end use (tender vs copra)', 'Store mature nuts in cool, dry, ventilated shade', 'Needs TNAU verification'),
    ('mango', 'Full shoulders, slight colour break, natural aroma', 'Harvest with stalk attached using harvesting poles/nets', 'Avoid sap burn; sort, grade, and cool promptly', 'Store in cool well-ventilated crates without bruising', 'Needs TNAU verification'),
    ('paddy', 'Panicles turn golden yellow and grains firm up', 'Manual sickle or combine harvesting', 'Thresh cleanly and sun-dry to safe storage moisture', 'Store dry grains in clean, airtight/pest-proof bags off the floor', 'TNAU Agritech Portal / IRRI'),
    ('banana', 'Angles on fingers round out; colour changes slightly', 'Cut bunch cleanly leaving stalk handle without bruising', 'De-hand, wash cleanly, remove latex, sort by grade', 'Keep in cool ventilated area away from direct sun', 'Needs TNAU verification'),
    ('chilli', 'Firm bright green pods or fully deep red mature pods', 'Hand-pick gently leaving calyx intact', 'Remove damaged pods; sun-dry cleanly for dry chilli', 'Store dry chilli in moisture-proof bags in cool dry room', 'Needs TNAU verification'),
    ('tomato', 'Breaker to pink/red stage depending on transport distance', 'Hand-pick carefully with gentle twist', 'Sort damaged fruit; pack in shallow ventilated crates', 'Keep shaded and cool; avoid crushing layers', 'Needs TNAU verification'),
    ('cotton', 'Fully burst fluffy dry bolls', 'Pick clean dry seed cotton in morning hours after dew dries', 'Remove dry leaf trash and stain-damaged locks separately', 'Store dry seed cotton in clean ventilated shed away from moisture', 'Needs TNAU verification'),
    ('groundnut', 'Yellowing lower leaves and dark inner shell veins', 'Lift plants carefully when soil is slightly moist', 'Strip pods and dry thoroughly to safe moisture', 'Store well-dried pods in clean dry bags protected from humidity', 'Needs TNAU verification'),
    ('sugarcane', 'Mature canes with firm sweetness and field-level maturity test', 'Harvest close to ground level with sharp knife', 'Remove trash and tops promptly; crush/deliver quickly', 'Avoid prolonged field stacking after harvest to prevent sugar loss', 'Needs TNAU verification'),
    ('brinjal', 'Glossy tender fruit with soft immature seeds', 'Harvest with stalk/calyx using sharp knife/secateurs', 'Grade by size and remove bored/bruised fruit', 'Store in cool ventilated baskets; market promptly', 'Needs TNAU verification'),
    ('onion', 'Neck fall and drying outer foliage', 'Carefully lift bulbs without bruising', 'Cure in shade with good airflow until outer skins dry', 'Store cured bulbs in airy racks protected from dampness', 'Needs TNAU verification'),
    ('turmeric', 'Leaves turn yellow and dry completely', 'Carefully dig rhizomes avoiding injury', 'Clean soil, boil/cure as per standard post-harvest method, dry thoroughly', 'Store dried rhizomes in dry airtight bags in cool room', 'Needs TNAU verification'),
    ('tapioca', 'Mature root starch level and yellowing older leaves', 'Loosen soil and gently pull roots without snapping', 'Clean soil and market/process quickly', 'Fresh roots perish rapidly; keep shaded or process promptly', 'Needs TNAU verification'),
    ('maize', 'Dry husks, firm hard kernels with black layer formation', 'Snap dry cobs manually or harvest mechanically', 'Dry cobs thoroughly before shelling; winnow cleanly', 'Store dry grain in airtight clean containers/bags off the floor', 'Needs TNAU verification'),
    ('grapes', 'Uniform berry colour, sweetness, and natural bloom', 'Clip clusters carefully with secateurs without rubbing bloom', 'Remove damaged/split berries; pack in padded ventilated boxes', 'Keep cool and shaded immediately after harvest', 'Needs TNAU verification')
) AS v(slug, maturity_indicators, harvest_method, post_harvest_handling, storage_guidance, source)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id) DO NOTHING;
