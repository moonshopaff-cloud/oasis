-- Module Export FEC (fec_export)
create table if not exists public.mod_fec_export (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mod_fec_export enable row level security;
drop policy if exists p_mod_fec_export_isolation on public.mod_fec_export;
create policy p_mod_fec_export_isolation on public.mod_fec_export
  for all using (company_id = current_company_id());
