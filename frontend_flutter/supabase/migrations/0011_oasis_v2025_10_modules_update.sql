-- ============================================================================
-- OASIS v2025.10 - "Autonomous SEO Edition"
-- Migration 0011 - Mise à jour des modules et packs tarifaires
-- ============================================================================

-- Ajout des nouveaux modules (Abonnement + Location)
insert into public.modules_registry (slug, name, category, description, price, is_premium, is_active)
values
  ('subscriptions_mgmt', 'Gestion Abonnements', 'finance', 'Abonnements récurrents, renouvellements auto, facturation périodique.', 10, false, true),
  ('rentals_mgmt', 'Gestion Location', 'commerce', 'Location de matériel, contrats, cautions, retours.', 10, false, true)
on conflict (slug) do update set
  name = excluded.name,
  description = excluded.description,
  price = excluded.price,
  is_premium = excluded.is_premium,
  is_active = excluded.is_active;

-- Mise à jour de tous les prix à 10€ (sauf modules core gratuits)
update public.modules_registry
set price = 10
where is_premium = false and is_active = true;

-- Table pour les packs tarifaires
create table if not exists public.pricing_plans (
  id uuid primary key default gen_random_uuid(),
  plan_code text not null unique,
  plan_name text not null,
  plan_description text,
  price_monthly numeric not null,
  price_yearly numeric,
  max_users integer,
  max_clients integer,
  max_documents integer,
  max_storage_mb integer,
  included_modules jsonb default '[]'::jsonb,
  features jsonb default '[]'::jsonb,
  is_active boolean not null default true,
  display_order integer not null default 0,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Insertion des 3 packs officiels
insert into public.pricing_plans (plan_code, plan_name, plan_description, price_monthly, price_yearly, max_users, max_clients, max_documents, max_storage_mb, included_modules, features, display_order)
values
  (
    'freemium',
    'Freemium',
    'Idéal pour démarrer - Fonctionnalités de base gratuites',
    0,
    0,
    2,
    50,
    100,
    1024,
    '["org_identity", "catalog_basic", "crm_basic"]'::jsonb,
    '["Modules de base inclus", "Support communautaire", "1 GB de stockage", "50 clients max", "100 documents max"]'::jsonb,
    1
  ),
  (
    'entreprise',
    'Entreprise',
    'Pour les PME - Jusqu à 5 modules micro-services au choix',
    50,
    540,
    10,
    500,
    5000,
    10240,
    '[]'::jsonb,
    '["5 modules micro-services inclus", "Support prioritaire", "10 GB de stockage", "500 clients", "5000 documents", "Modules à 10€ au-delà des 5 inclus"]'::jsonb,
    2
  ),
  (
    'pro_ia',
    'Pro + IA',
    'Tout illimité + IA Autopilot 100% CPU avec 13 agents autonomes',
    100,
    1080,
    -1,
    -1,
    -1,
    102400,
    '["all"]'::jsonb,
    '["Tous les modules illimités", "13 agents IA autonomes", "Agent SEO autonome", "Support dédié 24/7", "100 GB de stockage", "Clients et documents illimités", "Analytics avancés", "Rapports SEO automatiques", "Blog IA auto-généré"]'::jsonb,
    3
  )
on conflict (plan_code) do update set
  plan_name = excluded.plan_name,
  plan_description = excluded.plan_description,
  price_monthly = excluded.price_monthly,
  price_yearly = excluded.price_yearly,
  max_users = excluded.max_users,
  max_clients = excluded.max_clients,
  max_documents = excluded.max_documents,
  max_storage_mb = excluded.max_storage_mb,
  included_modules = excluded.included_modules,
  features = excluded.features,
  display_order = excluded.display_order;

-- Index
create index if not exists idx_pricing_plans_code on public.pricing_plans(plan_code);
create index if not exists idx_pricing_plans_active on public.pricing_plans(is_active);

-- Trigger updated_at
drop trigger if exists update_pricing_plans_updated_at on public.pricing_plans;
create trigger update_pricing_plans_updated_at
  before update on public.pricing_plans
  for each row execute function update_updated_at_column();

-- RLS
alter table public.pricing_plans enable row level security;

drop policy if exists "Public can read active pricing plans" on public.pricing_plans;
create policy "Public can read active pricing plans"
  on public.pricing_plans for select
  using (is_active = true);

-- Vue pour comparer les plans
create or replace view public.v_pricing_comparison as
select
  plan_code,
  plan_name,
  plan_description,
  price_monthly,
  price_yearly,
  case
    when max_users = -1 then 'Illimité'
    else max_users::text
  end as users_limit,
  case
    when max_clients = -1 then 'Illimité'
    else max_clients::text
  end as clients_limit,
  case
    when max_documents = -1 then 'Illimité'
    else max_documents::text
  end as documents_limit,
  (max_storage_mb / 1024.0)::text || ' GB' as storage_limit,
  jsonb_array_length(included_modules) as modules_count,
  features,
  display_order
from public.pricing_plans
where is_active = true
order by display_order;

comment on table public.pricing_plans is 'Plans tarifaires: Freemium (0€), Entreprise (50€), Pro+IA (100€)';
