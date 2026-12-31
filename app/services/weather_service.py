"""
LeafLens AI — Tamil Nadu District Weather Service (Open-Meteo, Free, No API Key)
Covers all 38 Tamil Nadu districts with 30-minute in-memory TTL caching.
Provides current weather, 3-day forecast, Tamil/English WMO condition labels,
and a safe, non-chemical fungal disease-risk hint.
"""
from datetime import datetime, timezone
import logging
import time
from typing import Any, Dict, List, Optional, Tuple

import httpx

logger = logging.getLogger("LeafLensWeather")

CACHE_TTL_SECONDS = 30 * 60
OPEN_METEO_FORECAST_URL = "https://api.open-meteo.com/v1/forecast"


class UnknownDistrictError(KeyError):
    """Raised when a requested district slug is not in the 38 TN districts list."""


class WeatherUnavailableError(RuntimeError):
    """Raised when Open-Meteo fails or times out."""


# All 38 Tamil Nadu districts with district headquarters coordinates
TN_DISTRICTS: List[Dict[str, Any]] = [
    {"slug": "ariyalur", "name_en": "Ariyalur", "name_ta": "அரியலூர்", "lat": 11.1401, "lon": 79.0786},
    {"slug": "chengalpattu", "name_en": "Chengalpattu", "name_ta": "செங்கல்பட்டு", "lat": 12.6921, "lon": 79.9765},
    {"slug": "chennai", "name_en": "Chennai", "name_ta": "சென்னை", "lat": 13.0827, "lon": 80.2707},
    {"slug": "coimbatore", "name_en": "Coimbatore", "name_ta": "கோயம்புத்தூர்", "lat": 11.0168, "lon": 76.9558},
    {"slug": "cuddalore", "name_en": "Cuddalore", "name_ta": "கடலூர்", "lat": 11.7480, "lon": 79.7714},
    {"slug": "dharmapuri", "name_en": "Dharmapuri", "name_ta": "தர்மபுரி", "lat": 12.1211, "lon": 78.1582},
    {"slug": "dindigul", "name_en": "Dindigul", "name_ta": "திண்டுக்கல்", "lat": 10.3673, "lon": 77.9803},
    {"slug": "erode", "name_en": "Erode", "name_ta": "ஈரோடு", "lat": 11.3410, "lon": 77.7172},
    {"slug": "kallakurichi", "name_en": "Kallakurichi", "name_ta": "கள்ளக்குறிச்சி", "lat": 11.7384, "lon": 78.9639},
    {"slug": "kanchipuram", "name_en": "Kanchipuram", "name_ta": "காஞ்சிபுரம்", "lat": 12.8342, "lon": 79.7036},
    {"slug": "kanyakumari", "name_en": "Kanyakumari", "name_ta": "கன்னியாகுமரி", "lat": 8.0883, "lon": 77.5385},
    {"slug": "karur", "name_en": "Karur", "name_ta": "கரூர்", "lat": 10.9601, "lon": 78.0766},
    {"slug": "krishnagiri", "name_en": "Krishnagiri", "name_ta": "கிருஷ்ணகிரி", "lat": 12.5186, "lon": 78.2137},
    {"slug": "madurai", "name_en": "Madurai", "name_ta": "மதுரை", "lat": 9.9252, "lon": 78.1198},
    {"slug": "mayiladuthurai", "name_en": "Mayiladuthurai", "name_ta": "மயிலாடுதுறை", "lat": 11.1018, "lon": 79.6520},
    {"slug": "nagapattinam", "name_en": "Nagapattinam", "name_ta": "நாகப்பட்டினம்", "lat": 10.7672, "lon": 79.8449},
    {"slug": "namakkal", "name_en": "Namakkal", "name_ta": "நாமக்கல்", "lat": 11.2189, "lon": 78.1677},
    {"slug": "nilgiris", "name_en": "Nilgiris", "name_ta": "நீலகிரி", "lat": 11.4102, "lon": 76.6950},
    {"slug": "perambalur", "name_en": "Perambalur", "name_ta": "பெரம்பலூர்", "lat": 11.2342, "lon": 78.8820},
    {"slug": "pudukkottai", "name_en": "Pudukkottai", "name_ta": "புதுக்கோட்டை", "lat": 10.3833, "lon": 78.8001},
    {"slug": "ramanathapuram", "name_en": "Ramanathapuram", "name_ta": "ராமநாதபுரம்", "lat": 9.3639, "lon": 78.8395},
    {"slug": "ranipet", "name_en": "Ranipet", "name_ta": "ராணிப்பேட்டை", "lat": 12.9275, "lon": 79.3330},
    {"slug": "salem", "name_en": "Salem", "name_ta": "சேலம்", "lat": 11.6643, "lon": 78.1460},
    {"slug": "sivaganga", "name_en": "Sivaganga", "name_ta": "சிவகங்கை", "lat": 9.8433, "lon": 78.4809},
    {"slug": "tenkasi", "name_en": "Tenkasi", "name_ta": "தென்காசி", "lat": 8.9594, "lon": 77.3161},
    {"slug": "thanjavur", "name_en": "Thanjavur", "name_ta": "தஞ்சாவூர்", "lat": 10.7870, "lon": 79.1378},
    {"slug": "theni", "name_en": "Theni", "name_ta": "தேனி", "lat": 10.0104, "lon": 77.4768},
    {"slug": "thoothukudi", "name_en": "Thoothukudi", "name_ta": "தூத்துக்குடி", "lat": 8.7642, "lon": 78.1348},
    {"slug": "tiruchirappalli", "name_en": "Tiruchirappalli", "name_ta": "திருச்சிராப்பள்ளி", "lat": 10.7905, "lon": 78.7047},
    {"slug": "tirunelveli", "name_en": "Tirunelveli", "name_ta": "திருநெல்வேலி", "lat": 8.7139, "lon": 77.7567},
    {"slug": "tirupathur", "name_en": "Tirupathur", "name_ta": "திருப்பத்தூர்", "lat": 12.4950, "lon": 78.5678},
    {"slug": "tiruppur", "name_en": "Tiruppur", "name_ta": "திருப்பூர்", "lat": 11.1085, "lon": 77.3411},
    {"slug": "tiruvallur", "name_en": "Tiruvallur", "name_ta": "திருவள்ளூர்", "lat": 13.1430, "lon": 79.9089},
    {"slug": "tiruvannamalai", "name_en": "Tiruvannamalai", "name_ta": "திருவண்ணாமலை", "lat": 12.2253, "lon": 79.0747},
    {"slug": "tiruvarur", "name_en": "Tiruvarur", "name_ta": "திருவாரூர்", "lat": 10.7726, "lon": 79.6368},
    {"slug": "vellore", "name_en": "Vellore", "name_ta": "வேலூர்", "lat": 12.9165, "lon": 79.1325},
    {"slug": "viluppuram", "name_en": "Viluppuram", "name_ta": "விழுப்புரம்", "lat": 11.9401, "lon": 79.4861},
    {"slug": "virudhunagar", "name_en": "Virudhunagar", "name_ta": "விருதுநகர்", "lat": 9.5680, "lon": 77.9624},
]

_DISTRICTS_BY_SLUG: Dict[str, Dict[str, Any]] = {d["slug"]: d for d in TN_DISTRICTS}

# Common aliases and spelling variations mapped to canonical district slugs
DISTRICT_ALIASES: Dict[str, str] = {
    "madras": "chennai",
    "trichy": "tiruchirappalli",
    "tiruchi": "tiruchirappalli",
    "trichinopoly": "tiruchirappalli",
    "திருச்சி": "tiruchirappalli",
    "kovai": "coimbatore",
    "coimbatoor": "coimbatore",
    "கோவை": "coimbatore",
    "tanjore": "thanjavur",
    "tuticorin": "thoothukudi",
    "thoothukkudi": "thoothukudi",
    "ooty": "nilgiris",
    "udhagamandalam": "nilgiris",
    "nilgiri": "nilgiris",
    "villupuram": "viluppuram",
    "kancheepuram": "kanchipuram",
    "tirupattur": "tirupathur",
    "ramnad": "ramanathapuram",
    "dindugal": "dindigul",
    "tiruvallore": "tiruvallur",
    "nagercoil": "kanyakumari",
    "kanniyakumari": "kanyakumari",
    "sivagangai": "sivaganga",
    "thiruvarur": "tiruvarur",
    "thiruvannamalai": "tiruvannamalai",
    "thirunelveli": "tirunelveli",
    "tirupur": "tiruppur",
    "virudunagar": "virudhunagar",
    "kumbakonam": "thanjavur",
}


def resolve_district_slug(raw_text: Optional[str]) -> Optional[str]:
    """
    Resolves a Tamil Nadu district slug from an exact slug, alias, spelling variation,
    or free-text message (English or Tamil). Longest match wins.
    """
    low = (raw_text or "").strip().lower()
    if not low:
        return None

    # 1. Exact slug or alias
    if low in _DISTRICTS_BY_SLUG:
        return low
    if low in DISTRICT_ALIASES:
        return DISTRICT_ALIASES[low]

    # 2. Substring match across canonical names, slugs, and aliases (longest first)
    candidates: List[Tuple[int, str]] = []
    for d in TN_DISTRICTS:
        slug = d["slug"]
        for term in (slug, d["name_en"].lower(), d["name_ta"].lower()):
            if term and term in low:
                candidates.append((len(term), slug))
    for alias, slug in DISTRICT_ALIASES.items():
        if alias and alias in low:
            candidates.append((len(alias), slug))

    if not candidates:
        return None
    candidates.sort(key=lambda item: item[0], reverse=True)
    return candidates[0][1]


def validate_weather_payload(payload: Any) -> bool:
    """Validates that a weather payload has required structure and numeric fields."""
    if not isinstance(payload, dict):
        return False
    district = payload.get("district")
    current = payload.get("current")
    if not isinstance(district, dict) or not isinstance(current, dict):
        return False
    if not district.get("slug") and not district.get("name_en"):
        return False
    temp = current.get("temp_c")
    hum = current.get("humidity_pct")
    if temp is None or hum is None:
        return False
    try:
        float(temp)
        float(hum)
    except (TypeError, ValueError):
        return False
    return True

# In-memory cache: {(slug, lang): (expires_at_monotonic, payload_dict)}
_WEATHER_CACHE: Dict[Tuple[str, str], Tuple[float, Dict[str, Any]]] = {}


def clear_weather_cache() -> None:
    """Clears the in-memory weather cache (useful for unit tests)."""
    _WEATHER_CACHE.clear()


def list_districts() -> List[Dict[str, str]]:
    return [
        {"slug": d["slug"], "name_en": d["name_en"], "name_ta": d["name_ta"]}
        for d in TN_DISTRICTS
    ]


def map_weather_code(code: Optional[int]) -> Tuple[str, str]:
    """Maps WMO weather codes to (English, Tamil) condition text."""
    c = int(code) if code is not None else -1
    if c == 0:
        return "Clear Sky", "தெளிவான வானம்"
    if c in (1, 2, 3):
        return "Partly Cloudy", "பகுதி மேகமூட்டம்"
    if c in (45, 48):
        return "Foggy", "பனிமூட்டம்"
    if c in (51, 53, 55, 56, 57):
        return "Drizzle", "தூறல்"
    if c in (61, 63, 65, 66, 67):
        return "Rain", "மழை"
    if c in (71, 73, 75, 77):
        return "Snow", "பனிப்பொழிவு"
    if c in (80, 81, 82):
        return "Rain Showers", "மழைத் தூறல்"
    if c in (95, 96, 99):
        return "Thunderstorm", "இடியுடன் கூடிய மழை"
    return "Variable Weather", "மாறுபடும் வானிலை"


def compute_disease_risk_hint(
    humidity_pct: Optional[float],
    rain_probability_pct: Optional[float],
    rain_sum_mm: Optional[float],
) -> Dict[str, Any]:
    """Computes a safe, non-chemical fungal disease-risk hint from humidity and rain."""
    hum = float(humidity_pct or 0)
    rain_prob = float(rain_probability_pct or 0)
    rain_sum = float(rain_sum_mm or 0)
    crops = ["Paddy", "Tomato", "Banana", "Chilli"]

    if hum >= 80 and (rain_prob >= 60 or rain_sum >= 5):
        return {
            "level": "high",
            "text_en": (
                "High humidity and rain — fungal disease risk is high for Paddy, Tomato, Banana, Chilli. "
                "Inspect leaves and keep field drainage clear."
            ),
            "text_ta": (
                "அதிக ஈரப்பதம் மற்றும் மழை — நெல், தக்காளி, வாழை, மிளகாய் ஆகியவற்றில் பூஞ்சை நோய் அபாயம் அதிகம். "
                "இலைகளைச் சரிபார்த்து வடிகால் வசதியைச் சீராக வைக்கவும்."
            ),
            "crops": crops,
        }

    if hum >= 70 and rain_prob >= 40:
        return {
            "level": "medium",
            "text_en": (
                "Moderate humidity and rain chance — watch closely for early leaf spots and keep airflow open."
            ),
            "text_ta": (
                "மிதமான ஈரப்பதம் மற்றும் மழை வாய்ப்பு — இலைப் புள்ளிகளைக் கவனமாகக் கண்காணித்து காற்றோட்டத்தை உறுதி செய்யவும்."
            ),
            "crops": crops,
        }

    return {
        "level": "low",
        "text_en": "Weather conditions are relatively dry — fungal risk is low. Maintain regular watering at soil base.",
        "text_ta": "வானிலை ஒப்பீட்டளவில் வறண்டு உள்ளது — பூஞ்சை நோய் அபாயம் குறைவு. வேர் பகுதியில் வழக்கமான நீர்ப்பாசனம் செய்யவும்.",
        "crops": [],
    }


def get_weather(district_slug: str, lang: str = "en") -> Dict[str, Any]:
    slug = (district_slug or "").strip().lower()
    norm_lang = "ta" if str(lang).lower().startswith("ta") else "en"

    district = _DISTRICTS_BY_SLUG.get(slug)
    if not district:
        raise UnknownDistrictError(f"Unknown Tamil Nadu district: {slug}")

    cache_key = (slug, norm_lang)
    now_mono = time.monotonic()
    cached = _WEATHER_CACHE.get(cache_key)
    if cached and cached[0] > now_mono:
        return cached[1]

    params = {
        "latitude": district["lat"],
        "longitude": district["lon"],
        "current": (
            "temperature_2m,relative_humidity_2m,apparent_temperature,"
            "precipitation_probability,weather_code,wind_speed_10m"
        ),
        "daily": (
            "temperature_2m_max,temperature_2m_min,"
            "precipitation_probability_max,precipitation_sum,weather_code"
        ),
        "timezone": "Asia/Kolkata",
        "forecast_days": 3,
    }

    try:
        resp = httpx.get(OPEN_METEO_FORECAST_URL, params=params, timeout=15.0)
        resp.raise_for_status()
        data = resp.json()
    except Exception as exc:
        logger.warning(f"Open-Meteo fetch failed for '{slug}' ({type(exc).__name__}): {exc}")
        if cached is not None:
            logger.info(f"Returning stale cached weather for '{slug}' ({norm_lang}) after fetch failure")
            return cached[1]
        raise WeatherUnavailableError("Weather service is temporarily unavailable. Please try again.") from exc

    cur = data.get("current") or {}
    cur_code = cur.get("weather_code")
    cond_en, cond_ta = map_weather_code(cur_code)

    daily_raw = data.get("daily") or {}
    dates = daily_raw.get("time") or []
    tmax_list = daily_raw.get("temperature_2m_max") or []
    tmin_list = daily_raw.get("temperature_2m_min") or []
    rain_prob_list = daily_raw.get("precipitation_probability_max") or []
    rain_sum_list = daily_raw.get("precipitation_sum") or []
    code_list = daily_raw.get("weather_code") or []

    daily: List[Dict[str, Any]] = []
    for i in range(min(3, len(dates))):
        d_en, d_ta = map_weather_code(code_list[i] if i < len(code_list) else None)
        daily.append({
            "date": dates[i],
            "tmax_c": tmax_list[i] if i < len(tmax_list) else None,
            "tmin_c": tmin_list[i] if i < len(tmin_list) else None,
            "rain_probability_pct": rain_prob_list[i] if i < len(rain_prob_list) else None,
            "rain_sum_mm": rain_sum_list[i] if i < len(rain_sum_list) else None,
            "condition_en": d_en,
            "condition_ta": d_ta,
        })

    today_rain_sum = daily[0]["rain_sum_mm"] if daily else 0
    risk_hint = compute_disease_risk_hint(
        humidity_pct=cur.get("relative_humidity_2m"),
        rain_probability_pct=cur.get("precipitation_probability"),
        rain_sum_mm=today_rain_sum,
    )

    payload: Dict[str, Any] = {
        "district": {
            "slug": district["slug"],
            "name_en": district["name_en"],
            "name_ta": district["name_ta"],
        },
        "current": {
            "temp_c": cur.get("temperature_2m"),
            "feels_like_c": cur.get("apparent_temperature"),
            "humidity_pct": cur.get("relative_humidity_2m"),
            "rain_probability_pct": cur.get("precipitation_probability"),
            "wind_kmh": cur.get("wind_speed_10m"),
            "condition_en": cond_en,
            "condition_ta": cond_ta,
            "weather_code": cur_code,
        },
        "daily": daily,
        "disease_risk_hint": risk_hint,
        "updated_at": datetime.now(timezone.utc).isoformat(),
        "source": "Open-Meteo",
    }

    _WEATHER_CACHE[cache_key] = (now_mono + CACHE_TTL_SECONDS, payload)
    return payload
