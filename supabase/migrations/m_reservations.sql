-- Module Réservations (reservations)
create table if not exists public.mod_reservations (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mod_reservations enable row level security;
drop policy if exists p_mod_reservations_isolation on public.mod_reservations;
create policy p_mod_reservations_isolation on public.mod_reservations
  for all using (company_id = current_company_id());
