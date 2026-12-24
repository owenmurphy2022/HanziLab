from pydantic import BaseModel


class VocabWordRead(BaseModel):
    id: str
    simplified: str
    traditional: str
    pinyin: str
    english_meaning: str
