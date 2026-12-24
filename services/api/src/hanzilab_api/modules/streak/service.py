from sqlalchemy.ext.asyncio import AsyncSession

from hanzilab_api.modules.streak.repository import StreakRepository


class StreakService:
    def __init__(self, session: AsyncSession) -> None:
        self.repository = StreakRepository(session)
