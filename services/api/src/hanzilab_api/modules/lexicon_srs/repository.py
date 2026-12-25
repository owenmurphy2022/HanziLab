from sqlalchemy.ext.asyncio import AsyncSession


class LexiconRepository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session
