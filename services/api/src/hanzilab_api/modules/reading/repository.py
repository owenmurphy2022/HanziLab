from sqlalchemy.ext.asyncio import AsyncSession


class ReadingRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
