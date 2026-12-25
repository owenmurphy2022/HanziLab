from fastapi import APIRouter
from fastapi.responses import JSONResponse
from sqlalchemy import text

from hanzilab_api.core import database

router = APIRouter(tags=["health"])


@router.get("/healthz")
async def healthz() -> dict[str, str]:
    return {"status": "ok"}


@router.get("/readyz")
async def readyz() -> JSONResponse:
    if database.engine is None:
        return JSONResponse(
            status_code=503, content={"status": "not_ready", "database": "not_initialized"}
        )

    try:
        async with database.engine.connect() as connection:
            await connection.execute(text("SELECT 1"))
        return JSONResponse(status_code=200, content={"status": "ready", "database": "ok"})
    except Exception:
        return JSONResponse(
            status_code=503, content={"status": "not_ready", "database": "unreachable"}
        )
