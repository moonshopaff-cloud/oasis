-- Module Allergènes (allergens)
create table if not exists public.mod_allergens (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mod_allergens enable row level security;
drop policy if exists p_mod_allergens_isolation on public.mod_allergens;
create policy p_mod_allergens_isolation on public.mod_allergens
  for all using (company_id = current_company_id());
