# Overview
Transform the Autism Assist App from a basic prototype into a 9/10 production-ready communication platform. Specifically, implement a genuine Machine Learning backend in Python that learns from offline user interaction patterns and provides contextual symbol suggestions when the device connects online.

# Project Type
MOBILE AND BACKEND (Agents: `mobile-developer`, `backend-specialist`)

# Success Criteria
1. **Offline-First Resilience**: All symbol taps and context changes must be stored in local SQLite when offline.
2. **Real ML Engine**: Python backend must implement a real ML model (Scikit-Learn) that trains on the synced data to predict the user's preferred communication symbols based on time of day and location context.
3. **Automated Syncing**: The Flutter app must automatically push stored data to the Python backend upon regaining connectivity and fetch personalized ML suggestions.
4. **Deadline Readiness**: Must be visually impressive and functionally demonstrable for the HOD by tomorrow without system crashes.

# Tech Stack
- **Frontend (Mobile)**: Flutter + SQLite + Provider (Existing, needs refactoring to remove 15s Wi-Fi loop battery drain)
- **Backend (API + ML)**: Python FastAPI + Scikit-Learn (for pattern prediction) + Transformers (for real sentiment analysis)
- **Database**: Supabase (PostgreSQL) for centralized backend state

# File Structure
```
backend_python/
  ├── src/
  │   ├── api/
  │   │   ├── routes/
  │   │   │   ├── ai_analysis.py    # Migrated to HuggingFace pipeline
  │   │   │   ├── ml_sync.py        # New: Handles incoming offline batches
  │   │   │   └── prediction.py     # New: Suggests symbols based on ML model
  │   ├── ml/
  │   │   ├── pattern_model.py      # Real Scikit-Learn model logic
  │   │   └── sentiment_model.py    # Local HuggingFace inference
lib/
  ├── data/
  │   ├── local/
  │   │   └── offline_queue_db.dart # SQLite offline storage
  │   ├── sync/
  │   │   └── ml_sync_manager.dart  # Syncs array of taps to python backend
  ├── presentation/
  │   └── providers/
  │       ├── context_provider.dart # Refactored to drop 15s interval
  │       └── ml_suggestions.dart   # Exposes smart predictions
```

# Task Breakdown

### TASK 1: Implement Real ML Pattern Prediction (Backend)
- **Agent**: `backend-specialist` 
- **Skill**: python-patterns, machine-learning
- **INPUT**: Historic offline interaction data (time, location, previous symbol tapped)
- **OUTPUT**: `backend_python/src/ml/pattern_model.py` and `/api/v1/sync` endpoint that receives data, trains a `RandomForestClassifier`, and saves the model using `joblib`.
- **VERIFY**: Unit test covering model training, ensuring >0.5 accuracy on dummy offline logs.

### TASK 2: Implement Real Sentiment Classification (Backend)
- **Agent**: `backend-specialist`
- **INPUT**: Raw text sent by child
- **OUTPUT**: `backend_python/src/api/routes/ai_analysis.py` refactored to use `transformers` pipeline for accurate distress classification instead of TextBlob.
- **VERIFY**: Send a clearly distressed sentence ("I am hitting myself") and verify it is correctly flagged as `is_distressed=True`.

### TASK 3: Robust Offline Queue & Sync (Mobile)
- **Agent**: `mobile-developer`
- **INPUT**: SQLite integration in Flutter
- **OUTPUT**: `lib/data/local/offline_queue_db.dart` tracking tap events. `lib/data/sync/ml_sync_manager.dart` using connectivity listener to POST pending events to the Python backend.
- **VERIFY**: Tap 3 symbols with Wi-Fi off. Turn Wi-Fi on -> Verify HTTP POST batch triggers.

### TASK 4: Refactor Battery-Draining Loop & UI Binding (Mobile)
- **Agent**: `mobile-developer`, `frontend-specialist` (design reviews)
- **INPUT**: `lib/presentation/providers/context_provider.dart`
- **OUTPUT**: Removed the `while (true)` 15s Wi-Fi scanning loop. Replaced with manual refresh and graceful background service triggers. Enhanced UI to show ML Suggestion row dynamically.
- **VERIFY**: CPU usage drops. App does not throw platform permission exceptions unconditionally.

# Phase X: Verification
- [ ] Run Lint (Flutter & Python)
- [ ] Backend ML Model correctly trains on batch payload
- [ ] Flutter seamlessly syncs offline DB when internet is restored
- [ ] No purple hex codes used in UI updates
- [ ] Build succeeds without errors
