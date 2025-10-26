-- Module Bons d'achat (purchase_orders)
create table if not exists public.mod_purchase_orders (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.mod_purchase_orders enable row level security;
drop policy if exists p_mod_purchase_orders_isolation on public.mod_purchase_orders;
create policy p_mod_purchase_orders_isolation on public.mod_purchase_orders
  for all using (company_id = current_company_id());
