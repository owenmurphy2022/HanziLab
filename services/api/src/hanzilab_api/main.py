from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from hanzilab_api.api.health import router as health_router
from hanzilab_api.api.v1.router import router as v1_router
from hanzilab_api.core.config import get_settings
from hanzilab_api.core.database import dispose_database, init_database
from hanzilab_api.core.exceptions import register_exception_handlers
from hanzilab_api.core.logging import configure_logging
from hanzilab_api.core.middleware import RequestContextMiddleware


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    del app
    settings = get_settings()
    configure_logging(settings.log_level)
    init_database(settings.database_url)
    try:
        yield
    finally:
        await dispose_database()


settings = get_settings()
configure_logging(settings.log_level)

app = FastAPI(
    title=settings.app_name,
    version="0.1.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["*"],
)
app.add_middleware(RequestContextMiddleware)

register_exception_handlers(app)
app.include_router(health_router)
app.include_router(v1_router)
