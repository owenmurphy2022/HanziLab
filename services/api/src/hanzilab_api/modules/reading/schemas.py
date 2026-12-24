from pydantic import BaseModel


class ReadingStoryRead(BaseModel):
    id: str
    title: str
    english_title: str
    excerpt: str
