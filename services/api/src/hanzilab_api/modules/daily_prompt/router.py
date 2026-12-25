from typing import Annotated

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from hanzilab_api.core.database import get_session
from hanzilab_api.modules.daily_prompt.schemas import DailyPromptRead
from hanzilab_api.modules.daily_prompt.service import DailyPromptService

router = APIRouter(prefix="/daily-prompt", tags=["daily-prompt"])
SessionDep = Annotated[AsyncSession, Depends(get_session)]


@router.get("/today", response_model=DailyPromptRead)
async def get_today(session: SessionDep) -> DailyPromptRead:
    return await DailyPromptService(session).get_today()
