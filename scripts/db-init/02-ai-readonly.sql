-- =============================================================================
-- AI read-only role
-- =============================================================================
-- The AI Debug Gateway connects as `ai_readonly`. Grant SELECT on application
-- schemas, never DML/DDL. Sensitive columns must be excluded from this role
-- via column-level grants or views in your migrations.
-- =============================================================================

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ai_readonly') THEN
    -- Default password matches DATABASE_URL_READONLY in .env.example.
    -- Override in real environments via ALTER ROLE … WITH PASSWORD '…'.
    CREATE ROLE ai_readonly LOGIN PASSWORD 'change-me-readonly';
  END IF;
END
$$;

GRANT CONNECT ON DATABASE app TO ai_readonly;
GRANT USAGE ON SCHEMA public TO ai_readonly;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO ai_readonly;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA public TO ai_readonly;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT ON TABLES TO ai_readonly;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT ON SEQUENCES TO ai_readonly;

-- Tight per-session safety for the AI role.
ALTER ROLE ai_readonly SET statement_timeout = '5s';
ALTER ROLE ai_readonly SET idle_in_transaction_session_timeout = '10s';
ALTER ROLE ai_readonly SET lock_timeout = '2s';
ALTER ROLE ai_readonly SET default_transaction_read_only = on;
