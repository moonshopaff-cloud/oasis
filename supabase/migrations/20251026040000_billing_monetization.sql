-- Billing & Monetization Migration
create type plan_type as enum ('free', 'pro', 'enterprise', 'custom');
create type plan_status as enum ('active', 'trialing', 'past_due', 'canceled', 'paused');

create table public.billing_customers (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null unique references public.organisations(id) on delete cascade,
  stripe_customer_id text unique,
  stripe_subscription_id text,
  billing_email text,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.tenant_plans (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null unique references public.organisations(id) on delete cascade,
  plan plan_type not null default 'free',
  status plan_status not null default 'active',
  trial_ends_at timestamptz,
  current_period_start timestamptz,
  current_period_end timestamptz,
  cancel_at_period_end boolean default false,
  canceled_at timestamptz,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.plan_features (
  id uuid primary key default gen_random_uuid(),
  plan plan_type not null,
  feature_key text not null,
  enabled boolean not null default true,
  limit_value int,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique(plan, feature_key)
);

insert into public.plan_features (plan, feature_key, enabled, limit_value) values
  ('free', 'invoices_per_month', true, 100),
  ('free', 'clients_total', true, 50),
  ('free', 'users_total', true, 2),
  ('free', 'ai_requests_per_month', true, 10),
  ('free', 'custom_branding', false, null),
  ('free', 'api_access', false, null),
  ('pro', 'invoices_per_month', true, null),
  ('pro', 'clients_total', true, null),
  ('pro', 'users_total', true, 10),
  ('pro', 'ai_requests_per_month', true, 1000),
  ('pro', 'custom_branding', true, null),
  ('pro', 'api_access', true, null),
  ('enterprise', 'invoices_per_month', true, null),
  ('enterprise', 'clients_total', true, null),
  ('enterprise', 'users_total', true, null),
  ('enterprise', 'ai_requests_per_month', true, null),
  ('enterprise', 'custom_branding', true, null),
  ('enterprise', 'api_access', true, null),
  ('enterprise', 'white_label', true, null),
  ('enterprise', 'sla_guarantee', true, null);

alter table public.billing_customers enable row level security;
alter table public.tenant_plans enable row level security;
alter table public.plan_features enable row level security;

create policy "billing_customers_select" on public.billing_customers for select using (
  tenant_id in (select org_id from public.user_roles where user_id = auth.uid())
);

create policy "tenant_plans_select" on public.tenant_plans for select using (
  tenant_id in (select org_id from public.user_roles where user_id = auth.uid())
);

create policy "plan_features_select" on public.plan_features for select using (true);

insert into public.tenant_plans (tenant_id, plan, status)
select id, 'free', 'active' from public.organisations
where id not in (select tenant_id from public.tenant_plans);

grant select on public.billing_customers to authenticated;
grant select on public.tenant_plans to authenticated;
grant select on public.plan_features to authenticated;
