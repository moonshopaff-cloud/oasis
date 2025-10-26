-- ============================================================================
-- OASIS v2025.11 - Migration 0014: Tables manquantes
-- Créées pour corriger les références dans les Edge Functions
-- ============================================================================

-- 1. Table invoices (factures)
-- Référencée par: insight_engine, legal_guardian, anomaly_detector
create table if not exists public.invoices (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade not null,
  invoice_number text unique not null,

  -- Montants
  total_amount numeric not null default 0,
  tax_amount numeric not null default 0,
  subtotal_amount numeric not null default 0,

  -- Statut
  status text not null default 'draft' check (status in ('draft', 'sent', 'paid', 'cancelled', 'overdue')),
  payment_status text not null default 'pending' check (payment_status in ('pending', 'partial', 'paid', 'refunded')),

  -- Dates
  issue_date timestamptz not null default now(),
  due_date timestamptz,
  paid_at timestamptz,

  -- Métadonnées
  metadata jsonb default '{}'::jsonb,
  notes text,

  -- Audit
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- Index pour invoices
create index if not exists idx_invoices_org_id on public.invoices(org_id);
create index if not exists idx_invoices_status on public.invoices(status);
create index if not exists idx_invoices_created_at on public.invoices(created_at desc);
create index if not exists idx_invoices_invoice_number on public.invoices(invoice_number);

-- RLS pour invoices
alter table public.invoices enable row level security;

create policy "Users can view their org invoices"
  on public.invoices for select
  using (
    exists (
      select 1 from public.org_members
      where org_members.org_id = invoices.org_id
      and org_members.user_id = auth.uid()
      and org_members.deleted_at is null
    )
  );

create policy "Admins can manage invoices"
  on public.invoices for all
  using (
    exists (
      select 1 from public.org_members
      where org_members.org_id = invoices.org_id
      and org_members.user_id = auth.uid()
      and org_members.role in ('owner', 'admin')
      and org_members.deleted_at is null
    )
  );

-- 2. Table org_modules (modules d'organisation)
-- Référencée par: insight_engine
create table if not exists public.org_modules (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade not null,

  -- Identifiant module
  module_name text not null,
  module_type text not null check (module_type in ('core', 'addon', 'integration', 'custom')),

  -- Activation
  is_active boolean not null default true,
  activated_at timestamptz,
  deactivated_at timestamptz,

  -- Configuration
  config jsonb default '{}'::jsonb,
  settings jsonb default '{}'::jsonb,

  -- Métriques usage
  usage_count integer not null default 0,
  last_used_at timestamptz,

  -- Prix
  monthly_price numeric not null default 0,

  -- Audit
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,

  -- Contrainte unique
  unique(org_id, module_name)
);

-- Index pour org_modules
create index if not exists idx_org_modules_org_id on public.org_modules(org_id);
create index if not exists idx_org_modules_module_name on public.org_modules(module_name);
create index if not exists idx_org_modules_is_active on public.org_modules(is_active);

-- RLS pour org_modules
alter table public.org_modules enable row level security;

create policy "Users can view their org modules"
  on public.org_modules for select
  using (
    exists (
      select 1 from public.org_members
      where org_members.org_id = org_modules.org_id
      and org_members.user_id = auth.uid()
      and org_members.deleted_at is null
    )
  );

create policy "Admins can manage modules"
  on public.org_modules for all
  using (
    exists (
      select 1 from public.org_members
      where org_members.org_id = org_modules.org_id
      and org_members.user_id = auth.uid()
      and org_members.role in ('owner', 'admin')
      and org_members.deleted_at is null
    )
  );

-- 3. Table user_consents (consentements RGPD)
-- Référencée par: legal_guardian
create table if not exists public.user_consents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  org_id uuid references public.organisations(id) on delete cascade,

  -- Type de consentement
  consent_type text not null check (consent_type in ('marketing', 'analytics', 'cookies', 'data_processing', 'third_party', 'newsletter')),

  -- Statut
  is_consented boolean not null default false,

  -- Dates
  consented_at timestamptz,
  revoked_at timestamptz,
  expires_at timestamptz,

  -- Source et détails
  consent_source text, -- 'signup', 'settings', 'popup', etc.
  ip_address inet,
  user_agent text,

  -- Métadonnées
  metadata jsonb default '{}'::jsonb,

  -- Audit
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Index pour user_consents
create index if not exists idx_user_consents_user_id on public.user_consents(user_id);
create index if not exists idx_user_consents_consent_type on public.user_consents(consent_type);
create index if not exists idx_user_consents_is_consented on public.user_consents(is_consented);
create index if not exists idx_user_consents_expires_at on public.user_consents(expires_at);

-- RLS pour user_consents
alter table public.user_consents enable row level security;

create policy "Users can view their own consents"
  on public.user_consents for select
  using (auth.uid() = user_id);

create policy "Users can manage their own consents"
  on public.user_consents for all
  using (auth.uid() = user_id);

create policy "Org admins can view org member consents"
  on public.user_consents for select
  using (
    exists (
      select 1 from public.org_members om1
      join public.org_members om2 on om1.org_id = om2.org_id
      where om1.user_id = auth.uid()
      and om1.role in ('owner', 'admin')
      and om2.user_id = user_consents.user_id
      and om1.deleted_at is null
      and om2.deleted_at is null
    )
  );

-- 4. Ajouter colonne last_activity_at à org_members
-- Nécessaire pour client_retention
alter table public.org_members
add column if not exists last_activity_at timestamptz default now();

-- Créer index pour performance
create index if not exists idx_org_members_last_activity_at
on public.org_members(last_activity_at);

-- 5. Fonction pour mettre à jour updated_at automatiquement
create or replace function update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

-- Trigger pour invoices
drop trigger if exists update_invoices_updated_at on public.invoices;
create trigger update_invoices_updated_at
  before update on public.invoices
  for each row
  execute function update_updated_at_column();

-- Trigger pour org_modules
drop trigger if exists update_org_modules_updated_at on public.org_modules;
create trigger update_org_modules_updated_at
  before update on public.org_modules
  for each row
  execute function update_updated_at_column();

-- Trigger pour user_consents
drop trigger if exists update_user_consents_updated_at on public.user_consents;
create trigger update_user_consents_updated_at
  before update on public.user_consents
  for each row
  execute function update_updated_at_column();

-- ============================================================================
-- FIN Migration 0014
-- ============================================================================
