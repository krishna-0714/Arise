import os
import joblib
import numpy as np
from sklearn.ensemble import RandomForestClassifier
from sklearn.preprocessing import LabelEncoder
from typing import List, Tuple
from src.models.schemas import TapEvent

MODEL_DIR = "models_cache"
os.makedirs(MODEL_DIR, exist_ok=True)

class PatternPredictor:
    def __init__(self, user_id: str):
        self.user_id = user_id
        self.model_path = os.path.join(MODEL_DIR, f"{user_id}_rf.joblib")
        self.encoder_path = os.path.join(MODEL_DIR, f"{user_id}_enc.joblib")
        
        self.model = RandomForestClassifier(n_estimators=50, max_depth=10, random_state=42)
        self.room_encoder = LabelEncoder()
        
        self.is_trained = False
        self._load_if_exists()

    def _load_if_exists(self):
        if os.path.exists(self.model_path) and os.path.exists(self.encoder_path):
            try:
                self.model = joblib.load(self.model_path)
                self.room_encoder = joblib.load(self.encoder_path)
                self.is_trained = True
            except Exception as e:
                print(f"Failed to load model for {self.user_id}: {e}")

    def _save(self):
        joblib.dump(self.model, self.model_path)
        joblib.dump(self.room_encoder, self.encoder_path)

    def train(self, events: List[TapEvent]) -> bool:
        if not events:
            return False
            
        # Extract features (hour, day, room_encoded) and labels (symbol_id)
        X = []
        y = []
        rooms = [e.room for e in events]
        
        # Fit or update encoder
        # In a real scenario we might need to handle unseen labels in predict
        self.room_encoder.fit(rooms + ["Unknown"]) 
        
        for e in events:
            # Simple feature vector: hour, day, encoded_room
            room_encoded = self.room_encoder.transform([e.room])[0]
            X.append([e.hour_of_day, e.day_of_week, room_encoded])
            y.append(e.symbol_id)
            
        X = np.array(X)
        y = np.array(y)
        
        self.model.fit(X, y)
        self.is_trained = True
        self._save()
        return True

    def predict(self, room: str, hour: int, day: int, top_k: int = 3) -> List[str]:
        if not self.is_trained:
            # Fallback static recommendations if not trained
            return ["home", "help", "eat"]
            
        # Handle unseen rooms
        if room not in self.room_encoder.classes_:
            room = "Unknown"
            
        room_encoded = self.room_encoder.transform([room])[0]
        X_pred = np.array([[hour, day, room_encoded]])
        
        try:
            # Get probabilities and pick top 3
            probs = self.model.predict_proba(X_pred)[0]
            top_indices = np.argsort(probs)[::-1][:top_k]
            
            # Map indices back to classes
            predictions = [self.model.classes_[i] for i in top_indices if probs[i] > 0.05]
            if not predictions:
                predictions = ["home", "help", "eat"]
            return predictions
        except Exception as e:
            print(f"Prediction fault: {e}")
            return ["home", "help", "eat"]
