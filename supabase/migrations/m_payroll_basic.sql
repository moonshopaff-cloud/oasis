-- Module Paie (basique) (payroll_basic)
create table if not exists public.mod_payroll_basic (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mod_payroll_basic enable row level security;
drop policy if exists p_mod_payroll_basic_isolation on public.mod_payroll_basic;
create policy p_mod_payroll_basic_isolation on public.mod_payroll_basic
  for all using (company_id = current_company_id());
