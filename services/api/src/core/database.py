from collections.abc import AsyncGenerator

from sqlalchemy import text
from sqlalchemy.ext.asyncio import (
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)
from sqlalchemy.orm import DeclarativeBase

from hanzilab_api.core.config import Settings


class Base(DeclarativeBase):
    """Base class for ORM models mapped to Atlas-managed tables."""


class Database:
    def __init__(self, settings: Settings) -> None:
        self.engine: AsyncEngine = create_async_engine(
            settings.database_url,
            pool_size=settings.db_pool_size,
            max_overflow=settings.db_max_overflow,
            pool_pre_ping=True,
            echo=settings.db_echo,
        )
        self.session_factory: async_sessionmaker[AsyncSession] = async_sessionmaker(
            bind=self.engine,
            class_=AsyncSession,
            expire_on_commit=False,
        )

    async def ping(self) -> bool:
        try:
            async with self.engine.connect() as conn:
                await conn.execute(text("SELECT 1"))
            return True
        except Exception:
            return False

    async def close(self) -> None:
        await self.engine.dispose()


_db: Database | None = None


def init_db(settings: Settings) -> Database:
    global _db
    _db = Database(settings)
    return _db


def get_db_instance() -> Database:
    if _db is None:
        raise RuntimeError("Database is not initialized.")
    return _db


async def get_session() -> AsyncGenerator[AsyncSession, None]:
    db = get_db_instance()
    async with db.session_factory() as session:
        yield session