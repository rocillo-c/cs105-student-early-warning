"""Student risk API (FastAPI).

STATUS: DUMMY MODE. /predict uses a simple hand-written rule so that the app
and the Render deployment can be tested before the real model is trained.
The trained pipeline (backend/model/) replaces dummy_predict() later.
"""
from typing import Literal

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict, Field

app = FastAPI(title="Student Risk API", version="0.1.0")

# Lets the Flutter web build (used for quick testing in Chrome) call the API.
app.add_middleware(
    CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"]
)

DISCLAIMER = "For educational purposes only. Not for real decisions."
YesNo = Literal["yes", "no"]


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


def dummy_predict(student: StudentInput) -> dict:
    """NOT A MODEL. A placeholder rule that returns the agreed JSON shape."""
    at_risk = student.G1 < 10
    return {
        "prediction": "at_risk" if at_risk else "pass",
        "probability_at_risk": 0.75 if at_risk else 0.25,
        "threshold": 0.5,
        "message": (
            "This student may be at risk of failing." if at_risk
            else "This student is likely to pass."
        ),
        "top_factors": [
            {
                "feature": "G1",
                "label": "First period grade",
                "effect": "raises_risk" if at_risk else "lowers_risk",
                "impact": 0.25,
            }
        ],
        "disclaimer": DISCLAIMER,
    }


@app.get("/health")
def health():
    """Light endpoint the app calls first to wake up Render's free server."""
    return {"status": "ok"}


@app.get("/model-info")
def model_info():
    """Data for the About the Model screen. Metrics stay null until we have real ones."""
    return {
        "algorithm": "Dummy rule (no trained model yet)",
        "dataset": "UCI Student Performance (Portuguese course), 649 students",
        "features": StudentInput.model_json_schema()["properties"],
        "test_metrics": None,
        "disclaimer": DISCLAIMER,
    }


@app.post("/predict")
def predict(student: StudentInput):
    return dummy_predict(student)
