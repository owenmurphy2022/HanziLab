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
