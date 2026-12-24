from fastapi import APIRouter, status
from fastapi.responses import JSONResponse

router = APIRouter(prefix="/reading", tags=["reading"])


@router.get("/stories")
async def list_stories() -> JSONResponse:
    return JSONResponse(
        status_code=status.HTTP_501_NOT_IMPLEMENTED, content={"detail": "Not implemented"}
    )
