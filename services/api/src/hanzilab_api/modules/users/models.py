from datetime import datetime
from uuid import UUID

from sqlalchemy import Boolean, CheckConstraint, DateTime, ForeignKey, Integer, Text
from sqlalchemy.dialects.postgresql import UUID as PGUUID
from sqlalchemy.orm import Mapped, mapped_column

from hanzilab_api.core.database import Base


class User(Base):
    __tablename__ = "users"
    __table_args__ = {"schema": "public"}

    id: Mapped[UUID] = mapped_column(PGUUID(as_uuid=True), primary_key=True)
    handle: Mapped[str] = mapped_column(Text, unique=True)
    display_name: Mapped[str] = mapped_column(Text)
    avatar_url: Mapped[str | None] = mapped_column(Text)
    current_level: Mapped[str] = mapped_column(Text, default="HSK1")
    estimated_known_words: Mapped[int] = mapped_column(Integer, default=0)
    words_to_next_level: Mapped[int] = mapped_column(Integer, default=0)
    learned_characters: Mapped[int] = mapped_column(Integer, default=0)
    join_date: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))


class UserFollow(Base):
    __tablename__ = "user_follows"
    __table_args__ = (
        CheckConstraint("follower_id <> following_id"),
        {"schema": "public"},
    )

    follower_id: Mapped[UUID] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("public.users.id", ondelete="CASCADE"), primary_key=True
    )
    following_id: Mapped[UUID] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("public.users.id", ondelete="CASCADE"), primary_key=True
    )
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))


class UserPreferences(Base):
    __tablename__ = "user_preferences"
    __table_args__ = {"schema": "public"}

    user_id: Mapped[UUID] = mapped_column(
        PGUUID(as_uuid=True), ForeignKey("public.users.id", ondelete="CASCADE"), primary_key=True
    )
    theme_mode: Mapped[str] = mapped_column(Text, default="dark")
    language: Mapped[str] = mapped_column(Text, default="system")
    daily_goal_count: Mapped[int] = mapped_column(Integer, default=20)
    use_traditional_characters: Mapped[bool] = mapped_column(Boolean, default=False)
    widget_interval_hours: Mapped[int] = mapped_column(Integer, default=1)
    widget_start_time: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    widget_end_time: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    char_widget_show_pinyin: Mapped[bool] = mapped_column(Boolean, default=True)
    char_widget_show_meaning: Mapped[bool] = mapped_column(Boolean, default=True)
    sentence_widget_show_pinyin: Mapped[bool] = mapped_column(Boolean, default=True)
    sentence_widget_show_meaning: Mapped[bool] = mapped_column(Boolean, default=True)
    daily_sentences_per_day: Mapped[int] = mapped_column(Integer, default=2)
    sound_effects_enabled: Mapped[bool] = mapped_column(Boolean, default=True)
    notify_daily_sentence: Mapped[bool] = mapped_column(Boolean, default=True)
    notify_daily_story: Mapped[bool] = mapped_column(Boolean, default=True)
    notify_daily_prompt: Mapped[bool] = mapped_column(Boolean, default=True)
    chinese_font: Mapped[str] = mapped_column(Text, default="serif")
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
