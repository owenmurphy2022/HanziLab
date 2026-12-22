CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY DEFAULT extensions.gen_random_uuid(),
    handle TEXT NOT NULL UNIQUE,
    display_name TEXT NOT NULL,
    avatar_url TEXT,
    current_level TEXT NOT NULL DEFAULT 'HSK1',
    estimated_known_words INTEGER NOT NULL DEFAULT 0 CHECK (estimated_known_words >= 0),
    words_to_next_level INTEGER NOT NULL DEFAULT 0 CHECK (words_to_next_level >= 0),
    learned_characters INTEGER NOT NULL DEFAULT 0 CHECK (learned_characters >= 0),
    join_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public.user_follows (
    follower_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    following_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (follower_id, following_id),
    CHECK (follower_id <> following_id)
);

CREATE INDEX IF NOT EXISTS idx_user_follows_following
    ON public.user_follows (following_id, created_at DESC);

CREATE TABLE IF NOT EXISTS public.user_preferences (
    user_id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
    theme_mode TEXT NOT NULL DEFAULT 'dark'
        CHECK (theme_mode IN ('classic', 'dark')),
    language TEXT NOT NULL DEFAULT 'system'
        CHECK (language IN ('system', 'en', 'zh-Hans')),
    daily_goal_count INTEGER NOT NULL DEFAULT 20 CHECK (daily_goal_count >= 1),
    use_traditional_characters BOOLEAN NOT NULL DEFAULT FALSE,
    widget_interval_hours INTEGER NOT NULL DEFAULT 1 CHECK (widget_interval_hours >= 1),
    widget_start_time TIMESTAMPTZ NOT NULL DEFAULT '1970-01-01 05:00:00+00',
    widget_end_time TIMESTAMPTZ NOT NULL DEFAULT '1970-01-01 21:00:00+00',
    char_widget_show_pinyin BOOLEAN NOT NULL DEFAULT TRUE,
    char_widget_show_meaning BOOLEAN NOT NULL DEFAULT TRUE,
    sentence_widget_show_pinyin BOOLEAN NOT NULL DEFAULT TRUE,
    sentence_widget_show_meaning BOOLEAN NOT NULL DEFAULT TRUE,
    daily_sentences_per_day INTEGER NOT NULL DEFAULT 2 CHECK (daily_sentences_per_day >= 1),
    sound_effects_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    notify_daily_sentence BOOLEAN NOT NULL DEFAULT TRUE,
    notify_daily_story BOOLEAN NOT NULL DEFAULT TRUE,
    notify_daily_prompt BOOLEAN NOT NULL DEFAULT TRUE,
    chinese_font TEXT NOT NULL DEFAULT 'serif'
        CHECK (chinese_font IN ('default', 'kai', 'serif')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
