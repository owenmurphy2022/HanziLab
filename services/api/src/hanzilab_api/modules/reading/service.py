from sqlalchemy.ext.asyncio import AsyncSession

from hanzilab_api.modules.reading.repository import ReadingRepository


class ReadingService:
    def __init__(self, session: AsyncSession) -> None:
        self.repository = ReadingRepository(session)
