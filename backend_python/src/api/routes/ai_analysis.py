from fastapi import APIRouter, Depends
from src.models.schemas import SentimentRequest, SentimentResponse
from src.core.auth import get_current_user_id

# Lazy import for heavy ML dependencies
ml_pipeline = None

def get_sentiment_pipeline():
    global ml_pipeline
    if ml_pipeline is None:
        from transformers import pipeline
        # Use a lightweight, robust sentiment model
        ml_pipeline = pipeline("sentiment-analysis", model="distilbert-base-uncased-finetuned-sst-2-english")
    return ml_pipeline

router = APIRouter()

@router.post("/analyze-sentiment", response_model=SentimentResponse)
async def analyze_sentiment(
    request: SentimentRequest,
    _user_id: str = Depends(get_current_user_id),
):
    """
    Analyzes the text from the child for signs of distress using a pre-trained HuggingFace Transformer.
    Returns a structured classification of their emotional state.
    """
    classifier = get_sentiment_pipeline()
    
    # Run inference
    result = classifier(request.text)[0]
    label = result['label']
    confidence = result['score']
    
    # Map model output to internal distress score (-1.0 to 1.0)
    score = -confidence if label == 'NEGATIVE' else confidence
    is_distressed = score < -0.4
    
    if score < -0.8:
        recommendation = "High distress detected. Immediate caregiver attention recommended. Suggest sensory safe-room."
    elif score < -0.4:
        recommendation = "Mild frustration detected. Monitor closely. Suggesting a break or calming activity."
    elif score > 0.5:
        recommendation = "Positive emotion detected. Positive reinforcement recommended."
    else:
        recommendation = "Neutral or calm state. Normal routine can continue."

    return SentimentResponse(
        original_text=request.text,
        sentiment_score=score,
        is_distressed=is_distressed,
        ai_recommendation=recommendation
    )
