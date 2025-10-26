-- ============================================================================
-- OASIS v2025.11 - Migration 0014 SAFE: Tables manquantes
-- ============================================================================
-- Version sécurisée qui supprime les tables existantes si nécessaire
-- ============================================================================

-- Supprimer les tables directement avec CASCADE
-- CASCADE supprimera automatiquement les policies, triggers, indexes, etc.
DROP TABLE IF EXISTS public.user_consents CASCADE;
DROP TABLE IF EXISTS public.org_modules CASCADE;
DROP TABLE IF EXISTS public.invoices CASCADE;

-- ============================================================================
-- 1. Table invoices (factures)
-- ============================================================================

CREATE TABLE public.invoices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid REFERENCES public.organisations(id) ON DELETE CASCADE NOT NULL,
  invoice_number text UNIQUE NOT NULL,

  -- Montants
  total_amount numeric NOT NULL DEFAULT 0,
  tax_amount numeric NOT NULL DEFAULT 0,
  subtotal_amount numeric NOT NULL DEFAULT 0,

  -- Statut
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'sent', 'paid', 'cancelled', 'overdue')),
  payment_status text NOT NULL DEFAULT 'pending' CHECK (payment_status IN ('pending', 'partial', 'paid', 'refunded')),

  -- Dates
  issue_date timestamptz NOT NULL DEFAULT now(),
  due_date timestamptz,
  paid_at timestamptz,

  -- Métadonnées
  metadata jsonb DEFAULT '{}'::jsonb,
  notes text,

  -- Audit
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

-- Index pour invoices
CREATE INDEX idx_invoices_org_id ON public.invoices(org_id);
CREATE INDEX idx_invoices_status ON public.invoices(status);
CREATE INDEX idx_invoices_created_at ON public.invoices(created_at DESC);
CREATE INDEX idx_invoices_invoice_number ON public.invoices(invoice_number);

-- RLS pour invoices
ALTER TABLE public.invoices ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their org invoices"
  ON public.invoices FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members
      WHERE org_members.org_id = invoices.org_id
      AND org_members.user_id = auth.uid()
      AND org_members.deleted_at IS NULL
    )
  );

CREATE POLICY "Admins can manage invoices"
  ON public.invoices FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members
      WHERE org_members.org_id = invoices.org_id
      AND org_members.user_id = auth.uid()
      AND org_members.role IN ('owner', 'admin')
      AND org_members.deleted_at IS NULL
    )
  );

-- ============================================================================
-- 2. Table org_modules (modules d'organisation)
-- ============================================================================

CREATE TABLE public.org_modules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid REFERENCES public.organisations(id) ON DELETE CASCADE NOT NULL,

  -- Identifiant module
  module_name text NOT NULL,
  module_type text NOT NULL CHECK (module_type IN ('core', 'addon', 'integration', 'custom')),

  -- Activation
  is_active boolean NOT NULL DEFAULT true,
  activated_at timestamptz,
  deactivated_at timestamptz,

  -- Configuration
  config jsonb DEFAULT '{}'::jsonb,
  settings jsonb DEFAULT '{}'::jsonb,

  -- Métriques usage
  usage_count integer NOT NULL DEFAULT 0,
  last_used_at timestamptz,

  -- Prix
  monthly_price numeric NOT NULL DEFAULT 0,

  -- Audit
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,

  -- Contrainte unique
  UNIQUE(org_id, module_name)
);

-- Index pour org_modules
CREATE INDEX idx_org_modules_org_id ON public.org_modules(org_id);
CREATE INDEX idx_org_modules_module_name ON public.org_modules(module_name);
CREATE INDEX idx_org_modules_is_active ON public.org_modules(is_active);

-- RLS pour org_modules
ALTER TABLE public.org_modules ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their org modules"
  ON public.org_modules FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members
      WHERE org_members.org_id = org_modules.org_id
      AND org_members.user_id = auth.uid()
      AND org_members.deleted_at IS NULL
    )
  );

CREATE POLICY "Admins can manage modules"
  ON public.org_modules FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members
      WHERE org_members.org_id = org_modules.org_id
      AND org_members.user_id = auth.uid()
      AND org_members.role IN ('owner', 'admin')
      AND org_members.deleted_at IS NULL
    )
  );

-- ============================================================================
-- 3. Table user_consents (consentements RGPD)
-- ============================================================================

CREATE TABLE public.user_consents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  org_id uuid REFERENCES public.organisations(id) ON DELETE CASCADE,

  -- Type de consentement
  consent_type text NOT NULL CHECK (consent_type IN ('marketing', 'analytics', 'cookies', 'data_processing', 'third_party', 'newsletter')),

  -- Statut
  is_consented boolean NOT NULL DEFAULT false,

  -- Dates
  consented_at timestamptz,
  revoked_at timestamptz,
  expires_at timestamptz,

  -- Source et détails
  consent_source text,
  ip_address inet,
  user_agent text,

  -- Métadonnées
  metadata jsonb DEFAULT '{}'::jsonb,

  -- Audit
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  -- Contrainte unique (IMPORTANT pour le script seed)
  UNIQUE(user_id, consent_type)
);

-- Index pour user_consents
CREATE INDEX idx_user_consents_user_id ON public.user_consents(user_id);
CREATE INDEX idx_user_consents_consent_type ON public.user_consents(consent_type);
CREATE INDEX idx_user_consents_is_consented ON public.user_consents(is_consented);
CREATE INDEX idx_user_consents_expires_at ON public.user_consents(expires_at);

-- RLS pour user_consents
ALTER TABLE public.user_consents ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own consents"
  ON public.user_consents FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can manage their own consents"
  ON public.user_consents FOR ALL
  USING (auth.uid() = user_id);

CREATE POLICY "Org admins can view org member consents"
  ON public.user_consents FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members om1
      JOIN public.org_members om2 ON om1.org_id = om2.org_id
      WHERE om1.user_id = auth.uid()
      AND om1.role IN ('owner', 'admin')
      AND om2.user_id = user_consents.user_id
      AND om1.deleted_at IS NULL
      AND om2.deleted_at IS NULL
    )
  );

-- ============================================================================
-- 4. Fonction pour updated_at
-- ============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- 5. Triggers
-- ============================================================================

CREATE TRIGGER update_invoices_updated_at
  BEFORE UPDATE ON public.invoices
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_org_modules_updated_at
  BEFORE UPDATE ON public.org_modules
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_consents_updated_at
  BEFORE UPDATE ON public.user_consents
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- FIN Migration 0014 SAFE
-- ============================================================================
