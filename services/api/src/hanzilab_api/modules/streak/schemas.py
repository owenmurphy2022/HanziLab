from datetime import date

from pydantic import BaseModel


class DailyStudyLogRead(BaseModel):
    study_date: date
    status: str
    new_characters: int
    reviewed_characters: int
