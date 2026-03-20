from pydantic import BaseModel
from typing import Optional

class SentimentRequest(BaseModel):
    text: str
    child_id: Optional[str] = None
    context: Optional[str] = None

class SentimentResponse(BaseModel):
    original_text: str
    sentiment_score: float
    is_distressed: bool
    ai_recommendation: str

class TapEvent(BaseModel):
    symbol_id: str
    room: str
    hour_of_day: int
    day_of_week: int

class OfflineSyncRequest(BaseModel):
    events: list[TapEvent]

class OfflineSyncResponse(BaseModel):
    status: str
    events_processed: int
    model_updated: bool

class PredictionRequest(BaseModel):
    room: str
    hour_of_day: int
    day_of_week: int

class PredictionResponse(BaseModel):
    predicted_symbols: list[str]
