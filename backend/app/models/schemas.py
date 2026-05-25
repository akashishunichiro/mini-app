from pydantic import BaseModel, HttpUrl, field_validator
from typing import Optional, List
from enum import Enum


class VideoQuality(str, Enum):
    q144 = "144p"
    q360 = "360p"
    q720 = "720p"
    q1080 = "1080p"
    mp3 = "mp3"


class DownloadRequest(BaseModel):
    url: str
    quality: VideoQuality = VideoQuality.q720

    @field_validator("url")
    @classmethod
    def validate_youtube_url(cls, v: str) -> str:
        import re
        patterns = [
            r"^https?://(www\.)?youtube\.com/watch\?v=[\w-]+",
            r"^https?://youtu\.be/[\w-]+",
            r"^https?://(www\.)?youtube\.com/shorts/[\w-]+",
        ]
        if not any(re.match(p, v) for p in patterns):
            raise ValueError("Invalid YouTube URL")
        return v


class VideoFormat(BaseModel):
    format_id: str
    quality: str
    ext: str
    filesize: Optional[int] = None
    vcodec: Optional[str] = None
    acodec: Optional[str] = None


class VideoInfo(BaseModel):
    title: str
    thumbnail: str
    duration: int
    channel: str
    view_count: Optional[int] = None
    formats: List[VideoFormat]


class DownloadResponse(BaseModel):
    status: str
    download_url: Optional[str] = None
    filename: Optional[str] = None
    error: Optional[str] = None


class VideoInfoResponse(BaseModel):
    status: str
    data: Optional[VideoInfo] = None
    error: Optional[str] = None
