"""Safety scoring endpoint."""

from datetime import datetime, timezone

from fastapi import APIRouter
from pydantic import BaseModel, Field

from services.safety_service import SafetyScoringService

router = APIRouter()


class SafetyScoreRequest(BaseModel):
    latitude: float = Field(..., ge=-90, le=90)
    longitude: float = Field(..., ge=-180, le=180)
    radius_m: int = Field(500, ge=100, le=5000)


@router.post("/score")
async def score_safety(request: SafetyScoreRequest):
    service = SafetyScoringService()
    score = await service.compute_score(
        request.latitude,
        request.longitude,
        request.radius_m,
    )

    if score >= 80:
        safety_level = "safe"
    elif score >= 60:
        safety_level = "moderate"
    else:
        safety_level = "high_risk"

    return {
        "latitude": request.latitude,
        "longitude": request.longitude,
        "safety_score": score,
        "safety_level": safety_level,
        "factors": {},
        "computed_at": datetime.now(timezone.utc).isoformat(),
    }
