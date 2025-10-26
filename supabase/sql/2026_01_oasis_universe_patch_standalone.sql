-- =====================================================
-- Oasis Universe IA v2026.1 — Migration Standalone
-- (Sans dépendances Supabase Auth)
-- =====================================================

-- 1. modules_catalog (déjà créée, on la garde)
-- Pas de modifications nécessaires

-- 2. org_modules (sans référence auth.users)
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'org_modules') THEN
    CREATE TABLE public.org_modules (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      org_id uuid REFERENCES public.organisations(id) ON DELETE CASCADE NOT NULL,
      module_code text NOT NULL REFERENCES public.modules_catalog(code) ON DELETE CASCADE,
      activated_at timestamptz NOT NULL DEFAULT now(),
      by_user uuid,  -- Pas de FK vers auth.users pour l'instant
      deactivated_at timestamptz,
      checkout_session_id text,
      config jsonb DEFAULT '{}'::jsonb,
      UNIQUE(org_id, module_code)
    );
    
    CREATE INDEX idx_org_modules_org ON public.org_modules(org_id);
    CREATE INDEX idx_org_modules_code ON public.org_modules(module_code);
    CREATE INDEX idx_org_modules_active ON public.org_modules(org_id, module_code) WHERE deactivated_at IS NULL;
  END IF;
END $$;

-- RLS pour org_modules
ALTER TABLE public.org_modules ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Org members can view org modules" ON public.org_modules;
CREATE POLICY "Org members can view org modules"
  ON public.org_modules FOR SELECT
  USING (true);  -- Simplified pour standalone

DROP POLICY IF EXISTS "Org admins can activate modules" ON public.org_modules;
CREATE POLICY "Org admins can activate modules"
  ON public.org_modules FOR INSERT
  WITH CHECK (true);  -- Simplified pour standalone

-- 3. ai_calls_log (sans référence auth.users)
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'ai_calls_log') THEN
    CREATE TABLE public.ai_calls_log (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      org_id uuid REFERENCES public.organisations(id) ON DELETE SET NULL,
      user_id uuid,  -- Pas de FK vers auth.users
      module text NOT NULL,
      action text NOT NULL,
      success boolean NOT NULL DEFAULT false,
      reason text,
      latency_ms integer,
      created_at timestamptz NOT NULL DEFAULT now()
    );
    
    CREATE INDEX idx_ai_calls_org ON public.ai_calls_log(org_id);
    CREATE INDEX idx_ai_calls_created ON public.ai_calls_log(created_at DESC);
    CREATE INDEX idx_ai_calls_module ON public.ai_calls_log(module);
  END IF;
END $$;

-- RLS pour ai_calls_log
ALTER TABLE public.ai_calls_log ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Org members can view org AI logs" ON public.ai_calls_log;
CREATE POLICY "Org members can view org AI logs"
  ON public.ai_calls_log FOR SELECT
  USING (true);  -- Simplified

DROP POLICY IF EXISTS "Service role can insert AI logs" ON public.ai_calls_log;
CREATE POLICY "Service role can insert AI logs"
  ON public.ai_calls_log FOR INSERT
  WITH CHECK (true);  -- Simplified

-- 4. org_ai_quota
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'org_ai_quota') THEN
    CREATE TABLE public.org_ai_quota (
      org_id uuid PRIMARY KEY REFERENCES public.organisations(id) ON DELETE CASCADE,
      monthly_quota integer NOT NULL DEFAULT 5000,
      used_this_month integer NOT NULL DEFAULT 0,
      reset_at timestamptz DEFAULT date_trunc('month', now() + interval '1 month'),
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz NOT NULL DEFAULT now()
    );
    
    CREATE INDEX idx_org_ai_quota_reset ON public.org_ai_quota(reset_at);
  END IF;
END $$;

-- RLS pour org_ai_quota
ALTER TABLE public.org_ai_quota ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Org members can view quota" ON public.org_ai_quota;
CREATE POLICY "Org members can view quota"
  ON public.org_ai_quota FOR SELECT
  USING (true);  -- Simplified

DROP POLICY IF EXISTS "System can update quota" ON public.org_ai_quota;
CREATE POLICY "System can update quota"
  ON public.org_ai_quota FOR UPDATE
  USING (true);  -- Simplified

-- 5. Helper function get_org_active_modules
CREATE OR REPLACE FUNCTION public.get_org_active_modules(p_org_id uuid)
RETURNS TABLE(
  code text,
  name text,
  kind text,
  price_cents integer,
  activated_at timestamptz
) 
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    mc.code,
    mc.name,
    mc.kind,
    mc.price_cents,
    om.activated_at
  FROM public.org_modules om
  JOIN public.modules_catalog mc ON om.module_code = mc.code
  WHERE om.org_id = p_org_id
    AND om.deactivated_at IS NULL
  ORDER BY om.activated_at DESC;
END;
$$;

-- 6. Trigger auto-reset quotas mensuels
CREATE OR REPLACE FUNCTION public.reset_monthly_ai_quota()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.reset_at <= now() THEN
    NEW.used_this_month := 0;
    NEW.reset_at := date_trunc('month', now() + interval '1 month');
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trigger_reset_ai_quota ON public.org_ai_quota;
CREATE TRIGGER trigger_reset_ai_quota
  BEFORE UPDATE ON public.org_ai_quota
  FOR EACH ROW
  EXECUTE FUNCTION public.reset_monthly_ai_quota();

-- 7. Seed modules_catalog (idempotent avec ON CONFLICT)
INSERT INTO public.modules_catalog (code, name, kind, price_cents, description, is_active) VALUES
  ('crm_core', 'CRM Core', 'business', 1450, 'Gestion clients, contacts, opportunités', true),
  ('stock_core', 'Stock Core', 'business', 1450, 'Gestion stocks, inventaire, mouvements', true),
  ('factures_core', 'Factures Core', 'business', 1450, 'Facturation, devis, commandes', true),
  ('docs_core', 'Docs Core', 'business', 1850, 'Gestion documentaire avancée', true),
  ('kanban_core', 'Kanban Core', 'business', 1250, 'Tableaux Kanban, tâches, projets', true),
  ('tickets_core', 'Tickets Core', 'business', 1650, 'Support client, ticketing', true),
  ('rdv_core', 'RDV Core', 'business', 1450, 'Gestion rendez-vous, calendrier', true),
  ('paiements_core', 'Paiements Core', 'business', 2900, 'Paiements en ligne, Stripe', true),
  
  ('ia_generic_rag', 'IA Generic RAG', 'ia_skill', 599, 'Recherche sémantique générique', true),
  ('ia_generic_summarize', 'IA Generic Summarize', 'ia_skill', 699, 'Résumé automatique de textes', true),
  
  ('vertical_resto', 'Pack Restaurant', 'vertical', 2999, 'Menu, tables, réservations, cuisine', true),
  ('vertical_auto', 'Pack Automobile', 'vertical', 3999, 'Garage, interventions, pièces', true),
  ('vertical_ecom', 'Pack E-commerce', 'vertical', 3499, 'Boutique en ligne, catalogue', true)
ON CONFLICT (code) DO NOTHING;

-- Vérification finale
DO $$
DECLARE
  module_count integer;
BEGIN
  SELECT COUNT(*) INTO module_count FROM public.modules_catalog WHERE is_active = true;
  RAISE NOTICE 'Migration v2026.1 terminée: % modules actifs', module_count;
END $$;
