-- ============================================================================
-- OASIS 2026 - AI Quota & Logging Tables
-- Migration: 20251025000000_ai_quota_and_logging.sql
-- ============================================================================

-- Table: org_ai_quota
-- Tracks monthly AI usage quota per organization
CREATE TABLE IF NOT EXISTS public.org_ai_quota (
  org_id uuid PRIMARY KEY REFERENCES public.organisations(id) ON DELETE CASCADE,
  monthly_quota integer NOT NULL DEFAULT 5000,
  used_this_month integer NOT NULL DEFAULT 0,
  reset_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT org_ai_quota_quota_positive CHECK (monthly_quota >= 0),
  CONSTRAINT org_ai_quota_used_positive CHECK (used_this_month >= 0),
  CONSTRAINT org_ai_quota_used_lte_quota CHECK (used_this_month <= monthly_quota)
);

CREATE INDEX IF NOT EXISTS idx_org_ai_quota_org_id ON public.org_ai_quota(org_id);
CREATE INDEX IF NOT EXISTS idx_org_ai_quota_reset_at ON public.org_ai_quota(reset_at) WHERE reset_at IS NOT NULL;

COMMENT ON TABLE public.org_ai_quota IS 'Monthly AI quota tracking per organization';
COMMENT ON COLUMN public.org_ai_quota.monthly_quota IS 'Maximum AI calls allowed per month';
COMMENT ON COLUMN public.org_ai_quota.used_this_month IS 'Number of AI calls used this month';
COMMENT ON COLUMN public.org_ai_quota.reset_at IS 'When the quota was last reset';

-- Table: ai_calls_log
-- Detailed logging of all AI proxy calls
CREATE TABLE IF NOT EXISTS public.ai_calls_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid NOT NULL REFERENCES public.organisations(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  module text NOT NULL,
  action text NOT NULL,
  prompt text,
  output text,
  success boolean NOT NULL DEFAULT false,
  reason text,
  latency_ms integer,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_ai_calls_log_org_id ON public.ai_calls_log(org_id);
CREATE INDEX IF NOT EXISTS idx_ai_calls_log_user_id ON public.ai_calls_log(user_id);
CREATE INDEX IF NOT EXISTS idx_ai_calls_log_created_at ON public.ai_calls_log(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_ai_calls_log_module_action ON public.ai_calls_log(module, action);
CREATE INDEX IF NOT EXISTS idx_ai_calls_log_success ON public.ai_calls_log(success);

COMMENT ON TABLE public.ai_calls_log IS 'Audit log of all AI proxy calls';
COMMENT ON COLUMN public.ai_calls_log.module IS 'AI module name (e.g., chat, vision, nlp)';
COMMENT ON COLUMN public.ai_calls_log.action IS 'AI action name (e.g., complete, analyze)';
COMMENT ON COLUMN public.ai_calls_log.prompt IS 'Input payload JSON string';
COMMENT ON COLUMN public.ai_calls_log.output IS 'Response payload JSON string';
COMMENT ON COLUMN public.ai_calls_log.success IS 'Whether the AI call succeeded';
COMMENT ON COLUMN public.ai_calls_log.reason IS 'Reason for failure if unsuccessful';
COMMENT ON COLUMN public.ai_calls_log.latency_ms IS 'Round-trip latency in milliseconds';
COMMENT ON COLUMN public.ai_calls_log.metadata IS 'Additional metadata (status codes, etc)';

-- Function: consume_ai_quota
-- Atomically consume AI quota with pessimistic locking
CREATE OR REPLACE FUNCTION public.consume_ai_quota(p_org_id uuid, p_used integer)
RETURNS TABLE (
  org_id uuid,
  monthly_quota integer,
  used_this_month integer
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_quota record;
BEGIN
  -- Validate input
  IF p_used <= 0 THEN
    RAISE EXCEPTION 'Invalid usage increment (must be > 0)';
  END IF;

  -- Pessimistic lock to avoid race conditions
  SELECT *
  INTO v_quota
  FROM public.org_ai_quota
  WHERE org_ai_quota.org_id = p_org_id
  FOR UPDATE;

  -- Create quota row if it doesn't exist
  IF NOT FOUND THEN
    INSERT INTO public.org_ai_quota (org_id)
    VALUES (p_org_id)
    RETURNING *
    INTO v_quota;
  END IF;

  -- Check if quota would be exceeded
  IF v_quota.used_this_month + p_used > v_quota.monthly_quota THEN
    RAISE EXCEPTION 'quota exceeded'
      USING HINT = 'Monthly quota limit exceeded';
  END IF;

  -- Update usage
  UPDATE public.org_ai_quota
  SET used_this_month = v_quota.used_this_month + p_used,
      updated_at = now()
  WHERE org_ai_quota.org_id = p_org_id
  RETURNING org_ai_quota.org_id, org_ai_quota.monthly_quota, org_ai_quota.used_this_month
  INTO v_quota;

  RETURN QUERY SELECT v_quota.org_id, v_quota.monthly_quota, v_quota.used_this_month;
END;
$$;

COMMENT ON FUNCTION public.consume_ai_quota(uuid, integer) IS
  'Consume p_used AI actions transactionally with FOR UPDATE. Raises exception if quota exceeded.';

-- RLS Policies for org_ai_quota
ALTER TABLE public.org_ai_quota ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS org_ai_quota_select ON public.org_ai_quota;
CREATE POLICY org_ai_quota_select
  ON public.org_ai_quota
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1
      FROM public.org_members om
      WHERE om.org_id = org_ai_quota.org_id
        AND om.user_id = auth.uid()
        AND om.status = 'active'
    )
  );

DROP POLICY IF EXISTS org_ai_quota_update ON public.org_ai_quota;
CREATE POLICY org_ai_quota_update
  ON public.org_ai_quota
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1
      FROM public.org_members om
      WHERE om.org_id = org_ai_quota.org_id
        AND om.user_id = auth.uid()
        AND om.role IN ('owner', 'admin')
        AND om.status = 'active'
    )
  );

-- RLS Policies for ai_calls_log
ALTER TABLE public.ai_calls_log ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS ai_calls_log_select ON public.ai_calls_log;
CREATE POLICY ai_calls_log_select
  ON public.ai_calls_log
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1
      FROM public.org_members om
      WHERE om.org_id = ai_calls_log.org_id
        AND om.user_id = auth.uid()
        AND om.status = 'active'
    )
  );

DROP POLICY IF EXISTS ai_calls_log_insert ON public.ai_calls_log;
CREATE POLICY ai_calls_log_insert
  ON public.ai_calls_log
  FOR INSERT
  WITH CHECK (
    auth.role() = 'service_role'
    OR (user_id = auth.uid())
  );

-- Grant permissions
GRANT SELECT ON public.org_ai_quota TO authenticated;
GRANT UPDATE ON public.org_ai_quota TO authenticated;
GRANT SELECT, INSERT ON public.ai_calls_log TO authenticated;
GRANT EXECUTE ON FUNCTION public.consume_ai_quota(uuid, integer) TO authenticated;
