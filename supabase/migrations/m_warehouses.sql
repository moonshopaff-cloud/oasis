-- Module Entrepôts (warehouses)
create table if not exists public.mod_warehouses (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mod_warehouses enable row level security;
drop policy if exists p_mod_warehouses_isolation on public.mod_warehouses;
create policy p_mod_warehouses_isolation on public.mod_warehouses
  for all using (company_id = current_company_id());
