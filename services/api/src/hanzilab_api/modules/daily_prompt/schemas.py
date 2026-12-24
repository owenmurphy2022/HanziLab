from datetime import date
from uuid import UUID

from pydantic import BaseModel


class DailyPromptRead(BaseModel):
    id: UUID
    publish_date: date
    simplified: str
    traditional: str
    pinyin: str
    english_meaning: str
    simplified_meaning: str
    traditional_meaning: str
