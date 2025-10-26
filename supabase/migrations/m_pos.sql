-- Module Point de vente (POS) (pos)
create table if not exists public.mod_pos (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mod_pos enable row level security;
drop policy if exists p_mod_pos_isolation on public.mod_pos;
create policy p_mod_pos_isolation on public.mod_pos
  for all using (company_id = current_company_id());
