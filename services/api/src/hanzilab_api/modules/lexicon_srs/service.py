from sqlalchemy.ext.asyncio import AsyncSession

from hanzilab_api.modules.lexicon_srs.repository import LexiconRepository


class LexiconService:
    def __init__(self, session: AsyncSession) -> None:
        self.repository = LexiconRepository(session)
