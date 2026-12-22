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
