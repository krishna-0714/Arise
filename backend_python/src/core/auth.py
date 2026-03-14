from fastapi import HTTPException, Security
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
import os
import logging
from supabase import create_client, Client

security = HTTPBearer()
logger = logging.getLogger(__name__)

# Module-level singleton — created once, reused on every request.
_supabase_client: Client | None = None


def _get_supabase_client() -> Client:
    """Returns a cached Supabase client, initializing it on first call."""
    global _supabase_client
    if _supabase_client is None:
        url = os.getenv("SUPABASE_URL", "")
        key = os.getenv("SUPABASE_KEY", "")
        if not url or not key:
            raise RuntimeError("Missing SUPABASE_URL or SUPABASE_KEY environment variables.")
        _supabase_client = create_client(url, key)
    return _supabase_client


def get_current_user_id(credentials: HTTPAuthorizationCredentials = Security(security)) -> str:
    token = credentials.credentials
    try:
        supabase = _get_supabase_client()
        user_response = supabase.auth.get_user(token)
        if user_response and user_response.user:
            return user_response.user.id
        raise HTTPException(status_code=401, detail="Invalid token")
    except HTTPException:
        raise
    except RuntimeError as e:
        logger.error("Supabase configuration error: %s", e)
        raise HTTPException(status_code=500, detail="Missing Supabase configuration")
    except Exception:
        logger.exception("Supabase authentication failed")
        raise HTTPException(status_code=401, detail="Authentication failed")
