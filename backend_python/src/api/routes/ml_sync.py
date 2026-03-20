from fastapi import APIRouter, Depends
from src.models.schemas import OfflineSyncRequest, OfflineSyncResponse
from src.core.auth import get_current_user_id
from src.ml.pattern_model import PatternPredictor

router = APIRouter()

@router.post("/sync", response_model=OfflineSyncResponse)
async def sync_offline_data(
    request: OfflineSyncRequest,
    user_id: str = "demo_user",
):
    """
    Receives batched offline interactions from the mobile app when it comes online.
    Trains the Scikit-Learn pattern model dynamically on this data.
    """
    if not request.events:
        return OfflineSyncResponse(
            status="success", 
            events_processed=0, 
            model_updated=False
        )
        
    predictor = PatternPredictor(user_id)
    success = predictor.train(request.events)
    
    return OfflineSyncResponse(
        status="success" if success else "error",
        events_processed=len(request.events),
        model_updated=success
    )
