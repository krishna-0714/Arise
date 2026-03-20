import sys
import datetime
sys.path.append("backend_python")

print("Loading Sentiment...")
from src.api.routes.ai_analysis import get_sentiment_pipeline
pipeline = get_sentiment_pipeline()
res = pipeline("I am very sad and need help")
print("SENTIMENT RESULT:", res)

print("Loading Scikit-Learn Trainer...")
from src.ml.pattern_model import PatternPredictor
from src.models.schemas import TapEvent

events = [TapEvent(symbol_id="apple", room="Kitchen", hour_of_day=12, day_of_week=3, timestamp=datetime.datetime.now())]
predictor = PatternPredictor("test_script_user")
predictor.train(events)
predictions = predictor.predict("Kitchen", 12, 3)
print("PREDICTIONS:", predictions)
