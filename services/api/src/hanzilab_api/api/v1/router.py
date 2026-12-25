from fastapi import APIRouter

from hanzilab_api.modules.daily_prompt.router import router as daily_prompt_router
from hanzilab_api.modules.lexicon_srs.router import router as lexicon_router
from hanzilab_api.modules.reading.router import router as reading_router
from hanzilab_api.modules.streak.router import router as streak_router
from hanzilab_api.modules.users.router import router as users_router

router = APIRouter(prefix="/api/v1")
router.include_router(users_router)
router.include_router(lexicon_router)
router.include_router(reading_router)
router.include_router(streak_router)
router.include_router(daily_prompt_router)
