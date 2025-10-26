-- ============================================================================
-- Oasis Universe IA v2026.1 - Core Patch (No Copilots)
-- Idempotent migration entry point.
-- The canonical SQL lives in supabase/sql to stay close to Supabase tooling,
-- this wrapper keeps the expected /sql path for manual psql execution
-- (psql -f sql/2026_01_oasis_universe_patch.sql).
-- ============================================================================

\ir supabase/sql/2026_01_oasis_universe_patch.sql

