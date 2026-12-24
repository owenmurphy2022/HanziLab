from fastapi import APIRouter, status
from fastapi.responses import JSONResponse

router = APIRouter(prefix="/lexicon", tags=["lexicon"])


@router.get("/words")
async def list_words() -> JSONResponse:
    return JSONResponse(
        status_code=status.HTTP_501_NOT_IMPLEMENTED, content={"detail": "Not implemented"}
    )
