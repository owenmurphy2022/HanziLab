CREATE SCHEMA IF NOT EXISTS extensions;

DO $$
BEGIN
    EXECUTE 'CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions';
END;
$$;

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public, pg_catalog
AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

-- RLS is intentionally left disabled here for a FastAPI service-role connection.
-- If Supabase client SDK access is added later, enable RLS on user-owned tables
-- and create least-privilege policies using auth.uid(); never grant writes to anon.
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
CREATE TABLE IF NOT EXISTS public.vocab_words (
    id TEXT PRIMARY KEY,
    simplified TEXT NOT NULL,
    traditional TEXT NOT NULL,
    pinyin TEXT NOT NULL,
    english_meaning TEXT NOT NULL,
    simplified_meaning TEXT NOT NULL,
    traditional_meaning TEXT NOT NULL,
    part_of_speech TEXT CHECK (part_of_speech IN ('noun', 'verb', 'adjective', 'nounVerb')),
    hsk_level TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_vocab_words_simplified
    ON public.vocab_words (simplified);

CREATE TABLE IF NOT EXISTS public.vocab_examples (
    id TEXT PRIMARY KEY,
    word_id TEXT NOT NULL REFERENCES public.vocab_words(id) ON DELETE CASCADE,
    simplified_text TEXT NOT NULL,
    traditional_text TEXT NOT NULL,
    pinyin TEXT NOT NULL,
    translation TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_vocab_examples_word
    ON public.vocab_examples (word_id);

CREATE TABLE IF NOT EXISTS public.user_vocab_states (
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    word_id TEXT NOT NULL REFERENCES public.vocab_words(id) ON DELETE CASCADE,
    state TEXT NOT NULL DEFAULT 'new'
        CHECK (state IN ('new', 'learning', 'review', 'learned')),
    ease REAL NOT NULL DEFAULT 2.5 CHECK (ease >= 1.3),
    interval_days INTEGER NOT NULL DEFAULT 0 CHECK (interval_days >= 0),
    repetitions INTEGER NOT NULL DEFAULT 0 CHECK (repetitions >= 0),
    lapses INTEGER NOT NULL DEFAULT 0 CHECK (lapses >= 0),
    due_at TIMESTAMPTZ,
    last_reviewed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, word_id)
);

CREATE INDEX IF NOT EXISTS idx_user_vocab_states_due
    ON public.user_vocab_states (user_id, state, due_at)
    WHERE state IN ('learning', 'review');

CREATE INDEX IF NOT EXISTS idx_user_vocab_states_learned
    ON public.user_vocab_states (user_id, updated_at DESC)
    WHERE state = 'learned';

CREATE TABLE IF NOT EXISTS public.learn_reviews (
    id UUID PRIMARY KEY DEFAULT extensions.gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    word_id TEXT NOT NULL REFERENCES public.vocab_words(id) ON DELETE CASCADE,
    card_kind TEXT NOT NULL CHECK (card_kind IN ('review', 'new')),
    rating TEXT NOT NULL
        CHECK (rating IN ('stillLearning', 'almostGotIt', 'learned', 'alreadyKnow')),
    idempotency_key TEXT UNIQUE,
    interval_days INTEGER NOT NULL DEFAULT 0 CHECK (interval_days >= 0),
    ease REAL NOT NULL DEFAULT 2.5 CHECK (ease >= 1.3),
    reviewed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    undone_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (undone_at IS NULL OR undone_at >= reviewed_at)
);

CREATE INDEX IF NOT EXISTS idx_learn_reviews_user_active
    ON public.learn_reviews (user_id, reviewed_at DESC)
    WHERE undone_at IS NULL;

CREATE TABLE IF NOT EXISTS public.word_reports (
    id UUID PRIMARY KEY DEFAULT extensions.gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    word_id TEXT NOT NULL REFERENCES public.vocab_words(id) ON DELETE CASCADE,
    reason TEXT NOT NULL,
    details TEXT,
    status TEXT NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'reviewing', 'resolved', 'dismissed')),
    resolved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (resolved_at IS NULL OR resolved_at >= created_at)
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_word_reports_open_unique
    ON public.word_reports (user_id, word_id)
    WHERE status IN ('open', 'reviewing');
CREATE TABLE IF NOT EXISTS public.reading_stories (
    id TEXT PRIMARY KEY,
    publish_date TIMESTAMPTZ NOT NULL,
    title TEXT NOT NULL,
    english_title TEXT NOT NULL,
    excerpt TEXT NOT NULL,
    body TEXT NOT NULL,
    recommended_hsk_level INTEGER NOT NULL CHECK (recommended_hsk_level BETWEEN 1 AND 9),
    duration_minutes INTEGER NOT NULL DEFAULT 1 CHECK (duration_minutes >= 1),
    new_word_count INTEGER NOT NULL DEFAULT 0 CHECK (new_word_count >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_reading_stories_publish_date
    ON public.reading_stories (publish_date DESC);

CREATE TABLE IF NOT EXISTS public.reading_story_words (
    story_id TEXT NOT NULL REFERENCES public.reading_stories(id) ON DELETE CASCADE,
    word_id TEXT NOT NULL REFERENCES public.vocab_words(id) ON DELETE CASCADE,
    position INTEGER NOT NULL DEFAULT 0 CHECK (position >= 0),
    PRIMARY KEY (story_id, word_id)
);

CREATE INDEX IF NOT EXISTS idx_reading_story_words_word
    ON public.reading_story_words (word_id);

CREATE TABLE IF NOT EXISTS public.reading_sentences (
    id TEXT PRIMARY KEY,
    publish_date TIMESTAMPTZ NOT NULL,
    chinese TEXT NOT NULL,
    pinyin TEXT NOT NULL,
    translation TEXT NOT NULL,
    structure_pattern TEXT NOT NULL,
    structure_note TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_reading_sentences_publish_date
    ON public.reading_sentences (publish_date DESC);

CREATE TABLE IF NOT EXISTS public.user_story_progress (
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    story_id TEXT NOT NULL REFERENCES public.reading_stories(id) ON DELETE CASCADE,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, story_id),
    CHECK (completed_at IS NULL OR started_at IS NULL OR completed_at >= started_at)
);

CREATE INDEX IF NOT EXISTS idx_user_story_progress_user
    ON public.user_story_progress (user_id, updated_at DESC)
    WHERE is_read = TRUE;

CREATE TABLE IF NOT EXISTS public.user_sentence_progress (
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    sentence_id TEXT NOT NULL REFERENCES public.reading_sentences(id) ON DELETE CASCADE,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, sentence_id),
    CHECK (completed_at IS NULL OR started_at IS NULL OR completed_at >= started_at)
);

CREATE INDEX IF NOT EXISTS idx_user_sentence_progress_user
    ON public.user_sentence_progress (user_id, updated_at DESC)
    WHERE is_read = TRUE;
CREATE TABLE IF NOT EXISTS public.daily_study_logs (
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    study_date DATE NOT NULL,
    status TEXT NOT NULL DEFAULT 'none'
        CHECK (status IN ('none', 'partial', 'goalMet', 'freeze')),
    new_characters INTEGER NOT NULL DEFAULT 0 CHECK (new_characters >= 0),
    reviewed_characters INTEGER NOT NULL DEFAULT 0 CHECK (reviewed_characters >= 0),
    duration_minutes INTEGER NOT NULL DEFAULT 0 CHECK (duration_minutes >= 0),
    completed_reading BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, study_date)
);

CREATE INDEX IF NOT EXISTS idx_daily_study_logs_user_date
    ON public.daily_study_logs (user_id, study_date DESC);

CREATE TABLE IF NOT EXISTS public.streak_milestones (
    id TEXT PRIMARY KEY,
    emoji TEXT NOT NULL,
    title TEXT NOT NULL,
    target_days INTEGER NOT NULL CHECK (target_days > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public.user_streak_milestones (
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    milestone_id TEXT NOT NULL REFERENCES public.streak_milestones(id) ON DELETE CASCADE,
    earned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, milestone_id)
);

CREATE INDEX IF NOT EXISTS idx_user_streak_milestones_user
    ON public.user_streak_milestones (user_id, earned_at DESC);

CREATE TABLE IF NOT EXISTS public.streak_freeze_ledger (
    id UUID PRIMARY KEY DEFAULT extensions.gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    study_date DATE,
    transaction_type TEXT NOT NULL
        CHECK (transaction_type IN ('granted', 'used', 'expired', 'adjusted')),
    quantity INTEGER NOT NULL,
    idempotency_key TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (study_date IS NULL OR study_date <= CURRENT_DATE)
);
CREATE TABLE IF NOT EXISTS public.daily_prompts (
    id UUID PRIMARY KEY DEFAULT extensions.gen_random_uuid(),
    publish_date DATE NOT NULL UNIQUE,
    simplified TEXT NOT NULL,
    traditional TEXT NOT NULL,
    pinyin TEXT NOT NULL,
    english_meaning TEXT NOT NULL,
    simplified_meaning TEXT NOT NULL,
    traditional_meaning TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_daily_prompts_publish_date
    ON public.daily_prompts (publish_date DESC);

CREATE TABLE IF NOT EXISTS public.prompt_posts (
    id UUID PRIMARY KEY DEFAULT extensions.gen_random_uuid(),
    prompt_id UUID NOT NULL REFERENCES public.daily_prompts(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    simplified TEXT NOT NULL,
    traditional TEXT NOT NULL,
    pinyin TEXT NOT NULL,
    english_meaning TEXT NOT NULL,
    simplified_meaning TEXT NOT NULL,
    traditional_meaning TEXT NOT NULL,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (btrim(simplified) <> '')
);

CREATE INDEX IF NOT EXISTS idx_prompt_posts_prompt_created
    ON public.prompt_posts (prompt_id, created_at DESC)
    WHERE deleted_at IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS idx_prompt_posts_one_per_prompt_user
    ON public.prompt_posts (prompt_id, user_id)
    WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS public.prompt_comments (
    id UUID PRIMARY KEY DEFAULT extensions.gen_random_uuid(),
    post_id UUID NOT NULL REFERENCES public.prompt_posts(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    simplified TEXT NOT NULL,
    traditional TEXT NOT NULL,
    pinyin TEXT NOT NULL,
    english_meaning TEXT NOT NULL,
    simplified_meaning TEXT NOT NULL,
    traditional_meaning TEXT NOT NULL,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (btrim(simplified) <> '')
);

CREATE INDEX IF NOT EXISTS idx_prompt_comments_post_created
    ON public.prompt_comments (post_id, created_at DESC)
    WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS public.prompt_reactions (
    id UUID PRIMARY KEY DEFAULT extensions.gen_random_uuid(),
    post_id UUID NOT NULL REFERENCES public.prompt_posts(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    emoji TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (post_id, user_id, emoji),
    CHECK (btrim(emoji) <> '')
);

CREATE INDEX IF NOT EXISTS idx_prompt_reactions_post_created
    ON public.prompt_reactions (post_id, created_at DESC);

DO $$
DECLARE
    table_record RECORD;
BEGIN
    FOR table_record IN
        SELECT table_name
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND column_name = 'updated_at'
        GROUP BY table_name
    LOOP
        EXECUTE format(
            'DROP TRIGGER IF EXISTS set_updated_at ON public.%I',
            table_record.table_name
        );
        EXECUTE format(
            'CREATE TRIGGER set_updated_at
             BEFORE UPDATE ON public.%I
             FOR EACH ROW EXECUTE FUNCTION public.set_updated_at()',
            table_record.table_name
        );
    END LOOP;
END;
$$;
