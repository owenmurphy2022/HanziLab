from datetime import datetime
from uuid import UUID

from pydantic import BaseModel


class UserRead(BaseModel):
    id: UUID
    handle: str
    display_name: str
    avatar_url: str | None
    current_level: str
    estimated_known_words: int
    words_to_next_level: int
    learned_characters: int
    join_date: datetime
