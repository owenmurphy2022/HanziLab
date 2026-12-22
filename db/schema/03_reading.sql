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
