-- ============================================================================
-- OASIS UNIVERSE IA v2026.1 — CORE PATCH (NO COPILOTS)
-- Migration idempotente pour business model + IA foundation
-- ============================================================================

-- ============================================================================
-- 1. MODULES CATALOG
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.modules_catalog (
  code text PRIMARY KEY,
  name text NOT NULL,
  category text NOT NULL, -- 'collaboration', 'projets', 'marketing', 'rh', 'legal', 'bi', 'commerce', 'ia_avancee'
  kind text NOT NULL CHECK (kind IN ('business', 'ia_skill', 'vertical')),
  description text,
  price_cents integer NOT NULL DEFAULT 0,
  icon text,
  is_active boolean NOT NULL DEFAULT true,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- RLS pour modules_catalog (lecture publique, écriture admin seulement)
ALTER TABLE public.modules_catalog ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public can read active modules" ON public.modules_catalog;
CREATE POLICY "Public can read active modules"
  ON public.modules_catalog FOR SELECT
  USING (is_active = true);

DROP POLICY IF EXISTS "Admins can manage catalog" ON public.modules_catalog;
CREATE POLICY "Admins can manage catalog"
  ON public.modules_catalog FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members om
      WHERE om.user_id = auth.uid()
      AND om.role IN ('owner', 'admin')
    )
  );

-- Index
CREATE INDEX IF NOT EXISTS idx_modules_catalog_category ON public.modules_catalog(category);
CREATE INDEX IF NOT EXISTS idx_modules_catalog_kind ON public.modules_catalog(kind);
CREATE INDEX IF NOT EXISTS idx_modules_catalog_is_active ON public.modules_catalog(is_active);

-- ============================================================================
-- 2. ORG MODULES (activation des modules par organisation)
-- ============================================================================

-- Table existe déjà dans 0014_missing_tables, on s'assure qu'elle est compatible
DO $$
BEGIN
  -- Vérifier si la table existe déjà
  IF NOT EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'org_modules') THEN
    CREATE TABLE public.org_modules (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      org_id uuid REFERENCES public.organisations(id) ON DELETE CASCADE NOT NULL,
      module_code text NOT NULL REFERENCES public.modules_catalog(code) ON DELETE CASCADE,
      activated_at timestamptz NOT NULL DEFAULT now(),
      by_user uuid REFERENCES auth.users(id),
      deactivated_at timestamptz,
      config jsonb DEFAULT '{}'::jsonb,
      UNIQUE(org_id, module_code)
    );
    
    ALTER TABLE public.org_modules ENABLE ROW LEVEL SECURITY;
    
    CREATE POLICY "Users can view their org modules"
      ON public.org_modules FOR SELECT
      USING (
        EXISTS (
          SELECT 1 FROM public.org_members om
          WHERE om.org_id = org_modules.org_id
          AND om.user_id = auth.uid()
          AND om.deleted_at IS NULL
        )
      );
    
    CREATE POLICY "Org admins can manage modules"
      ON public.org_modules FOR ALL
      USING (
        EXISTS (
          SELECT 1 FROM public.org_members om
          WHERE om.org_id = org_modules.org_id
          AND om.user_id = auth.uid()
          AND om.role IN ('owner', 'admin')
          AND om.deleted_at IS NULL
        )
      );
    
    CREATE INDEX idx_org_modules_org_id ON public.org_modules(org_id);
    CREATE INDEX idx_org_modules_module_code ON public.org_modules(module_code);
  END IF;
END$$;

-- ============================================================================
-- 3. AI CALLS LOG (journaux des appels IA - foundation)
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.ai_calls_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid REFERENCES public.organisations(id) ON DELETE CASCADE,
  user_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  module text NOT NULL,
  action text NOT NULL,
  prompt text,
  output text,
  latency_ms integer,
  success boolean NOT NULL DEFAULT false,
  reason text, -- 'ia_disabled', 'quota_exceeded', 'error', etc.
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- RLS pour ai_calls_log
ALTER TABLE public.ai_calls_log ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view org ai logs" ON public.ai_calls_log;
CREATE POLICY "Users can view org ai logs"
  ON public.ai_calls_log FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members om
      WHERE om.org_id = ai_calls_log.org_id
      AND om.user_id = auth.uid()
      AND om.deleted_at IS NULL
    )
  );

DROP POLICY IF EXISTS "Users can insert ai logs" ON public.ai_calls_log;
CREATE POLICY "Users can insert ai logs"
  ON public.ai_calls_log FOR INSERT
  WITH CHECK (user_id = auth.uid());

-- Index
CREATE INDEX IF NOT EXISTS idx_ai_calls_log_org_id ON public.ai_calls_log(org_id);
CREATE INDEX IF NOT EXISTS idx_ai_calls_log_user_id ON public.ai_calls_log(user_id);
CREATE INDEX IF NOT EXISTS idx_ai_calls_log_created_at ON public.ai_calls_log(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_ai_calls_log_module ON public.ai_calls_log(module);

-- ============================================================================
-- 4. ORG AI QUOTA (quotas IA mensuels par organisation)
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.org_ai_quota (
  org_id uuid PRIMARY KEY REFERENCES public.organisations(id) ON DELETE CASCADE,
  monthly_quota integer NOT NULL DEFAULT 5000,
  used_this_month integer NOT NULL DEFAULT 0,
  period_start date NOT NULL DEFAULT date_trunc('month', now())::date,
  last_reset_at timestamptz,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- RLS pour org_ai_quota
ALTER TABLE public.org_ai_quota ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Org members can view quota" ON public.org_ai_quota;
CREATE POLICY "Org members can view quota"
  ON public.org_ai_quota FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members om
      WHERE om.org_id = org_ai_quota.org_id
      AND om.user_id = auth.uid()
      AND om.deleted_at IS NULL
    )
  );

DROP POLICY IF EXISTS "Org admins can manage quota" ON public.org_ai_quota;
CREATE POLICY "Org admins can manage quota"
  ON public.org_ai_quota FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members om
      WHERE om.org_id = org_ai_quota.org_id
      AND om.user_id = auth.uid()
      AND om.role IN ('owner', 'admin')
      AND om.deleted_at IS NULL
    )
  );

-- ============================================================================
-- 5. SEED MINIMAL CATALOG
-- ============================================================================

-- Modules business
INSERT INTO public.modules_catalog (code, name, category, kind, description, price_cents, icon)
VALUES
  ('crm_core', 'CRM Core', 'collaboration', 'business', 'Gestion relation client complète avec pipeline de ventes', 1450, 'people'),
  ('stock_core', 'Stock Core', 'commerce', 'business', 'Gestion avancée des stocks et inventaires', 1900, 'inventory'),
  ('support_core', 'Support Core', 'collaboration', 'business', 'Service client et tickets de support', 1450, 'support_agent'),
  ('rh_core', 'RH Core', 'rh', 'business', 'Ressources humaines et gestion du personnel', 1450, 'badge'),
  ('finance_core', 'Finance Core', 'bi', 'business', 'Comptabilité et gestion financière avancée', 2900, 'account_balance'),
  ('workflow_core', 'Workflow Core', 'projets', 'business', 'Automatisation des processus métier', 1450, 'alt_route'),
  ('marketing_core', 'Marketing Core', 'marketing', 'business', 'Campagnes marketing et analytics', 1450, 'campaign'),
  ('projects_core', 'Projets Core', 'projets', 'business', 'Gestion de projets et tâches avancée', 1450, 'assignment')
ON CONFLICT (code) DO NOTHING;

-- Skills IA (foundation - non exposés en UI pour ce patch)
INSERT INTO public.modules_catalog (code, name, category, kind, description, price_cents, icon)
VALUES
  ('ia_generic_rag', 'IA RAG Générique', 'ia_avancee', 'ia_skill', 'Recherche et génération assistée par IA (RAG)', 799, 'psychology'),
  ('ia_generic_summarize', 'IA Résumé', 'ia_avancee', 'ia_skill', 'Résumés automatiques de documents et conversations', 599, 'summarize')
ON CONFLICT (code) DO NOTHING;

-- Packs verticaux
INSERT INTO public.modules_catalog (code, name, category, kind, description, price_cents, icon)
VALUES
  ('vertical_resto', 'Pack Restaurant', 'commerce', 'vertical', 'Solution complète pour restaurants et bars', 2999, 'restaurant'),
  ('vertical_auto', 'Pack Automobile', 'commerce', 'vertical', 'Gestion garage et concession auto', 2999, 'directions_car'),
  ('vertical_ecom', 'Pack E-commerce', 'commerce', 'vertical', 'Boutique en ligne complète avec paiements', 3999, 'shopping_cart')
ON CONFLICT (code) DO NOTHING;

-- ============================================================================
-- 6. FONCTION HELPER: Liste des modules actifs par org
-- ============================================================================

CREATE OR REPLACE FUNCTION public.get_org_active_modules(p_org_id uuid)
RETURNS TABLE (
  code text,
  name text,
  category text,
  kind text,
  price_cents integer,
  activated_at timestamptz
) LANGUAGE sql STABLE AS $$
  SELECT 
    mc.code,
    mc.name,
    mc.category,
    mc.kind,
    mc.price_cents,
    om.activated_at
  FROM public.org_modules om
  JOIN public.modules_catalog mc ON om.module_code = mc.code
  WHERE om.org_id = p_org_id
  AND om.deactivated_at IS NULL
  AND mc.is_active = true
  ORDER BY om.activated_at DESC;
$$;

-- ============================================================================
-- 7. TRIGGER: Auto-reset quotas IA mensuels
-- ============================================================================

CREATE OR REPLACE FUNCTION public.reset_ai_quota_if_needed()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  -- Si le mois actuel est différent du period_start, reset
  IF date_trunc('month', now())::date > NEW.period_start THEN
    NEW.used_this_month := 0;
    NEW.period_start := date_trunc('month', now())::date;
    NEW.last_reset_at := now();
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trigger_reset_ai_quota ON public.org_ai_quota;
CREATE TRIGGER trigger_reset_ai_quota
  BEFORE UPDATE ON public.org_ai_quota
  FOR EACH ROW
  EXECUTE FUNCTION public.reset_ai_quota_if_needed();

-- ============================================================================
-- 8. TRIGGER: Updated_at automatique
-- ============================================================================

CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trigger_modules_catalog_updated_at ON public.modules_catalog;
CREATE TRIGGER trigger_modules_catalog_updated_at
  BEFORE UPDATE ON public.modules_catalog
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trigger_org_ai_quota_updated_at ON public.org_ai_quota;
CREATE TRIGGER trigger_org_ai_quota_updated_at
  BEFORE UPDATE ON public.org_ai_quota
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

-- ============================================================================
-- FIN DU PATCH
-- ============================================================================
