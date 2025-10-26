-- ============================================================================
-- OASIS - Migration 0008: Create organisations table
-- ============================================================================
-- This migration creates the core organisations table
-- ============================================================================

-- Create organisations table
create table if not exists public.organisations (
  id uuid primary key default gen_random_uuid(),

  -- Basic info
  name text not null,
  siret text,
  vat_number text,
  address jsonb,

  -- Settings
  currency text not null default 'EUR',
  locale text default 'fr',
  timezone text default 'Europe/Paris',
  legal_mentions text,

  -- Owner
  owner_user_id uuid references auth.users(id) on delete set null,

  -- Preferences
  notify_critical_events boolean default true,
  ai_automation_enabled boolean default false,

  -- Metadata (peut stocker plan, status, quotas si nécessaire)
  metadata jsonb default '{}'::jsonb,

  -- Audit
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- Create org_members table
create table if not exists public.org_members (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade not null,
  user_id uuid references auth.users(id) on delete cascade not null,

  -- Role & status
  role text not null default 'member' check (role in ('owner', 'admin', 'manager', 'member', 'guest')),
  status text not null default 'pending' check (status in ('pending', 'active', 'suspended', 'removed')),

  -- Activity
  last_activity_at timestamptz default now(),

  -- Audit
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,

  -- Unique constraint
  unique(org_id, user_id)
);

-- Create clients table
create table if not exists public.clients (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade not null,

  -- Client info
  company_name text,
  contact_name text,
  email text,
  phone text,
  address text,

  -- Metadata
  metadata jsonb default '{}'::jsonb,

  -- Audit
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- Indexes for organisations
create index if not exists idx_organisations_owner_user_id on public.organisations(owner_user_id);

-- Indexes for org_members
create index if not exists idx_org_members_org_id on public.org_members(org_id);
create index if not exists idx_org_members_user_id on public.org_members(user_id);
create index if not exists idx_org_members_role on public.org_members(role);
create index if not exists idx_org_members_status on public.org_members(status);

-- Indexes for clients
create index if not exists idx_clients_org_id on public.clients(org_id);
create index if not exists idx_clients_email on public.clients(email);

-- RLS for organisations
alter table public.organisations enable row level security;

create policy "Users can view their own organisations"
  on public.organisations for select
  using (
    exists (
      select 1 from public.org_members
      where org_members.org_id = organisations.id
      and org_members.user_id = auth.uid()
      and org_members.deleted_at is null
    )
  );

create policy "Owners can manage their organisations"
  on public.organisations for all
  using (
    exists (
      select 1 from public.org_members
      where org_members.org_id = organisations.id
      and org_members.user_id = auth.uid()
      and org_members.role = 'owner'
      and org_members.deleted_at is null
    )
  );

-- RLS for org_members
alter table public.org_members enable row level security;

create policy "Users can view their org members"
  on public.org_members for select
  using (
    exists (
      select 1 from public.org_members om
      where om.org_id = org_members.org_id
      and om.user_id = auth.uid()
      and om.deleted_at is null
    )
  );

create policy "Admins can manage org members"
  on public.org_members for all
  using (
    exists (
      select 1 from public.org_members om
      where om.org_id = org_members.org_id
      and om.user_id = auth.uid()
      and om.role in ('owner', 'admin')
      and om.deleted_at is null
    )
  );

-- RLS for clients
alter table public.clients enable row level security;

create policy "Users can view their org clients"
  on public.clients for select
  using (
    exists (
      select 1 from public.org_members
      where org_members.org_id = clients.org_id
      and org_members.user_id = auth.uid()
      and org_members.deleted_at is null
    )
  );

create policy "Users can manage their org clients"
  on public.clients for all
  using (
    exists (
      select 1 from public.org_members
      where org_members.org_id = clients.org_id
      and org_members.user_id = auth.uid()
      and org_members.deleted_at is null
    )
  );

-- Triggers for updated_at
create or replace function update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists update_organisations_updated_at on public.organisations;
create trigger update_organisations_updated_at
  before update on public.organisations
  for each row
  execute function update_updated_at_column();

drop trigger if exists update_org_members_updated_at on public.org_members;
create trigger update_org_members_updated_at
  before update on public.org_members
  for each row
  execute function update_updated_at_column();

drop trigger if exists update_clients_updated_at on public.clients;
create trigger update_clients_updated_at
  before update on public.clients
  for each row
  execute function update_updated_at_column();

-- ============================================================================
-- FIN Migration 0008
-- ============================================================================
