from sqlalchemy.ext.asyncio import AsyncSession

from hanzilab_api.modules.users.repository import UserRepository
from hanzilab_api.modules.users.schemas import UserRead


class UserService:
    def __init__(self, session: AsyncSession) -> None:
        self.repository = UserRepository(session)

    async def get_user(self, user_id: str) -> UserRead:
        raise NotImplementedError
