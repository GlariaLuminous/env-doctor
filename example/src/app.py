import os
import redis

DB_URL = os.environ["DATABASE_URL"]
API_KEY = os.getenv("API_KEY")
REDIS_URL = os.environ.get("REDIS_URL", "redis://localhost:6379")
LOG_LEVEL = os.getenv("LOG_LEVEL", "info")
SECRET = "my-super-secret-password-123"

r = redis.from_url(REDIS_URL)


def get_user(user_id):
    token = os.environ.get("AUTH_TOKEN")
    if not token:
        raise RuntimeError("AUTH_TOKEN not set")
    return {"id": user_id, "name": "test"}
