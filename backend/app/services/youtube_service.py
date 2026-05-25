import yt_dlp
import asyncio
import os
import re
from typing import Optional
from app.core.config import settings
from app.models.schemas import VideoInfo, VideoFormat, VideoQuality


QUALITY_FORMAT_MAP = {
    VideoQuality.q144: "bestvideo[height<=144]+bestaudio/best[height<=144]",
    VideoQuality.q360: "bestvideo[height<=360]+bestaudio/best[height<=360]",
    VideoQuality.q720: "bestvideo[height<=720]+bestaudio/best[height<=720]",
    VideoQuality.q1080: "bestvideo[height<=1080]+bestaudio/best[height<=1080]",
    VideoQuality.mp3: "bestaudio/best",
}


def _sanitize_filename(name: str) -> str:
    return re.sub(r'[<>:"/\\|?*]', "_", name)[:200]


def _get_video_info_sync(url: str) -> VideoInfo:
    ydl_opts = {
        "quiet": True,
        "no_warnings": True,
        "skip_download": True,
        "noplaylist": True,
    }
    with yt_dlp.YoutubeDL(ydl_opts) as ydl:
        info = ydl.extract_info(url, download=False)

    formats = []
    seen_qualities = set()
    for f in info.get("formats", []):
        height = f.get("height")
        ext = f.get("ext", "")
        if height and ext in ("mp4", "webm"):
            label = f"{height}p"
            if label not in seen_qualities:
                seen_qualities.add(label)
                formats.append(VideoFormat(
                    format_id=f.get("format_id", ""),
                    quality=label,
                    ext=ext,
                    filesize=f.get("filesize"),
                    vcodec=f.get("vcodec"),
                    acodec=f.get("acodec"),
                ))

    formats.append(VideoFormat(
        format_id="bestaudio",
        quality="mp3",
        ext="mp3",
        filesize=None,
        vcodec=None,
        acodec="mp3",
    ))

    formats.sort(key=lambda x: int(x.quality.replace("p", "")) if x.quality != "mp3" else 0)

    return VideoInfo(
        title=info.get("title", "Unknown"),
        thumbnail=info.get("thumbnail", ""),
        duration=info.get("duration", 0),
        channel=info.get("uploader", "Unknown"),
        view_count=info.get("view_count"),
        formats=formats,
    )


def _download_video_sync(url: str, quality: VideoQuality, output_dir: str) -> str:
    fmt = QUALITY_FORMAT_MAP.get(quality, QUALITY_FORMAT_MAP[VideoQuality.q720])
    os.makedirs(output_dir, exist_ok=True)

    ydl_opts: dict = {
        "quiet": True,
        "no_warnings": True,
        "noplaylist": True,
        "outtmpl": os.path.join(output_dir, "%(title)s.%(ext)s"),
        "restrictfilenames": True,
    }

    if quality == VideoQuality.mp3:
        ydl_opts["format"] = "bestaudio/best"
        ydl_opts["postprocessors"] = [{
            "key": "FFmpegExtractAudio",
            "preferredcodec": "mp3",
            "preferredquality": "192",
        }]
    else:
        ydl_opts["format"] = fmt
        ydl_opts["merge_output_format"] = "mp4"

    downloaded_file = None

    def progress_hook(d):
        nonlocal downloaded_file
        if d["status"] == "finished":
            downloaded_file = d.get("filename") or d.get("info_dict", {}).get("filepath")

    ydl_opts["progress_hooks"] = [progress_hook]

    with yt_dlp.YoutubeDL(ydl_opts) as ydl:
        info = ydl.extract_info(url, download=True)
        if downloaded_file is None:
            ext = "mp3" if quality == VideoQuality.mp3 else "mp4"
            title = _sanitize_filename(info.get("title", "video"))
            downloaded_file = os.path.join(output_dir, f"{title}.{ext}")

    return downloaded_file


async def get_video_info(url: str) -> VideoInfo:
    loop = asyncio.get_event_loop()
    return await loop.run_in_executor(None, _get_video_info_sync, url)


async def download_video(url: str, quality: VideoQuality, output_dir: str) -> str:
    loop = asyncio.get_event_loop()
    return await loop.run_in_executor(None, _download_video_sync, url, quality, output_dir)
