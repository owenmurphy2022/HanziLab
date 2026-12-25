from fastapi import APIRouter, status
from fastapi.responses import JSONResponse

router = APIRouter(prefix="/users", tags=["users"])


@router.get("")
async def list_users() -> JSONResponse:
    return JSONResponse(
        status_code=status.HTTP_501_NOT_IMPLEMENTED, content={"detail": "Not implemented"}
    )
