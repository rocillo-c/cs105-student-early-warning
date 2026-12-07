"""Student risk API (FastAPI).

Loads the pipeline trained in notebooks/student_risk.ipynb and uses it to
estimate whether a student is at risk of failing.
"""
import json
import logging
from pathlib import Path
from typing import Literal

import joblib
import pandas as pd
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict, Field

app = FastAPI(title="Student Risk API", version="1.0.0")

# Lets the Flutter web build (used for quick testing in Chrome) call the API.
app.add_middleware(
    CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"]
)

DISCLAIMER = "For educational purposes only. Not for real decisions."
YesNo = Literal["yes", "no"]

# Plain-language names for the explanation shown in the app.
LABELS = {
    "G1": "First period grade",
    "failures": "Past class failures",
    "age": "Age",
    "studytime": "Weekly study time",
    "traveltime": "Travel time to school",
    "goout": "Going out with friends",
    "Medu": "Mother's education",
    "Fedu": "Father's education",
    "higher": "Plans for higher education",
    "schoolsup": "Extra support from school",
    "famsup": "Study support from family",
    "paid": "Extra paid classes",
    "activities": "Extracurricular activities",
    "internet": "Internet at home",
}

# Load the model once at startup, so each prediction is fast.
MODEL_DIR = Path(__file__).parent / "model"
try:
    MODEL = joblib.load(MODEL_DIR / "model_pipeline.joblib")
    INFO = json.loads((MODEL_DIR / "model_metadata.json").read_text(encoding="utf-8"))
except Exception:
    # Keep the API running so the app gets a clear message instead of no reply.
    logging.exception("The model could not be loaded")
    MODEL, INFO = None, None


def whole_number(low: int, high: int):
    """A required whole number from low to high. strict=True rejects text like "9"."""
    return Field(ge=low, le=high, strict=True)


class StudentInput(BaseModel):
    """The 14 inputs in our API contract. FastAPI validates them for us."""

    model_config = ConfigDict(extra="forbid")  # reject unknown fields, e.g. G2 or G3

    G1: int = whole_number(0, 20)
    failures: int = whole_number(0, 3)
    age: int = whole_number(15, 22)
    studytime: int = whole_number(1, 4)
    traveltime: int = whole_number(1, 4)
    goout: int = whole_number(1, 5)
    Medu: int = whole_number(0, 4)
    Fedu: int = whole_number(0, 4)
    higher: YesNo
    schoolsup: YesNo
    famsup: YesNo
    paid: YesNo
    activities: YesNo
    internet: YesNo


def error_response(status: int, code: str, message: str, fields: dict | None = None):
    """Every error has the same shape, so the app can always display it."""
    body = {"code": code, "message": message, "fields": fields or {}}
    return JSONResponse(status_code=status, content={"error": body})


def friendly_message(error: dict) -> str:
    """Turn one technical validation error into plain language."""
    name = error["loc"][-1]
    if error["type"] == "missing":
        return "This field is required."
    if error["type"] == "extra_forbidden":
        return "This field is not used by the model."
    if error["type"] == "literal_error":
        return "Must be yes or no."
    rules = StudentInput.model_json_schema()["properties"].get(name, {})
    if "minimum" in rules:
        return f"Must be a whole number from {rules['minimum']} to {rules['maximum']}."
    return "Invalid value."


@app.exception_handler(RequestValidationError)
async def handle_invalid_input(request: Request, exc: RequestValidationError):
    # loc is ("body", "<field>") for field errors. Other shapes mean a broken request.
    fields = {
        str(e["loc"][1]): friendly_message(e)
        for e in exc.errors()
        if len(e["loc"]) == 2 and isinstance(e["loc"][1], str)
    }
    message = (
        "Please check the highlighted fields." if fields
        else "The request could not be read."
    )
    return error_response(422, "invalid_input", message, fields)


@app.exception_handler(Exception)
async def handle_unexpected_error(request: Request, exc: Exception):
    # The details go to the server log only. Users never see a stack trace.
    return error_response(500, "server_error", "Something went wrong. Please try again.")


def make_prediction(student: dict) -> dict:
    """Predict the risk and find the answers that changed it the most."""
    features = list(INFO["features"])  # same columns, in the same order, as in training
    typical = INFO["typical_values"]

    # Row 0 is the real student. In each other row, one answer is replaced by a typical
    # one. The change in probability shows how much that answer matters (notebook 6.6).
    rows = [student] + [{**student, name: typical[name]} for name in features]
    probabilities = MODEL.predict_proba(pd.DataFrame(rows)[features])[:, 1]
    risk = float(probabilities[0])
    effects = {name: risk - float(p) for name, p in zip(features, probabilities[1:])}

    # Keep the three largest effects, ignoring changes under 1 percentage point.
    top = sorted(effects, key=lambda name: abs(effects[name]), reverse=True)[:3]
    top_factors = [
        {
            "feature": name,
            "label": LABELS[name],
            "effect": "raises_risk" if effects[name] > 0 else "lowers_risk",
            "impact": round(abs(effects[name]), 3),
        }
        for name in top
        if abs(effects[name]) >= 0.01
    ]

    at_risk = risk >= INFO["threshold"]
    return {
        "prediction": "at_risk" if at_risk else "pass",
        "probability_at_risk": round(risk, 3),
        "threshold": INFO["threshold"],
        # The alert level is low on purpose, so an alert does not mean "will fail".
        "message": (
            "This student may be at risk and could need a check-in." if at_risk
            else "This student is likely to pass, based on these answers."
        ),
        "top_factors": top_factors,
        "disclaimer": DISCLAIMER,
    }


def model_unavailable():
    return error_response(
        503, "model_unavailable", "The prediction service is not ready. Please try again later."
    )


@app.get("/health")
def health():
    """Light endpoint the app calls first to wake up Render's free server."""
    return {"status": "ok"}


@app.get("/model-info")
def model_info():
    """Data for the About the Model screen, saved by the notebook."""
    if MODEL is None:
        return model_unavailable()
    return {**INFO, "disclaimer": DISCLAIMER}


@app.post("/predict")
def predict(student: StudentInput):
    if MODEL is None:
        return model_unavailable()
    return make_prediction(student.model_dump())
