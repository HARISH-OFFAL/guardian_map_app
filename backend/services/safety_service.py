"""
Safety Scoring Service – loads ML model & computes risk score for a location.
"""
import joblib
import numpy as np
from config.settings import settings


class SafetyScoringService:
    _model = None  # singleton – loaded once at startup

    @classmethod
    def _load_model(cls):
        if cls._model is None:
            cls._model = joblib.load(settings.SAFETY_MODEL_PATH)
        return cls._model

    async def compute_score(self, lat: float, lng: float, radius_m: int) -> float:
        """
        Computes a 0-100 safety score using Random Forest model.
        Features: crime_density, streetlight_count, hospital_proximity,
                  police_proximity, footfall_index, time_of_day.
        """
        model = self._load_model()

        # TODO: Query PostGIS for feature values around (lat, lng, radius_m)
        features = np.array([[0.0, 0.0, 0.0, 0.0, 0.0, 0.0]])  # placeholder

        raw_score = model.predict_proba(features)[0][1]  # probability of "safe"
        return round(raw_score * 100, 2)
