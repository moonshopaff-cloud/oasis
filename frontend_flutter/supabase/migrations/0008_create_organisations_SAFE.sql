-- ============================================================================
-- OASIS - Migration 0008 SAFE: Create organisations table
-- ============================================================================
-- Version sécurisée qui supprime les tables existantes si nécessaire
-- ============================================================================

-- Supprimer les policies existantes d'abord (si elles existent)
DROP POLICY IF EXISTS "Users can view their own organisations" ON public.organisations;
DROP POLICY IF EXISTS "Owners can manage their organisations" ON public.organisations;
DROP POLICY IF EXISTS "Users can view their org members" ON public.org_members;
DROP POLICY IF EXISTS "Admins can manage org members" ON public.org_members;
DROP POLICY IF EXISTS "Users can view their org clients" ON public.clients;
DROP POLICY IF EXISTS "Users can manage their org clients" ON public.clients;

-- Supprimer les triggers existants
DROP TRIGGER IF EXISTS update_organisations_updated_at ON public.organisations;
DROP TRIGGER IF EXISTS update_org_members_updated_at ON public.org_members;
DROP TRIGGER IF EXISTS update_clients_updated_at ON public.clients;

-- Supprimer les tables dans le bon ordre (dépendances d'abord)
DROP TABLE IF EXISTS public.clients CASCADE;
DROP TABLE IF EXISTS public.org_members CASCADE;
DROP TABLE IF EXISTS public.organisations CASCADE;

-- Créer la table organisations
CREATE TABLE public.organisations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),

  -- Basic info
  name text NOT NULL,
  siret text,
  vat_number text,
  address jsonb,

  -- Settings
  currency text NOT NULL DEFAULT 'EUR',
  locale text DEFAULT 'fr',
  timezone text DEFAULT 'Europe/Paris',
  legal_mentions text,

  -- Owner
  owner_user_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,

  -- Preferences
  notify_critical_events boolean DEFAULT true,
  ai_automation_enabled boolean DEFAULT false,

  -- Metadata (peut stocker plan, status, quotas si nécessaire)
  metadata jsonb DEFAULT '{}'::jsonb,

  -- Audit
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

-- Créer la table org_members
CREATE TABLE public.org_members (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid REFERENCES public.organisations(id) ON DELETE CASCADE NOT NULL,
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,

  -- Role & status
  role text NOT NULL DEFAULT 'member' CHECK (role IN ('owner', 'admin', 'manager', 'member', 'guest')),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'suspended', 'removed')),

  -- Activity
  last_activity_at timestamptz DEFAULT now(),

  -- Audit
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,

  -- Unique constraint
  UNIQUE(org_id, user_id)
);

-- Créer la table clients
CREATE TABLE public.clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id uuid REFERENCES public.organisations(id) ON DELETE CASCADE NOT NULL,

  -- Client info
  company_name text,
  contact_name text,
  email text,
  phone text,
  address text,

  -- Metadata
  metadata jsonb DEFAULT '{}'::jsonb,

  -- Audit
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

-- Indexes pour organisations
CREATE INDEX idx_organisations_owner_user_id ON public.organisations(owner_user_id);

-- Indexes pour org_members
CREATE INDEX idx_org_members_org_id ON public.org_members(org_id);
CREATE INDEX idx_org_members_user_id ON public.org_members(user_id);
CREATE INDEX idx_org_members_role ON public.org_members(role);
CREATE INDEX idx_org_members_status ON public.org_members(status);

-- Indexes pour clients
CREATE INDEX idx_clients_org_id ON public.clients(org_id);
CREATE INDEX idx_clients_email ON public.clients(email);

-- Activer RLS
ALTER TABLE public.organisations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.org_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clients ENABLE ROW LEVEL SECURITY;

-- Policies pour organisations
CREATE POLICY "Users can view their own organisations"
  ON public.organisations FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members
      WHERE org_members.org_id = organisations.id
      AND org_members.user_id = auth.uid()
      AND org_members.deleted_at IS NULL
    )
  );

CREATE POLICY "Owners can manage their organisations"
  ON public.organisations FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members
      WHERE org_members.org_id = organisations.id
      AND org_members.user_id = auth.uid()
      AND org_members.role = 'owner'
      AND org_members.deleted_at IS NULL
    )
  );

-- Policies pour org_members
CREATE POLICY "Users can view their org members"
  ON public.org_members FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members om
      WHERE om.org_id = org_members.org_id
      AND om.user_id = auth.uid()
      AND om.deleted_at IS NULL
    )
  );

CREATE POLICY "Admins can manage org members"
  ON public.org_members FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members om
      WHERE om.org_id = org_members.org_id
      AND om.user_id = auth.uid()
      AND om.role IN ('owner', 'admin')
      AND om.deleted_at IS NULL
    )
  );

-- Policies pour clients
CREATE POLICY "Users can view their org clients"
  ON public.clients FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members
      WHERE org_members.org_id = clients.org_id
      AND org_members.user_id = auth.uid()
      AND org_members.deleted_at IS NULL
    )
  );

CREATE POLICY "Users can manage their org clients"
  ON public.clients FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.org_members
      WHERE org_members.org_id = clients.org_id
      AND org_members.user_id = auth.uid()
      AND org_members.deleted_at IS NULL
    )
  );

-- Fonction pour updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers
CREATE TRIGGER update_organisations_updated_at
  BEFORE UPDATE ON public.organisations
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_org_members_updated_at
  BEFORE UPDATE ON public.org_members
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_clients_updated_at
  BEFORE UPDATE ON public.clients
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- FIN Migration 0008 SAFE
-- ============================================================================
