import ssl
from collections.abc import AsyncIterator
from urllib.parse import parse_qs, urlencode, urlparse, urlunparse

from sqlalchemy.ext.asyncio import (
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)
from sqlalchemy.orm import DeclarativeBase


class Base(DeclarativeBase):
    pass


def normalize_database_url(database_url: str) -> tuple[str, dict[str, object]]:
    parsed = urlparse(database_url)
    query = parse_qs(parsed.query, keep_blank_values=True)

    scheme = "postgresql+asyncpg" if parsed.scheme in {"postgresql", "postgres"} else parsed.scheme
    sslmode = query.pop("sslmode", ["require"])[0].lower()
    query.pop("search_path", None)

    normalized = urlunparse(
        (
            scheme,
            parsed.netloc,
            parsed.path,
            parsed.params,
            urlencode(query, doseq=True),
            parsed.fragment,
        )
    )

    ssl_context: ssl.SSLContext
    if sslmode in {"disable"}:
        ssl_context = ssl.create_default_context()
        ssl_context.check_hostname = False
        ssl_context.verify_mode = ssl.CERT_NONE
    else:
        ssl_context = ssl.create_default_context()
        ssl_context.check_hostname = sslmode not in {"allow", "prefer"}
        ssl_context.verify_mode = ssl.CERT_REQUIRED

    connect_args: dict[str, object] = {
        "ssl": ssl_context,
        "server_settings": {"search_path": "public"},
    }
    return normalized, connect_args


engine: AsyncEngine | None = None
SessionFactory: async_sessionmaker[AsyncSession] | None = None


def init_database(database_url: str) -> None:
    global engine, SessionFactory
    normalized_url, connect_args = normalize_database_url(database_url)
    engine = create_async_engine(
        normalized_url,
        pool_pre_ping=True,
        pool_size=5,
        max_overflow=10,
        pool_recycle=1800,
        connect_args=connect_args,
    )
    SessionFactory = async_sessionmaker(engine, expire_on_commit=False)


async def dispose_database() -> None:
    if engine is not None:
        await engine.dispose()


async def get_session() -> AsyncIterator[AsyncSession]:
    if SessionFactory is None:
        raise RuntimeError("Database is not initialized")
    async with SessionFactory() as session:
        yield session
