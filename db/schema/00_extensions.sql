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
