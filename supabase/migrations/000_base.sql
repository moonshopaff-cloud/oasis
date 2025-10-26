create extension if not exists pgcrypto;

create or replace function public.current_company_id()
returns uuid
language sql
stable
as $$
  select nullif(coalesce((auth.jwt()->>'company_id')::text,''),'')::uuid;
$$;

create table if not exists public.modules_registry (
  key text primary key,
  label text not null,
  category text not null,
  is_freemium boolean not null default false,
  pricing_tier text not null default 'single',
  created_at timestamptz not null default now()
);

create table if not exists public.modules_installed (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  module_key text not null references public.modules_registry(key) on delete cascade,
  is_active boolean not null default true,
  activated_at timestamptz not null default now(),
  unique(company_id, module_key)
);

create table if not exists public.modules_cart (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null default current_company_id(),
  items jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.modules_installed enable row level security;
alter table public.modules_cart enable row level security;

drop policy if exists p_modules_installed_isolation on public.modules_installed;
create policy p_modules_installed_isolation on public.modules_installed
  for all using (company_id = current_company_id());

drop policy if exists p_modules_cart_isolation on public.modules_cart;
create policy p_modules_cart_isolation on public.modules_cart
  for all using (company_id = current_company_id());
