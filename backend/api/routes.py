from fastapi import APIRouter

from api.endpoints import (
    route_api,
    safety_api,
    sos_api,
    ai_safety_api,
)


api_router = APIRouter()


api_router.include_router(
    route_api.router,
    prefix="/routes",
    tags=["Routing"],
)

api_router.include_router(
    safety_api.router,
    prefix="/safety",
    tags=["Safety Scoring"],
)

api_router.include_router(
    sos_api.router,
    prefix="/sos",
    tags=["SOS"],
)

api_router.include_router(
    ai_safety_api.router,
    prefix="/ai",
    tags=["AI Safety"],
)