import os
import joblib
import pandas as pd


# Project root
BASE_DIR = os.path.dirname(
    os.path.dirname(
        os.path.dirname(
            os.path.abspath(__file__)
        )
    )
)


# Trained Data Science model
MODEL_PATH = os.path.join(
    BASE_DIR,
    "data_science",
    "safety_model.pkl"
)

print("Loading AI safety model...")

model = joblib.load(MODEL_PATH)

# Keep prediction single-threaded in restricted Windows environments.
try:
    model.set_params(model__n_jobs=1)
except Exception:
    pass

print("AI safety model loaded successfully.")


def predict_safety(data: dict):

    input_data = pd.DataFrame([data])

    prediction = model.predict(input_data)[0]

    # Keep prediction between 0 and 100
    prediction = max(
        0,
        min(100, prediction)
    )

    prediction = round(
        float(prediction),
        2
    )

    # Risk classification
    if prediction >= 80:
        risk_level = "LOW"

    elif prediction >= 60:
        risk_level = "MEDIUM"

    else:
        risk_level = "HIGH"

    return {
        "predicted_safety_score": prediction,
        "risk_level": risk_level
    }
