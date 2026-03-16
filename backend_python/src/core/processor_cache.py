from threading import Lock
from src.core.ai_processor import AIProcessor

_processor_cache: dict[str, AIProcessor] = {}
_cache_lock = Lock()


def get_or_create_processor(user_id: str) -> AIProcessor:
    processor = _processor_cache.get(user_id)
    if processor is not None:
        return processor

    with _cache_lock:
        processor = _processor_cache.get(user_id)
        if processor is None:
            processor = AIProcessor(user_id)
            _processor_cache[user_id] = processor
        return processor

