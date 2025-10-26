-- Module Marketplace Hub (marketplace_hub)
create table if not exists public.mod_marketplace_hub (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mod_marketplace_hub enable row level security;
drop policy if exists p_mod_marketplace_hub_isolation on public.mod_marketplace_hub;
create policy p_mod_marketplace_hub_isolation on public.mod_marketplace_hub
  for all using (company_id = current_company_id());
