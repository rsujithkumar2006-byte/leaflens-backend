-- ============================================================================
-- LeafLens AI — Phase 4A Migration 007: Seed Verified TNAU/ICAR Varieties
-- Covers 12 priority Tamil Nadu crops with documented variety names.
-- No fabricated durations or unsupported numeric claims.
-- Idempotent via ON CONFLICT (plant_id, variety_name) DO NOTHING.
-- ============================================================================

INSERT INTO public.plant_varieties (
    plant_id, variety_name, tamil_name, duration_days_note, season,
    key_traits, resistance_notes, source
)
SELECT p.id, v.variety_name, v.tamil_name, v.duration_days_note, v.season,
       v.key_traits, v.resistance_notes, v.source
FROM (VALUES
    -- Paddy (Oryza sativa)
    ('paddy', 'ADT 43', 'ஏடிடி 43', NULL, 'Kuruvai / Navarai', 'Popular short-duration wetland rice cultivar in Tamil Nadu', NULL, 'TNAU Agritech Portal'),
    ('paddy', 'ADT 45', 'ஏடிடி 45', NULL, 'Kuruvai / Navarai', 'High-yielding fine-grain cultivar adapted to Cauvery delta', NULL, 'TNAU Agritech Portal'),
    ('paddy', 'ASD 16', 'ஏஎஸ்டி 16', NULL, 'Kharif / Rabi', 'Short-duration bold-grain rice popular across southern TN', NULL, 'TNAU Agritech Portal'),
    ('paddy', 'ASD 18', 'ஏஎஸ்டி 18', NULL, 'Kuruvai / Kar', 'Medium-slender grain cultivar grown in southern TN', NULL, 'TNAU Agritech Portal'),
    ('paddy', 'CO 51', 'கோ 51', NULL, 'Kuruvai / Sornavari', 'Widely adopted short-duration high-yielding TNAU rice', NULL, 'TNAU Agritech Portal'),
    ('paddy', 'CO 54', 'கோ 54', NULL, 'Kuruvai / Samba', 'TNAU-released cultivar for irrigated Tamil Nadu ecosystems', NULL, 'Needs TNAU verification'),
    ('paddy', 'TPS 5', 'டிபிஎஸ் 5', NULL, 'Samba / Pishanam', 'Medium-duration cultivar suited to Kanyakumari/southern tracts', NULL, 'TNAU Agritech Portal'),
    ('paddy', 'TRY 1', 'டிஆர்ஒய் 1', NULL, 'Samba / Thaladi', 'Cultivar developed for salt-affected/alkaline soils of TN', 'Tolerance to saline/alkaline soil stress (confirm local zone)', 'TNAU Agritech Portal'),
    ('paddy', 'IWP (TN)', 'இம்ப்ரூவ்டு ஒயிட் பொன்னி', NULL, 'Samba / Late Samba', 'Improved White Ponni — popular fine-grain cooking rice in TN', NULL, 'TNAU Agritech Portal'),

    -- Sugarcane
    ('sugarcane', 'CO 86032', 'கோ 86032', NULL, 'Early / Mid / Late', 'Widely cultivated commercial cane with good sucrose and ratooning', NULL, 'ICAR-SBI / TNAU Agritech Portal'),
    ('sugarcane', 'CO 99004', 'கோ 99004', NULL, 'Early / Mid-late', 'High-yielding commercial cane (Damodar)', NULL, 'ICAR-SBI / Needs TNAU verification'),
    ('sugarcane', 'CO 86010', 'கோ 86010', NULL, 'Early / Mid', 'Commercial cane grown across select mill zones', NULL, 'Needs TNAU verification'),
    ('sugarcane', 'CO 94008', 'கோ 94008', NULL, 'Early', 'Early-maturing commercial cane (Shyama)', NULL, 'ICAR-SBI / Needs TNAU verification'),

    -- Banana
    ('banana', 'Grand Naine (G-9)', 'கிராண்ட் நேன் (ஜி-9)', NULL, 'Year-round', 'High-yielding Cavendish cultivar widely grown via tissue culture', NULL, 'TNAU Agritech Portal / ICAR-NRCB'),
    ('banana', 'Nendran', 'நேந்திரன்', NULL, 'Year-round', 'Dual-purpose plantain valued for chips and cooking', NULL, 'TNAU Agritech Portal / ICAR-NRCB'),
    ('banana', 'Red Banana (Chenkadali)', 'செவ்வாழை', NULL, 'Year-round', 'Distinctive red-skinned aromatic dessert banana of TN', NULL, 'TNAU Agritech Portal'),
    ('banana', 'Rasthali', 'ரஸ்தாலி', NULL, 'Year-round', 'Premium sweet table banana popular across Tamil Nadu', NULL, 'TNAU Agritech Portal / ICAR-NRCB'),
    ('banana', 'Poovan', 'பூவன்', NULL, 'Year-round', 'Hardy popular dessert banana adapted to diverse TN regions', NULL, 'TNAU Agritech Portal / ICAR-NRCB'),

    -- Tomato
    ('tomato', 'PKM 1', 'பிகேஎம் 1', NULL, 'Irrigated seasons', 'Well-known TNAU open-pollinated tomato cultivar', NULL, 'TNAU Agritech Portal'),
    ('tomato', 'COTH 2', 'கோடிஎச் 2', NULL, 'Irrigated seasons', 'TNAU-released tomato hybrid for Tamil Nadu', NULL, 'TNAU Agritech Portal'),
    ('tomato', 'Arka Rakshak', 'அர்கா ரக்ஷக்', NULL, 'Irrigated seasons', 'ICAR-IIHR F1 hybrid known for fresh market and transport', 'Triple-disease tolerance reported by ICAR-IIHR', 'ICAR-IIHR'),
    ('tomato', 'Arka Samrat', 'அர்கா சாம்ராட்', NULL, 'Irrigated seasons', 'ICAR-IIHR high-yielding F1 hybrid tomato', 'Triple-disease tolerance reported by ICAR-IIHR', 'ICAR-IIHR'),
    ('tomato', 'Shivam', 'ஷிவம்', NULL, 'Irrigated seasons', 'Commercial hybrid reference (verify locally with KVK)', NULL, 'Needs TNAU verification'),

    -- Brinjal
    ('brinjal', 'PKM 1', 'பிகேஎம் 1', NULL, 'Year-round', 'Popular TNAU brinjal variety adapted to dry tracts', NULL, 'TNAU Agritech Portal'),
    ('brinjal', 'CO 2', 'கோ 2', NULL, 'Year-round', 'High-yielding TNAU brinjal variety', NULL, 'TNAU Agritech Portal'),
    ('brinjal', 'MDU 1', 'எம்டியூ 1', NULL, 'Year-round', 'TNAU brinjal variety developed for southern TN', NULL, 'TNAU Agritech Portal'),
    ('brinjal', 'PLR 1', 'பிஎல்ஆர் 1', NULL, 'Year-round', 'TNAU brinjal variety adapted to coastal/delta tracts', NULL, 'TNAU Agritech Portal'),

    -- Chilli
    ('chilli', 'K 1', 'கே 1', NULL, 'Kharif / Rabi', 'TNAU chilli variety suitable for rainfed/irrigated tracts', NULL, 'TNAU Agritech Portal'),
    ('chilli', 'CO 1', 'கோ 1', NULL, 'Kharif / Rabi', 'TNAU-released chilli cultivar for dry red/green pods', NULL, 'TNAU Agritech Portal'),
    ('chilli', 'PKM 1', 'பிகேஎம் 1', NULL, 'Irrigated seasons', 'TNAU chilli cultivar suited to irrigated areas', NULL, 'TNAU Agritech Portal'),
    ('chilli', 'CO 4', 'கோ 4', NULL, 'Irrigated seasons', 'TNAU vegetable-type chilli cultivar', NULL, 'TNAU Agritech Portal'),

    -- Groundnut
    ('groundnut', 'TMV 7', 'டிஎம்வி 7', NULL, 'Kharif / Rabi', 'Classic bunch-type TN groundnut variety', NULL, 'TNAU Agritech Portal'),
    ('groundnut', 'TMV 9', 'டிஎம்வி 9', NULL, 'Kharif / Rabi', 'Bunch-type groundnut variety released in Tamil Nadu', NULL, 'Needs TNAU verification'),
    ('groundnut', 'CO 6', 'கோ 6', NULL, 'Kharif / Rabi', 'TNAU high-yielding groundnut cultivar', NULL, 'TNAU Agritech Portal'),
    ('groundnut', 'VRI 8', 'விஆர்ஐ 8', NULL, 'Kharif / Rabi', 'TNAU-released bold-seeded bunch groundnut cultivar', NULL, 'TNAU Agritech Portal'),
    ('groundnut', 'CO 7', 'கோ 7', NULL, 'Kharif / Rabi', 'TNAU groundnut cultivar suited to irrigated/rainfed tracts', NULL, 'TNAU Agritech Portal'),

    -- Maize
    ('maize', 'CoH(M) 6', 'கோஎச்(எம்) 6', NULL, 'Kharif / Rabi', 'TNAU maize hybrid widely grown in Tamil Nadu', NULL, 'TNAU Agritech Portal'),
    ('maize', 'CoH(M) 8', 'கோஎச்(எம்) 8', NULL, 'Kharif / Rabi', 'TNAU high-yielding maize hybrid', NULL, 'TNAU Agritech Portal'),
    ('maize', 'CO 6', 'கோ 6', NULL, 'Kharif / Rabi', 'TNAU maize variety/hybrid reference', NULL, 'Needs TNAU verification'),
    ('maize', 'NK 6240', 'என்கே 6240', NULL, 'Kharif / Rabi', 'Commercial maize hybrid reference (confirm locally with KVK)', NULL, 'Needs TNAU verification'),

    -- Cotton
    ('cotton', 'MCU 5', 'எம்சியூ 5', NULL, 'Irrigated seasons', 'Classic long-staple cotton variety of Tamil Nadu', NULL, 'TNAU Agritech Portal'),
    ('cotton', 'SVPR 2', 'எஸ்விபிஆர் 2', NULL, 'Summer / Irrigated', 'TNAU-released cotton variety suited to summer irrigated tracts', NULL, 'TNAU Agritech Portal'),
    ('cotton', 'Surabi', 'சுரபி', NULL, 'Irrigated seasons', 'CICR-developed long-staple cotton variety', NULL, 'ICAR-CICR'),
    ('cotton', 'RCH 20', 'ஆர்சிஎச் 20', NULL, 'Irrigated seasons', 'Commercial BG II cotton hybrid reference (consult KVK)', NULL, 'Needs TNAU verification'),

    -- Onion
    ('onion', 'CO (On) 5', 'கோ (ஆன்) 5', NULL, 'Kharif / Rabi', 'Popular TNAU aggregatum (small onion/shallot) variety', NULL, 'TNAU Agritech Portal'),
    ('onion', 'PKM 1', 'பிகேஎம் 1', NULL, 'Kharif / Rabi', 'TNAU small onion/shallot variety', NULL, 'Needs TNAU verification'),
    ('onion', 'Bellary Red', 'பெல்லாரி வெங்காயம்', NULL, 'Kharif / Rabi', 'Common local big onion type grown in Tamil Nadu', NULL, 'Needs TNAU verification'),

    -- Tapioca
    ('tapioca', 'H-226', 'எச்-226', NULL, 'Irrigated / Rainfed', 'Widely grown industrial starch hybrid from ICAR-CTCRI', NULL, 'ICAR-CTCRI / TNAU Agritech Portal'),
    ('tapioca', 'CO 2', 'கோ 2', NULL, 'Irrigated / Rainfed', 'TNAU high-yielding tapioca cultivar', NULL, 'TNAU Agritech Portal'),
    ('tapioca', 'CO 3', 'கோ 3', NULL, 'Irrigated / Rainfed', 'TNAU-released tapioca cultivar for TN', NULL, 'TNAU Agritech Portal'),
    ('tapioca', 'Sree Jaya', 'ஸ்ரீ ஜெயா', NULL, 'Irrigated / Rainfed', 'Short-duration culinary tapioca variety from ICAR-CTCRI', NULL, 'ICAR-CTCRI'),

    -- Mango
    ('mango', 'Alphonso', 'அல்போன்சா', NULL, 'Seasonal (summer harvest)', 'Prized aromatic dessert mango cultivar', NULL, 'ICAR-IIHR / Needs TNAU verification'),
    ('mango', 'Banganapalli', 'பங்கனப்பள்ளி', NULL, 'Seasonal (summer harvest)', 'Popular large sweet yellow mango cultivar in South India', NULL, 'TNAU Agritech Portal'),
    ('mango', 'Neelam', 'நீலம்', NULL, 'Seasonal (late harvest)', 'Classic late-season South Indian mango cultivar', NULL, 'TNAU Agritech Portal'),
    ('mango', 'Mallika', 'மல்லிகா', NULL, 'Seasonal (summer harvest)', 'ICAR hybrid (Neelum x Dasheri) known for rich pulp', NULL, 'ICAR-IARI / TNAU Agritech Portal'),
    ('mango', 'Imam Pasand', 'இமாம் பசந்த்', NULL, 'Seasonal (summer harvest)', 'Specialty heritage mango cultivar prized in Tamil Nadu', NULL, 'Needs TNAU verification')
) AS v(slug, variety_name, tamil_name, duration_days_note, season, key_traits, resistance_notes, source)
JOIN public.plants p ON p.slug = v.slug
ON CONFLICT (plant_id, variety_name) DO NOTHING;
