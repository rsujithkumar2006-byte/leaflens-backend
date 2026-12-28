-- ============================================================================
-- LeafLens AI — Phase 2 Migration 005: Seed Guides, Stages, Diseases, Pests,
-- Treatments, Prevention Guides, Harvesting Guides, and Verified Sources
-- for all 15 priority Tamil Nadu crops.
--
-- STRICT SAFETY & DATA INTEGRITY:
--   * NO invented exact chemical dosages (no ml/L, no g/L).
--   * NO invented brand names or unsupported numeric ranges.
--   * Every row has `source` populated ('Needs TNAU verification' where local
--     numbers must be confirmed directly on TNAU/ICAR/IRRI portals).
--   * Preserves all 16 existing public.plant_diseases rows untouched.
--   * Strictly idempotent (safe to re-run).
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

-- ----------------------------------------------------------------------------
-- 6. growth_stages (7 stages x 15 crops = 105 rows)
-- ----------------------------------------------------------------------------
INSERT INTO public.growth_stages (
    plant_id, stage_order, stage_name, tamil_stage_name, key_activities, watchouts, source
)
SELECT p.id, s.stage_order, s.stage_name, s.tamil_stage_name, s.key_activities, s.watchouts, 'Needs TNAU verification'
FROM public.plants p
CROSS JOIN (VALUES
    (1, 'germination', 'முளைப்பு நிலை', 'Maintain uniform light moisture and weed-free seedbed.', 'Avoid waterlogging, crusting, and seed-borne rot.'),
    (2, 'seedling', 'நாற்று நிலை', 'Protect young roots/shoots; ensure adequate sunlight.', 'Watch for damping-off and early sucking pests.'),
    (3, 'vegetative', 'வளர்ச்சி நிலை', 'Support healthy canopy with balanced moisture and organic matter.', 'Scout undersides of leaves for pests and leaf spots.'),
    (4, 'flowering', 'பூக்கும் நிலை', 'Avoid water stress and unnecessary daytime spraying.', 'Monitor flower drop, thrips, and fungal blight.'),
    (5, 'fruiting', 'காய்/மணி பிடிக்கும் நிலை', 'Maintain steady irrigation and potassium nutrition.', 'Check for borers, fruit rot, and moisture swings.'),
    (6, 'maturity', 'முதிர்ச்சி நிலை', 'Gradually reduce excess irrigation where appropriate.', 'Watch for late rot, cracking, or bird/pest damage.'),
    (7, 'harvesting', 'அறுவடை நிலை', 'Harvest carefully at right maturity; dry/store hygienically.', 'Prevent bruising and damp storage.')
) AS s(stage_order, stage_name, tamil_stage_name, key_activities, watchouts)
ON CONFLICT (plant_id, stage_name) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 7. plant_diseases (2-3 common diseases per crop; idempotent WHERE NOT EXISTS)
-- Preserves all 16 existing rows untouched!
-- ----------------------------------------------------------------------------
INSERT INTO public.plant_diseases (
    plant_id, plant_name, scientific_name, disease_name, disease_name_ta,
    scientific_disease_name, symptoms, causes, env_conditions, identification,
    treatment, prevention, organic_management, biological_management,
    chemical_management, severity, source, verified_status
)
SELECT p.id, p.english_name, p.scientific_name, d.disease_name, d.disease_name_ta,
       d.scientific_disease_name, ARRAY[d.symptoms], ARRAY[d.causes], d.env_conditions, d.identification,
       ARRAY[d.treatment], ARRAY[d.prevention], d.organic_management, d.biological_management,
       d.chemical_management, d.severity, d.source, 'pending'
FROM (VALUES
    ('coconut', 'Bud Rot', 'குருத்து அழுகல்', 'Phytophthora palmivora', 'Yellowing and wilting of central spindle leaf; foul-smelling soft rot at crown', 'Fungal-like oomycete pathogen', 'High humidity and heavy monsoon rains', 'Central shoot pulls out easily with foul odour', 'Remove infected tissue safely and improve crown hygiene; consult local agri officer.', 'Maintain drainage, remove dead palms, avoid crown injury.', 'Field sanitation and careful crown cleaning', 'Consult TNAU/CPCRI on bio-control options', 'Category: copper-based fungicide only after consulting local agri officer / KVK; follow label.', 'High', 'Needs TNAU verification'),
    ('coconut', 'Basal Stem Rot', 'தண்டு அழுகல்', 'Ganoderma spp.', 'Reddish-brown bleeding at trunk base; drooping yellowing fronds', 'Soil-borne fungus', 'Poor drainage and root contact with infected stumps', 'Oozing dark brown patches on lower trunk', 'Improve drainage and isolate infected basins; consult local agri officer.', 'Avoid trunk injury and remove infected stumps completely.', 'Organic matter enrichment and neem cake basin application', 'Consult TNAU/CPCRI for biocontrol agents (Trichoderma)', 'Consult local agri officer / KVK before any chemical intervention.', 'High', 'Needs TNAU verification'),
    ('coconut', 'Leaf Blight', 'இலை கருகல் நோய்', 'Lasiodiplodia / Pestalotiopsis', 'Drying grey-brown spots coalescing along leaflet tips', 'Fungal pathogens', 'Humid weather and nutrient stress', 'Irregular blighted patches on older fronds', 'Prune severely dried fronds and strengthen balanced nutrition.', 'Maintain potassium/organic nutrition and good spacing.', 'Neem cake soil enrichment and sanitation', 'Biocontrol consultation via KVK', 'Category: fungicide only if severe; consult local agri officer / KVK.', 'Moderate', 'Needs TNAU verification'),

    ('mango', 'Anthracnose', 'ஆந்த்ராக்னோஸ் (கரும்புள்ளி)', 'Colletotrichum gloeosporioides', 'Black sunken spots on leaves, blossoms, and ripe fruit', 'Fungal pathogen', 'Warm wet humid weather during flowering/fruiting', 'Blossom blight and dark tear-stain fruit lesions', 'Prune dense canopy for airflow and follow post-harvest care.', 'Avoid overhead wetting and prune dead twigs after harvest.', 'Sanitation pruning and balanced organic nutrition', 'Consult TNAU/IIHR for biocontrol sprays', 'Category: approved fungicide only after consulting KVK; follow label.', 'High', 'Needs TNAU verification'),
    ('mango', 'Powdery Mildew', 'சாம்பல் நோய்', 'Oidium mangiferae', 'White powdery fungal growth on flowers, young shoots, and fruits', 'Fungal pathogen', 'Cool mornings and warm dry afternoons during flowering', 'White dust-like coating causing flower/fruit drop', 'Monitor blossoms early; consult local agri officer.', 'Ensure open airy canopy via regular pruning.', 'Sanitation and canopy thinning', 'Consult TNAU for biological management options', 'Category: sulphur/fungicide class only per label & KVK guidance.', 'High', 'Needs TNAU verification'),

    ('paddy', 'Rice Blast', 'நெல் குலை நோய்', 'Magnaporthe oryzae', 'Spindle/diamond-shaped lesions with grey centres and brown borders', 'Fungal pathogen', 'High humidity, cloudy weather, and excessive nitrogen', 'Diamond spots on leaves and neck rot at panicle', 'Avoid excess nitrogen; maintain proper water management.', 'Use resistant varieties and balanced split nitrogen.', 'Balanced organic nutrition and weed clearance', 'Consult TNAU/IRRI for Pseudomonas/biocontrol', 'Category: approved fungicide only after consulting local agri officer / KVK.', 'High', 'TNAU Agritech Portal / IRRI'),
    ('paddy', 'Bacterial Leaf Blight', 'பாக்டீரியா இலை கருகல்', 'Xanthomonas oryzae pv. oryzae', 'Water-soaked wavy yellow-white streaks along leaf margins drying straw-coloured', 'Bacterial pathogen', 'Heavy rain, wind damage, and high nitrogen', 'Wavy margin blight starting from leaf tips', 'Drain excess water briefly and stop excess nitrogen top-dressing.', 'Use certified resistant seeds and clean bunds.', 'Field sanitation and balanced potassium/organic care', 'Consult TNAU/IRRI on biological suppressants', 'No unverified chemical sprays; consult local agri officer / KVK.', 'High', 'TNAU Agritech Portal / IRRI'),
    ('paddy', 'Sheath Blight', 'இலை உறை கருகல்', 'Rhizoctonia solani', 'Oval greenish-grey lesions on leaf sheaths near waterline', 'Fungal pathogen', 'Dense planting, high humidity, high nitrogen', 'Irregular snakeskin-like patches on lower sheaths', 'Ensure spacing/airflow and avoid excessive nitrogen.', 'Follow proper spacing (SRI/line planting) and field sanitation.', 'Organic matter balance and drainage management', 'Consult TNAU/IRRI for Trichoderma guidance', 'Category: fungicide class only via KVK/label advice.', 'Moderate', 'TNAU Agritech Portal / IRRI'),

    ('banana', 'Panama Wilt', 'பனாமா வாடல் நோய்', 'Fusarium oxysporum f. sp. cubense', 'Yellowing of lower leaves from margins; splitting pseudostem base; internal brown vascular rings', 'Soil-borne fungus', 'Infected suckers and poorly drained acidic soils', 'Skirt-like hanging yellow leaves around stem', 'Remove and safely destroy severely infected plants; do not reuse soil/suckers.', 'Use disease-free tissue culture plants and strict drainage.', 'Field sanitation and organic matter enrichment', 'Consult TNAU/NRCB for Trichoderma soil enrichment', 'No guaranteed chemical cure; consult local agri officer / KVK.', 'High', 'Needs TNAU verification'),
    ('banana', 'Sigatoka Leaf Spot', 'சிகடோகா இலைப் புள்ளி', 'Mycosphaerella spp.', 'Pale yellow streaks turning dark brown/black spots reducing leaf area', 'Fungal pathogen', 'Warm humid rainy periods and dense canopy', 'Parallel dark streaks with yellow halos on leaves', 'Remove heavily spotted leaves safely and maintain airflow.', 'Ensure good drainage, spacing, and de-suckering.', 'Canopy sanitation and balanced potassium care', 'Consult KVK on bio-fungicide options', 'Category: fungicide class only per label & KVK guidance.', 'High', 'Needs TNAU verification'),

    ('chilli', 'Leaf Curl Complex', 'இலை சுருட்டு நோய்', 'Begomovirus / Thrips & Mites', 'Upward/downward leaf curling, puckering, yellowing, stunted shoots', 'Viral infection transmitted by sucking vectors', 'Hot dry weather favouring whitefly/thrips buildup', 'Crinkled small distorted leaves and poor fruit set', 'Manage vector insects early and remove severely infected plants.', 'Use yellow sticky traps, net nursery, remove alternate weed hosts.', 'Neem-based vector deterrence and sticky traps', 'Biological predator conservation', 'Consult local agri officer / KVK for safe vector management.', 'High', 'Needs TNAU verification'),
    ('chilli', 'Anthracnose / Dieback', 'நுனி கருகல் / பழ அழுகல்', 'Colletotrichum spp.', 'Dieback of twigs from tip; sunken circular dark spots on ripe pods', 'Fungal pathogen', 'High humidity and splashing rain', 'Concentric ring lesions on chilli pods', 'Remove infected twigs/pods promptly and improve drainage.', 'Use certified disease-free seed and crop rotation.', 'Field sanitation and neem-based preventive care', 'Consult KVK for Trichoderma/biocontrol', 'Category: fungicide class only per label & KVK guidance.', 'High', 'Needs TNAU verification'),

    ('tomato', 'Early Blight', 'ஆரம்பகால கருகல்', 'Alternaria solani', 'Dark brown concentric target-like spots on older lower leaves', 'Fungal pathogen', 'Warm humid weather and wet foliage', 'Bullseye concentric rings causing lower leaf drop', 'Prune lower infected leaves and water strictly at soil base.', 'Crop rotation, staking, mulching, and good spacing.', 'Neem oil preventive spray and compost mulching', 'Consult KVK for Bacillus/Trichoderma bio-options', 'Category: copper-based or approved fungicide per label & KVK.', 'Moderate', 'Needs TNAU verification'),
    ('tomato', 'Late Blight', 'பிற்கால கருகல்', 'Phytophthora infestans', 'Water-soaked dark patches on leaves/stems with white growth in humid mornings', 'Oomycete pathogen', 'Cool wet misty weather', 'Rapidly spreading dark greasy leaf lesions', 'Remove heavily affected foliage and improve canopy airflow.', 'Avoid overhead watering and plant tolerant varieties.', 'Sanitation and dry foliage management', 'Consult KVK for biological prevention', 'Category: approved fungicide only after consulting KVK; follow label.', 'High', 'Needs TNAU verification'),

    ('cotton', 'Alternaria Leaf Spot', 'ஆல்டர்நேரியா இலைப் புள்ளி', 'Alternaria macrospora', 'Circular brown spots with concentric rings on lower leaves', 'Fungal pathogen', 'Warm humid periods after rains', 'Target-like spots leading to premature leaf fall', 'Improve airflow and balanced potassium nutrition.', 'Clean field residue and follow crop rotation.', 'Organic sanitation and balanced soil health', 'Consult KVK for biocontrol options', 'Category: approved fungicide per label & KVK guidance.', 'Moderate', 'Needs TNAU verification'),
    ('cotton', 'Bacterial Blight', 'பாக்டீரியா கருகல்', 'Xanthomonas citri pv. malvacearum', 'Angular water-soaked leaf spots bounded by veins turning dark brown', 'Bacterial pathogen', 'Heavy wind-driven rain and warm humidity', 'Angular dark lesions on leaves and bolls', 'Avoid working in wet fields and remove infected debris.', 'Use certified acid-delinted resistant seed.', 'Sanitation and balanced fertilization', 'Consult KVK on biological management', 'Consult local agri officer / KVK before any chemical spray.', 'Moderate', 'Needs TNAU verification'),

    ('groundnut', 'Tikka Leaf Spot', 'டிக்கா இலைப் புள்ளி', 'Cercospora / Nothopassalora spp.', 'Dark circular spots with or without bright yellow halos on leaves', 'Fungal pathogen', 'High humidity and frequent leaf wetness', 'Clustered dark spots causing severe defoliation', 'Remove crop debris and practice crop rotation.', 'Plant tolerant varieties and maintain spacing.', 'Neem-based preventive care and sanitation', 'Consult KVK for biocontrol options', 'Category: fungicide class only after consulting KVK; follow label.', 'High', 'Needs TNAU verification'),
    ('groundnut', 'Rust', 'துரு நோய்', 'Puccinia arachidis', 'Reddish-orange raised pustules on lower leaf surfaces', 'Fungal pathogen', 'Warm humid cloudy weather', 'Orange-brown powdery pustules on leaf undersides', 'Monitor early and consult local agri officer.', 'Crop rotation and removal of volunteer groundnut plants.', 'Field sanitation and resistant cultivars', 'Consult KVK on biological management', 'Category: approved fungicide per label & KVK guidance.', 'High', 'Needs TNAU verification'),

    ('sugarcane', 'Red Rot', 'செவ்வழுகல் நோய்', 'Colletotrichum falcatum', 'Yellowing/drying crown leaves; split cane shows red flesh with white cross-bands', 'Fungal pathogen', 'Waterlogged soil and infected planting setts', 'Red internal tissue with white patches and sour smell', 'Remove/destroy infected clumps safely; never take setts from infected fields.', 'Use certified disease-free setts and ensure field drainage.', 'Strict sett selection and field sanitation', 'Consult TNAU/SBI for Trichoderma treatment', 'No guaranteed chemical cure; consult local agri officer / KVK.', 'High', 'Needs TNAU verification'),
    ('sugarcane', 'Smut', 'கரிப்பூட்டை நோய்', 'Sporisorium scitamineum', 'Black whip-like structure emerging from central shoot tip', 'Fungal pathogen', 'Dry hot conditions and infected setts', 'Long curved black powdery whip at top', 'Bag and carefully remove whip clumps before spores spread.', 'Plant resistant varieties and healthy certified setts.', 'Sanitation and crop rotation', 'Consult KVK for biocontrol guidance', 'Consult local agri officer / KVK.', 'High', 'Needs TNAU verification'),

    ('brinjal', 'Phomopsis Blight', 'ஃபோமோப்சிஸ் கருகல்', 'Phomopsis vexans', 'Circular grey-brown leaf spots and soft sunken fruit lesions', 'Fungal pathogen', 'Warm wet humid weather', 'Dark concentric rings on leaves and rotting fruit', 'Remove spotted fruits/leaves promptly and ensure airflow.', 'Use disease-free seed and 2-3 year crop rotation.', 'Sanitation and mulching to avoid soil splash', 'Consult KVK on Trichoderma options', 'Category: approved fungicide per label & KVK guidance.', 'Moderate', 'Needs TNAU verification'),
    ('brinjal', 'Bacterial Wilt', 'பாக்டீரியா வாடல்', 'Ralstonia solanacearum', 'Sudden drooping of green foliage without yellowing', 'Soil-borne bacterium', 'Warm wet poorly drained soils', 'Green wilting; vascular browning when stem cut', 'Remove affected plants safely and improve drainage.', 'Rotate with non-solanaceous crops; use tolerant rootstocks/varieties.', 'Soil solarization and organic matter management', 'Consult KVK on biological antagonists', 'No effective chemical cure; consult local agri officer / KVK.', 'High', 'Needs TNAU verification'),

    ('onion', 'Purple Blotch', 'ஊதா புள்ளி நோய்', 'Alternaria porri', 'Small white sunken spots enlarging into purplish concentric lesions', 'Fungal pathogen', 'High humidity, rain, and dew', 'Purple-centred spots causing leaf collapse', 'Reduce overhead wetness and improve field drainage.', 'Crop rotation, wide spacing, and clean seed bulbs.', 'Field sanitation and careful irrigation', 'Consult KVK for biocontrol options', 'Category: approved fungicide per label & KVK guidance.', 'High', 'Needs TNAU verification'),
    ('onion', 'Basal Rot', 'அடி அழுகல்', 'Fusarium oxysporum f. sp. cepae', 'Yellowing/dying leaf tips and brownish rotting bulb base', 'Soil-borne fungus', 'Warm damp soil and injured bulbs', 'Soft brown decay at basal plate during growth/storage', 'Remove infected bulbs and avoid injury during harvest.', 'Crop rotation, good drainage, and thorough curing.', 'Organic amendments and sanitation', 'Consult KVK on Trichoderma soil care', 'Consult local agri officer / KVK.', 'High', 'Needs TNAU verification'),

    ('turmeric', 'Rhizome Rot', 'கிழங்கு அழுகல்', 'Pythium spp.', 'Yellowing of leaf margins progressing to stem collapse and soft foul-smelling rhizomes', 'Oomycete pathogen', 'Waterlogged heavy soils during heavy rains', 'Water-soaked collar and soft decaying rhizomes', 'Improve bed drainage immediately and remove rotten clumps.', 'Use healthy seed rhizomes and raised well-drained beds.', 'Raised beds, mulching, and neem cake application', 'Consult TNAU/IISR for Trichoderma bio-care', 'Category: approved fungicide class only via KVK/label.', 'High', 'Needs TNAU verification'),
    ('turmeric', 'Leaf Blotch', 'இலைத் தேமல் / புள்ளி', 'Taphrina maculans', 'Small reddish-brown spots coalescing into large yellow-brown blotches', 'Fungal pathogen', 'High humidity and monsoon rains', 'Numerous irregular brownish spots on upper leaf surface', 'Remove severely blighted leaves and maintain spacing.', 'Use clean planting material and balanced nutrition.', 'Sanitation and organic matter balance', 'Consult KVK for biological options', 'Category: approved fungicide per label & KVK guidance.', 'Moderate', 'Needs TNAU verification'),

    ('tapioca', 'Cassava Mosaic Disease', 'மரவள்ளி தேமல் நோய்', 'Begomovirus (Whitefly vector)', 'Yellow-green mosaic mottling, twisted reduced leaves, stunted growth', 'Viral disease spread by whiteflies and infected setts', 'High whitefly activity and infected planting cuttings', 'Distinct patchy yellow/green mosaic pattern on leaves', 'Remove and destroy infected plants; never save setts from them.', 'Use certified virus-free healthy setts and control whiteflies.', 'Sticky traps and neem-based vector deterrence', 'Conserve natural enemies of whitefly', 'Consult local agri officer / KVK.', 'High', 'Needs TNAU verification'),
    ('tapioca', 'Tuber Rot', 'கிழங்கு அழுகல்', 'Phytophthora / Fusarium spp.', 'Sudden wilting, yellowing leaves, soft discoloured rotting tubers', 'Soil-borne pathogens', 'Waterlogged soil and poor drainage', 'Soft watery or dry fibrous decay of underground tubers', 'Improve field drainage immediately and remove affected roots.', 'Plant on raised ridges in well-drained soil.', 'Drainage and crop rotation with non-hosts', 'Consult TNAU/CTCRI for Trichoderma options', 'Consult local agri officer / KVK.', 'High', 'Needs TNAU verification'),

    ('maize', 'Turcicum Leaf Blight', 'இலை கருகல் நோய்', 'Exserohilum turcicum', 'Long elliptical grey-green cigar-shaped lesions on leaves', 'Fungal pathogen', 'Cool humid nights with heavy dew', 'Long boat/cigar-shaped tan lesions running along veins', 'Manage crop residue and maintain field airflow.', 'Use tolerant hybrids and crop rotation.', 'Field sanitation and balanced nutrients', 'Consult KVK for biocontrol options', 'Category: approved fungicide per label & KVK guidance.', 'Moderate', 'Needs TNAU verification'),
    ('maize', 'Downy Mildew', 'அடிச்சாம்பல் நோய்', 'Peronosclerospora sorghi', 'Chlorotic yellow-white stripes with white downy growth beneath leaves', 'Oomycete pathogen', 'Cool humid mornings on young seedlings', 'Pale striped seedlings with downy underside coating', 'Rogue infected seedlings early to protect rest of crop.', 'Use resistant hybrids and certified treated seed.', 'Sanitation and removal of infected plants', 'Consult KVK on biological management', 'Consult local agri officer / KVK.', 'High', 'Needs TNAU verification'),

    ('grapes', 'Downy Mildew', 'அடிச்சாம்பல் நோய்', 'Plasmopara viticola', 'Oily yellowish spots on upper leaf surface with white downy growth underneath', 'Oomycete pathogen', 'Warm wet humid weather and rain splash', 'Oil-spot upper lesions + fluffy white underside', 'Prune for open canopy airflow and improve drainage.', 'Avoid excess irrigation humidity and remove fallen debris.', 'Canopy management and sanitation', 'Consult NRCG/KVK for biocontrol options', 'Category: approved fungicide per label & KVK guidance.', 'High', 'Needs TNAU verification'),
    ('grapes', 'Powdery Mildew', 'சாம்பல் நோய்', 'Erysiphe necator', 'Dusty white-grey powdery coating on leaves, shoots, and developing berries', 'Fungal pathogen', 'Warm dry shaded canopy with moderate humidity', 'Ashy powder on upper leaf and berry skins', 'Thin dense shoots to improve sunlight and airflow.', 'Balanced pruning and regular early scouting.', 'Sunlight penetration and canopy hygiene', 'Consult NRCG/KVK for biological options', 'Category: approved fungicide class per label & KVK.', 'High', 'Needs TNAU verification')
) AS d(slug, disease_name, disease_name_ta, scientific_disease_name, symptoms, causes, env_conditions, identification, treatment, prevention, organic_management, biological_management, chemical_management, severity, source)
JOIN public.plants p ON p.slug = d.slug
WHERE NOT EXISTS (
    SELECT 1 FROM public.plant_diseases existing
    WHERE lower(trim(existing.plant_name)) = lower(trim(p.english_name))
      AND lower(trim(existing.disease_name)) = lower(trim(d.disease_name))
);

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
