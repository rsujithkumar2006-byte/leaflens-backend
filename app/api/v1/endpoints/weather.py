"""
LeafLens AI — Tamil Nadu District Weather API Endpoints
"""
from fastapi import APIRouter, HTTPException, Query, status
from app.services.weather_service import (
    UnknownDistrictError,
    WeatherUnavailableError,
    get_weather,
    list_districts,
)

router = APIRouter()


@router.get("/districts", summary="List All 38 Tamil Nadu Districts")
async def get_districts():
    return {"districts": list_districts()}


@router.get("", summary="Get Current Weather & 3-Day Forecast for a TN District")
async def get_district_weather(
    district: str = Query(..., description="District slug, e.g. 'chennai', 'coimbatore', 'madurai'"),
    lang: str = Query(default="en", description="Language code: 'en' or 'ta'"),
):
    try:
        return get_weather(district_slug=district, lang=lang)
    except UnknownDistrictError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc))
    except WeatherUnavailableError as exc:
        raise HTTPException(status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail=str(exc))
