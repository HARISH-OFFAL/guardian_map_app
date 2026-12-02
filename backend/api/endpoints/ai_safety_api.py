"""AI safety prediction endpoint."""

from fastapi import APIRouter
from pydantic import BaseModel, Field

from services.ai_predictor import predict_safety

router = APIRouter()


class AIPredictionRequest(BaseModel):
    fclass: str = Field(...)
    maxspeed: float = Field(0)
    light_count: float = Field(0)
    police_distance: float = Field(0)
    hospital_distance: float = Field(0)
    busstop_distance: float = Field(0)
    shop_distance: float = Field(0)
    restaurant_distance: float = Field(0)
    crime_score: float = Field(0)
    crime_distance: float = Field(0)


@router.post("/ai/predict")
async def ai_predict(request: AIPredictionRequest):
    prediction = predict_safety(request.model_dump())
    return {
        "success": True,
        **prediction,
    }
