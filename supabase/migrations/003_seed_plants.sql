-- ============================================================================
-- LeafLens AI — Phase 2 Migration 003: Seed 15 Priority Tamil Nadu Crops
-- Idempotent via ON CONFLICT (slug) DO NOTHING.
-- ============================================================================

INSERT INTO public.plants (
    slug, english_name, tamil_name, scientific_name, family, category,
    description_en, description_ta, uses, common_aliases, source, verified_status
) VALUES
    (
        'coconut', 'Coconut', 'தென்னை', 'Cocos nucifera', 'Arecaceae', 'Oilseed',
        'Perennial palm widely cultivated across coastal and delta regions of Tamil Nadu.',
        'தமிழ்நாட்டின் கடற்கரை மற்றும் டெல்டா பகுதிகளில் பரவலாக பயிரிடப்படும் பல்லாண்டு மரம்.',
        'Copra, coconut oil, tender coconut, coir fibre, food and culinary uses.',
        ARRAY['coconut', 'coconut palm', 'cocnut', 'thengai', 'thennai', 'தென்னை', 'தேங்காய்', 'cocos nucifera'],
        'TNAU Agritech Portal / ICAR-CPCRI', 'pending'
    ),
    (
        'mango', 'Mango', 'மா', 'Mangifera indica', 'Anacardiaceae', 'Fruit',
        'Major tropical fruit crop of Tamil Nadu prized for fresh fruit and processing.',
        'தமிழ்நாட்டின் முக்கிய வெப்பமண்டலப் பழப்பயிர்.',
        'Fresh fruit, pulp, juice, pickle, dried slices.',
        ARRAY['mango', 'mango tree', 'ma', 'mampazham', 'மா', 'மாம்பழம்', 'mangifera indica'],
        'TNAU Agritech Portal / ICAR-IIHR', 'pending'
    ),
    (
        'paddy', 'Paddy', 'நெல்', 'Oryza sativa', 'Poaceae', 'Cereal',
        'Primary staple cereal crop grown in wetlands and delta systems of Tamil Nadu.',
        'தமிழ்நாட்டின் முதன்மை உணவு தானியப் பயிர்.',
        'Staple rice grain, straw fodder, rice bran oil, husk.',
        ARRAY['paddy', 'rice', 'nel', 'arisi', 'நெல்', 'அரிசி', 'oryza sativa'],
        'TNAU Agritech Portal / IRRI / ICAR-IIRR', 'pending'
    ),
    (
        'banana', 'Banana', 'வாழை', 'Musa spp.', 'Musaceae', 'Fruit',
        'High-value perennial herbaceous fruit crop grown across Tamil Nadu.',
        'தமிழ்நாட்டில் பரவலாக பயிரிடப்படும் முக்கிய பழப்பயிர்.',
        'Table fruit, cooking plantain, leaves, stem, flower, fibre.',
        ARRAY['banana', 'plantain', 'vazhai', 'vazhaipazham', 'வாழை', 'வாழைப்பழம்', 'musa'],
        'TNAU Agritech Portal / ICAR-NRCB', 'pending'
    ),
    (
        'chilli', 'Chilli', 'மிளகாய்', 'Capsicum annuum', 'Solanaceae', 'Spice',
        'Important spice and vegetable crop grown for green and dry red pods.',
        'பச்சை மற்றும் காய்ந்த மிளகாய்க்காக பயிரிடப்படும் முக்கிய மசாலாப் பயிர்.',
        'Culinary spice, green vegetable, chilli powder, oleoresin.',
        ARRAY['chilli', 'chili', 'pepper', 'red chilli', 'green chilli', 'milagai', 'மிளகாய்', 'capsicum annuum'],
        'TNAU Agritech Portal / ICAR-IIHR', 'pending'
    ),
    (
        'tomato', 'Tomato', 'தக்காளி', 'Solanum lycopersicum', 'Solanaceae', 'Vegetable',
        'Widely grown fruit vegetable crop valued for fresh market and processing.',
        'சந்தை மற்றும் உணவு தயாரிப்பில் அதிகம் பயன்படும் காய்கறிப் பயிர்.',
        'Fresh vegetable, puree, sauce, soup, culinary cooking.',
        ARRAY['tomato', 'thakkali', 'தக்காளி', 'solanum lycopersicum', 'lycopersicon esculentum'],
        'TNAU Agritech Portal / ICAR-IIHR', 'pending'
    ),
    (
        'cotton', 'Cotton', 'பருத்தி', 'Gossypium spp.', 'Malvaceae', 'Cash Crop',
        'Major commercial fibre crop cultivated in black and red soils of Tamil Nadu.',
        'தமிழ்நாட்டின் முக்கிய வணிக நார்ப்பயிர்.',
        'Textile fibre, cottonseed oil, livestock feed cake.',
        ARRAY['cotton', 'paruthi', 'பருத்தி', 'gossypium', 'gossypium hirsutum'],
        'TNAU Agritech Portal / ICAR-CICR', 'pending'
    ),
    (
        'groundnut', 'Groundnut', 'நிலக்கடலை', 'Arachis hypogaea', 'Fabaceae', 'Oilseed',
        'Key legume oilseed crop contributing to soil nitrogen enrichment and edible oil.',
        'மண்ணின் நைட்ரஜன் வளத்தை அதிகரிக்கும் முக்கிய எண்ணெய் வித்து பயிர்.',
        'Edible oil, roasted nuts, confectionery, oilcake fodder.',
        ARRAY['groundnut', 'peanut', 'nilakadalai', 'verkadalai', 'நிலக்கடலை', 'வேர்க்கடலை', 'arachis hypogaea'],
        'TNAU Agritech Portal / ICAR-DGR', 'pending'
    ),
    (
        'sugarcane', 'Sugarcane', 'கரும்பு', 'Saccharum officinarum', 'Poaceae', 'Cash Crop',
        'Long-duration commercial grass crop cultivated for sugar and jaggery.',
        'சர்க்கரை மற்றும் வெல்லம் தயாரிப்பிற்குப் பயிரிடப்படும் நீண்ட கால வணிகப் பயிர்.',
        'Sugar, jaggery, juice, bagasse fuel, molasses.',
        ARRAY['sugarcane', 'sugar cane', 'karumbu', 'கரும்பு', 'saccharum officinarum'],
        'TNAU Agritech Portal / ICAR-SBI', 'pending'
    ),
    (
        'brinjal', 'Brinjal', 'கத்திரிக்காய்', 'Solanum melongena', 'Solanaceae', 'Vegetable',
        'Popular year-round vegetable crop adapted to diverse Tamil Nadu regions.',
        'தமிழ்நாட்டின் பல்வேறு பகுதிகளில் ஆண்டு முழுவதும் பயிரிடப்படும் காய்கறிப் பயிர்.',
        'Culinary vegetable, curries, roasted dishes.',
        ARRAY['brinjal', 'eggplant', 'aubergine', 'kathirikkai', 'கத்திரிக்காய்', 'கத்தரி', 'solanum melongena'],
        'TNAU Agritech Portal / ICAR-IIHR', 'pending'
    ),
    (
        'onion', 'Onion', 'வெங்காயம்', 'Allium cepa', 'Amaryllidaceae', 'Vegetable',
        'Essential bulb spice-vegetable crop including small/shallot and big onion types.',
        'சின்ன வெங்காயம் மற்றும் பெரிய வெங்காயம் உள்ளிட்ட முக்கிய சமையல் பயிர்.',
        'Culinary seasoning, salads, pickles, dehydrated onion.',
        ARRAY['onion', 'shallot', 'small onion', 'big onion', 'vengayam', 'வெங்காயம்', 'சின்ன வெங்காயம்', 'allium cepa'],
        'TNAU Agritech Portal / ICAR-DOGR', 'pending'
    ),
    (
        'turmeric', 'Turmeric', 'மஞ்சள்', 'Curcuma longa', 'Zingiberaceae', 'Spice',
        'Rhizomatous spice crop famed across Erode and western Tamil Nadu districts.',
        'ஈரோடு மற்றும் மேற்கு தமிழ்நாட்டில் புகழ்பெற்ற கிழங்கு மசாலாப் பயிர்.',
        'Culinary spice, natural dye, traditional medicine, oleoresin.',
        ARRAY['turmeric', 'manjal', 'மஞ்சள்', 'curcuma longa'],
        'TNAU Agritech Portal / ICAR-IISR', 'pending'
    ),
    (
        'tapioca', 'Tapioca', 'மரவள்ளிக்கிழங்கு', 'Manihot esculenta', 'Euphorbiaceae', 'Tuber',
        'Drought-tolerant tuber crop widely grown for sago and starch industries.',
        'ஜவ்வரிசி மற்றும் மாவுத் தொழிலுக்குப் பயன்படும் வறட்சி தாங்கும் கிழங்குப் பயிர்.',
        'Sago, starch, chips, flour, food tuber.',
        ARRAY['tapioca', 'cassava', 'maravalli', 'maravallikizhangu', 'மரவள்ளி', 'மரவள்ளிக்கிழங்கு', 'manihot esculenta'],
        'TNAU Agritech Portal / ICAR-CTCRI', 'pending'
    ),
    (
        'maize', 'Maize', 'மக்காச்சோளம்', 'Zea mays', 'Poaceae', 'Cereal',
        'Versatile coarse cereal crop used for poultry feed, starch, and food.',
        'கோழித் தீவனம், மாவு மற்றும் உணவிற்குப் பயன்படும் முக்கிய தானியப் பயிர்.',
        'Grain feed, sweet corn, starch, silage fodder.',
        ARRAY['maize', 'corn', 'makkacholam', 'மக்காச்சோளம்', 'zea mays'],
        'TNAU Agritech Portal / ICAR-IIMR', 'pending'
    ),
    (
        'grapes', 'Grapes', 'திராட்சை', 'Vitis vinifera', 'Vitaceae', 'Fruit',
        'Commercial vine fruit crop cultivated in select semi-arid valleys of Tamil Nadu.',
        'தமிழ்நாட்டின் தேர்வு செய்யப்பட்ட பகுதிகளில் பயிரிடப்படும் கொடிப் பழப்பயிர்.',
        'Table grapes, raisins, juice, processing.',
        ARRAY['grapes', 'grape', 'grapevine', 'thiratchai', 'திராட்சை', 'vitis vinifera'],
        'TNAU Agritech Portal / ICAR-NRCG', 'pending'
    )
ON CONFLICT (slug) DO NOTHING;
