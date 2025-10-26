-- ============================================================================
-- OASIS v2025.10 - "Autonomous SEO Edition"
-- Migration 0009 - Core Tables
-- ============================================================================

-- Table pour les abonnements (subscriptions)
create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,
  plan_type text not null check (plan_type in ('freemium', 'entreprise', 'pro_ia')),
  status text not null default 'active' check (status in ('active', 'cancelled', 'suspended', 'expired')),
  price_monthly numeric not null default 0,
  start_date timestamptz not null default now(),
  end_date timestamptz,
  auto_renew boolean not null default true,
  payment_method text,
  last_payment_date timestamptz,
  next_payment_date timestamptz,
  stripe_subscription_id text,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour les locations (rentals)
create table if not exists public.rentals (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,
  client_id uuid references public.clients(id) on delete set null,
  equipment_name text not null,
  equipment_type text not null,
  serial_number text,
  rental_start timestamptz not null,
  rental_end timestamptz,
  expected_return timestamptz,
  actual_return timestamptz,
  status text not null default 'active' check (status in ('reserved', 'active', 'returned', 'overdue', 'damaged')),
  deposit_amount numeric not null default 0,
  deposit_paid boolean not null default false,
  deposit_refunded boolean not null default false,
  rental_rate_daily numeric not null default 0,
  total_cost numeric not null default 0,
  contract_url text,
  notes text,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour les points de fidélité (loyalty points)
create table if not exists public.loyalty_points (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,
  client_id uuid not null references public.clients(id) on delete cascade,
  points_earned numeric not null default 0,
  points_spent numeric not null default 0,
  points_balance numeric not null default 0,
  source text not null check (source in ('purchase', 'referral', 'bonus', 'campaign', 'manual')),
  description text,
  transaction_id uuid,
  expires_at timestamptz,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Index pour performance
create index if not exists idx_subscriptions_org_id on public.subscriptions(org_id);
create index if not exists idx_subscriptions_status on public.subscriptions(status);
create index if not exists idx_subscriptions_plan_type on public.subscriptions(plan_type);

create index if not exists idx_rentals_org_id on public.rentals(org_id);
create index if not exists idx_rentals_client_id on public.rentals(client_id);
create index if not exists idx_rentals_status on public.rentals(status);
create index if not exists idx_rentals_dates on public.rentals(rental_start, rental_end);

create index if not exists idx_loyalty_org_id on public.loyalty_points(org_id);
create index if not exists idx_loyalty_client_id on public.loyalty_points(client_id);
create index if not exists idx_loyalty_balance on public.loyalty_points(points_balance);

-- Triggers pour updated_at
create or replace function update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists update_subscriptions_updated_at on public.subscriptions;
create trigger update_subscriptions_updated_at
  before update on public.subscriptions
  for each row execute function update_updated_at_column();

drop trigger if exists update_rentals_updated_at on public.rentals;
create trigger update_rentals_updated_at
  before update on public.rentals
  for each row execute function update_updated_at_column();

-- RLS (Row Level Security)
alter table public.subscriptions enable row level security;
alter table public.rentals enable row level security;
alter table public.loyalty_points enable row level security;

-- Policies pour subscriptions
drop policy if exists "Organisations can view their own subscriptions" on public.subscriptions;
create policy "Organisations can view their own subscriptions"
  on public.subscriptions for select
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active'
  ));

drop policy if exists "Organisations can manage their own subscriptions" on public.subscriptions;
create policy "Organisations can manage their own subscriptions"
  on public.subscriptions for all
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active' and role in ('owner', 'admin')
  ));

-- Policies pour rentals
drop policy if exists "Organisations can view their own rentals" on public.rentals;
create policy "Organisations can view their own rentals"
  on public.rentals for select
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active'
  ));

drop policy if exists "Organisations can manage their own rentals" on public.rentals;
create policy "Organisations can manage their own rentals"
  on public.rentals for all
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active'
  ));

-- Policies pour loyalty_points
drop policy if exists "Organisations can view loyalty points" on public.loyalty_points;
create policy "Organisations can view loyalty points"
  on public.loyalty_points for select
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active'
  ));

drop policy if exists "Organisations can manage loyalty points" on public.loyalty_points;
create policy "Organisations can manage loyalty points"
  on public.loyalty_points for all
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active'
  ));

-- Vue pour solde fidélité par client
create or replace view public.v_client_loyalty_balance as
select
  org_id,
  client_id,
  sum(points_earned) as total_earned,
  sum(points_spent) as total_spent,
  sum(points_earned) - sum(points_spent) as current_balance
from public.loyalty_points
group by org_id, client_id;

comment on table public.subscriptions is 'Gestion des abonnements Oasis (Freemium, Entreprise, Pro+IA)';
comment on table public.rentals is 'Gestion de la location de matériel';
comment on table public.loyalty_points is 'Système de points de fidélité (1€ = 1 point)';
