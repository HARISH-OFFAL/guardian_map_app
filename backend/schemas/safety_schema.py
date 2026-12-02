"""
Pydantic Schemas for Safety Scoring API.
These are ONLY for HTTP request/response serialisation.
ORM models live in backend/models/.
"""
from pydantic import BaseModel, Field, field_validator


class SafetyScoreRequest(BaseModel):
    latitude:  float = Field(..., ge=-90,  le=90,  description="WGS84 latitude")
    longitude: float = Field(..., ge=-180, le=180, description="WGS84 longitude")
    radius_m:  int   = Field(500, ge=100, le=5000, description="Search radius in metres")

    @field_validator("latitude")
    @classmethod
    def validate_tamil_nadu_bounds(cls, v):
        if not (8.0 <= v <= 13.6):
            raise ValueError("Latitude must be within Tamil Nadu bounds (8.0 – 13.6°N)")
        return v


class SafetyScoreResponse(BaseModel):
    latitude:      float
    longitude:     float
    safety_score:  float  = Field(..., ge=0, le=100)
    safety_level:  str    # e.g. "safe", "moderate"
    factors:       dict   # breakdown: crime_risk, streetlight_index, etc.
    computed_at:   str
