"""
Guardian Map - Application Settings

Loads configuration from environment variables / .env
using pydantic-settings.
"""

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):

    # ============================================================
    # APPLICATION
    # ============================================================

    APP_NAME: str = "Guardian Map API"
    DEBUG: bool = True

    # ============================================================
    # CORS
    # ============================================================
    #
    # Flutter Web may run on different localhost ports
    # such as 3000, 4805, 5000, etc.
    #
    # main.py also uses allow_origin_regex so local development
    # ports are accepted.
    # ============================================================

    ALLOWED_ORIGINS: list[str] = [
        "http://localhost:3000",
        "http://localhost:4805",
        "http://localhost:5000",
        "http://127.0.0.1:3000",
        "http://127.0.0.1:4805",
        "http://127.0.0.1:5000",
    ]

    # ============================================================
    # DATABASE
    # ============================================================

    DATABASE_URL: str = (
        "postgresql+asyncpg://user:password@localhost:5432/guardianmap"
    )

    # ============================================================
    # ML MODEL
    # ============================================================

    SAFETY_MODEL_PATH: str = (
        "data_science/safety_model.pkl"
    )

    # ============================================================
    # TWILIO / SOS
    # ============================================================

    TWILIO_ACCOUNT_SID: str = ""
    TWILIO_AUTH_TOKEN: str = ""
    TWILIO_FROM_NUMBER: str = ""

    # ============================================================
    # JWT
    # ============================================================

    SECRET_KEY: str = "change-me-in-production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60

    # ============================================================
    # DEBUG PARSER
    # ============================================================

    @field_validator("DEBUG", mode="before")
    @classmethod
    def parse_debug_flag(cls, value):
        if isinstance(value, str):
            normalized = value.strip().lower()

            if normalized in {
                "1",
                "true",
                "yes",
                "on",
                "debug",
            }:
                return True

            if normalized in {
                "0",
                "false",
                "no",
                "off",
                "release",
                "production",
                "prod",
            }:
                return False

        return value

    # ============================================================
    # PYDANTIC SETTINGS CONFIG
    # ============================================================

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=True,
        extra="ignore",
    )


# ================================================================
# GLOBAL SETTINGS INSTANCE
# ================================================================

settings = Settings()