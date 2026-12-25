from datetime import date

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from hanzilab_api.modules.daily_prompt.models import DailyPrompt


class DailyPromptRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def get_by_publish_date(self, publish_date: date) -> DailyPrompt | None:
        result = await self.session.execute(
            select(DailyPrompt).where(DailyPrompt.publish_date == publish_date)
        )
        return result.scalar_one_or_none()
