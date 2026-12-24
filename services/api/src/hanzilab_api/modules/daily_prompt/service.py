from datetime import UTC, datetime

from sqlalchemy.ext.asyncio import AsyncSession

from hanzilab_api.core.exceptions import NotFoundError
from hanzilab_api.modules.daily_prompt.repository import DailyPromptRepository
from hanzilab_api.modules.daily_prompt.schemas import DailyPromptRead


class DailyPromptService:
    def __init__(self, session: AsyncSession) -> None:
        self.repository = DailyPromptRepository(session)

    async def get_today(self) -> DailyPromptRead:
        today = datetime.now(UTC).date()
        prompt = await self.repository.get_by_publish_date(today)
        if prompt is None:
            raise NotFoundError("Today's daily prompt has not been published")
        return DailyPromptRead.model_validate(prompt, from_attributes=True)
