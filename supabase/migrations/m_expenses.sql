-- Module Dépenses (expenses)
create table if not exists public.mod_expenses (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mod_expenses enable row level security;
drop policy if exists p_mod_expenses_isolation on public.mod_expenses;
create policy p_mod_expenses_isolation on public.mod_expenses
  for all using (company_id = current_company_id());
