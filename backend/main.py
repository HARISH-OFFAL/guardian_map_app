"""
Guardian Map - FastAPI Application Entry Point
"""

from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from api.endpoints import route_api
from api.routes import api_router
from config.settings import settings


# ============================================================
# APPLICATION LIFESPAN
# ============================================================

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Startup / shutdown lifecycle hook."""

    print("🚀 Guardian Map API starting...")

    yield

    print("🛑 Guardian Map API shutting down...")


# ============================================================
# FASTAPI APPLICATION
# ============================================================

app = FastAPI(
    title="Guardian Map API",
    description="AI-powered women's safety navigation backend.",
    version="1.0.0",
    lifespan=lifespan,
)


# ============================================================
# CORS
# ============================================================

app.add_middleware(
    CORSMiddleware,

    # Configured origins from settings.py
    allow_origins=settings.ALLOWED_ORIGINS,

    # Allow Flutter Web / Chrome localhost ports
    allow_origin_regex=r"https?://(localhost|127\.0\.0\.1)(:\d+)?$",

    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ============================================================
# LEGACY ROUTES
# ============================================================
#
# These routes are used by the existing Flutter application:
#
# POST /search-location
# POST /safest-route
# GET  /nearby-markers
#
# Keep these routes working.
# ============================================================

app.include_router(route_api.router)


# ============================================================
# VERSIONED API
# ============================================================
#
# New API architecture:
#
# /api/v1/routes/...
# /api/v1/safety/...
# /api/v1/sos/...
# /api/v1/ai/...
#
# ============================================================

app.include_router(
    api_router,
    prefix="/api/v1",
)


# ============================================================
# ROOT
# ============================================================

@app.get("/", tags=["Health"])
async def root():
    return {
        "success": True,
        "service": "Guardian Map API",
        "version": "1.0.0",
        "status": "running",
    }


# ============================================================
# HEALTH CHECK
# ============================================================

@app.get("/health", tags=["Health"])
async def health_check():
    return {
        "status": "ok",
        "service": "Guardian Map API",
    }