"""
Guardian Map – Core Enums shared across all layers.
Import from here, never redefine inline.
"""
from enum import Enum


class SafetyLevel(str, Enum):
    VERY_SAFE   = "very_safe"    # score 80-100
    SAFE        = "safe"         # score 60-79
    MODERATE    = "moderate"     # score 40-59
    UNSAFE      = "unsafe"       # score 20-39
    VERY_UNSAFE = "very_unsafe"  # score 0-19

    @classmethod
    def from_score(cls, score: float) -> "SafetyLevel":
        if score >= 80: return cls.VERY_SAFE
        if score >= 60: return cls.SAFE
        if score >= 40: return cls.MODERATE
        if score >= 20: return cls.UNSAFE
        return cls.VERY_UNSAFE


class RouteMode(str, Enum):
    WALK    = "walk"
    TRANSIT = "transit"
    DRIVE   = "drive"


class POICategory(str, Enum):
    HOSPITAL      = "hospital"
    POLICE        = "police"
    BUS_STOP      = "bus_stop"
    ATM           = "atm"
    SCHOOL        = "school"
    SHOP          = "shop"
    RESTAURANT    = "restaurant"
    STREETLIGHT   = "streetlight"
