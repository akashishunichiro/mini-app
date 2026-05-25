import os
import uuid
from fastapi import APIRouter, HTTPException, BackgroundTasks
from fastapi.responses import FileResponse
from app.models.schemas import (
    DownloadRequest, DownloadResponse, VideoInfoResponse
)
from app.services import youtube_service
from app.core.config import settings

router = APIRouter()


@router.get("/health")
async def health_check():
    return {"status": "ok", "version": settings.APP_VERSION}


@router.post("/info", response_model=VideoInfoResponse)
async def get_video_info(request: DownloadRequest):
    try:
        info = await youtube_service.get_video_info(request.url)
        return VideoInfoResponse(status="success", data=info)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to fetch video info: {str(e)}")


@router.post("/download", response_model=DownloadResponse)
async def download_video(request: DownloadRequest, background_tasks: BackgroundTasks):
    try:
        session_id = str(uuid.uuid4())
        output_dir = os.path.join(settings.DOWNLOAD_DIR, session_id)

        filepath = await youtube_service.download_video(
            request.url, request.quality, output_dir
        )

        if not os.path.exists(filepath):
            raise HTTPException(status_code=500, detail="Download failed — file not found")

        filename = os.path.basename(filepath)
        download_url = f"/files/{session_id}/{filename}"

        background_tasks.add_task(_cleanup_file_later, filepath, delay_seconds=3600)

        return DownloadResponse(
            status="success",
            download_url=download_url,
            filename=filename,
        )
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Download failed: {str(e)}")


@router.get("/files/{session_id}/{filename}")
async def serve_file(session_id: str, filename: str):
    # Prevent path traversal
    if ".." in session_id or ".." in filename or "/" in session_id or "/" in filename:
        raise HTTPException(status_code=400, detail="Invalid path")

    filepath = os.path.join(settings.DOWNLOAD_DIR, session_id, filename)
    if not os.path.exists(filepath):
        raise HTTPException(status_code=404, detail="File not found or expired")

    return FileResponse(
        path=filepath,
        filename=filename,
        media_type="application/octet-stream",
    )


async def _cleanup_file_later(filepath: str, delay_seconds: int):
    import asyncio
    await asyncio.sleep(delay_seconds)
    try:
        if os.path.exists(filepath):
            os.remove(filepath)
        parent = os.path.dirname(filepath)
        if os.path.isdir(parent) and not os.listdir(parent):
            os.rmdir(parent)
    except Exception:
        pass
