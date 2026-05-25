from pydantic_settings import BaseSettings
from typing import List


class Settings(BaseSettings):
    APP_NAME: str = "YouTube Downloader API"
    APP_VERSION: str = "1.0.0"
    DEBUG: bool = False

    ALLOWED_ORIGINS: List[str] = ["*"]

    DOWNLOAD_DIR: str = "downloads"
    MAX_FILE_SIZE_MB: int = 500
    RATE_LIMIT: str = "10/minute"

    REDIS_URL: str = "redis://localhost:6379"

    class Config:
        env_file = ".env"


settings = Settings()
