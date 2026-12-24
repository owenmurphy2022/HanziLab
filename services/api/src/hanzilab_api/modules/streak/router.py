from fastapi import APIRouter, status
from fastapi.responses import JSONResponse

router = APIRouter(prefix="/streak", tags=["streak"])


@router.get("/today")
async def today() -> JSONResponse:
    return JSONResponse(
        status_code=status.HTTP_501_NOT_IMPLEMENTED, content={"detail": "Not implemented"}
    )
