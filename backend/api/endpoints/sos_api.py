"""SOS trigger endpoint."""

from typing import Annotated

from fastapi import APIRouter
from pydantic import BaseModel, Field

from services.sos_service import SOSService

router = APIRouter()


class SOSRequest(BaseModel):
    user_id: str = Field(default="anonymous")
    latitude: float = Field(..., ge=-90, le=90)
    longitude: float = Field(..., ge=-180, le=180)
    contacts: list[str] = Field(default_factory=list)


@router.post("/trigger")
async def trigger_sos(request: SOSRequest):
    service = SOSService()
    nearest_help = await service.get_nearest_help(
        request.latitude,
        request.longitude,
    )

    response = {
        "status": "ok",
        "nearest_help": nearest_help,
    }

    if request.contacts:
        alert_result = await service.send_sos(
            request.user_id,
            (request.latitude, request.longitude),
            request.contacts,
        )
        response.update(alert_result)
    else:
        response["alerts"] = []

    return response
