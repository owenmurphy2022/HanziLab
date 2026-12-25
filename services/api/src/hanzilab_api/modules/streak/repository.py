from sqlalchemy.ext.asyncio import AsyncSession


class StreakRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
