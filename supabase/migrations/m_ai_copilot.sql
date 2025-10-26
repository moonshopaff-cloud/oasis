-- Module IA Copilot (ai_copilot)
create table if not exists public.mod_ai_copilot (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mod_ai_copilot enable row level security;
drop policy if exists p_mod_ai_copilot_isolation on public.mod_ai_copilot;
create policy p_mod_ai_copilot_isolation on public.mod_ai_copilot
  for all using (company_id = current_company_id());
