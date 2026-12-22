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
