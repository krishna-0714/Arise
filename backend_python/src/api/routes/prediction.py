from fastapi import APIRouter, Depends
from src.models.schemas import PredictionRequest, PredictionResponse
from src.core.auth import get_current_user_id
from src.ml.pattern_model import PatternPredictor

router = APIRouter()

@router.post("/predict_symbols", response_model=PredictionResponse)
async def predict_symbols(
    request: PredictionRequest,
    user_id: str = "demo_user",
):
    """
    Predicts the child's likely next symbols based on time of day and room context.
    """
    predictor = PatternPredictor(user_id)
    
    # Get top 4 predictions based on context
    predictions = predictor.predict(
        room=request.room,
        hour=request.hour_of_day,
        day=request.day_of_week,
        top_k=4
    )
    
    return PredictionResponse(predicted_symbols=predictions)
