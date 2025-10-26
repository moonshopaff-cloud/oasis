-- ============================================================================
-- OASIS v2025.11 - "Intelligence & Business Expansion"
-- Migration 0012 - Intelligence & Analytics Tables
-- ============================================================================
-- IMPORTANT: Cette migration AJOUTE uniquement, ne modifie PAS v2025.10

-- Table pour les rapports d'intelligence mensuelle
create table if not exists public.insight_reports (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,
  report_month date not null,
  report_type text not null default 'monthly' check (report_type in ('monthly', 'quarterly', 'yearly')),

  -- Métriques ventes
  total_revenue numeric not null default 0,
  revenue_growth_percent numeric,
  avg_order_value numeric,
  top_products jsonb default '[]'::jsonb,

  -- Métriques marges
  total_margin numeric not null default 0,
  margin_percent numeric,
  cost_of_goods numeric not null default 0,

  -- Usage modules
  modules_usage jsonb default '{}'::jsonb, -- {module_slug: usage_count}
  most_used_modules text[],
  least_used_modules text[],

  -- Temps & activité
  peak_hours jsonb default '[]'::jsonb, -- [{hour: 14, count: 123}]
  avg_session_duration_minutes integer,
  total_active_users integer not null default 0,

  -- Insights IA
  ai_insights jsonb default '[]'::jsonb,
  recommendations jsonb default '[]'::jsonb,
  alerts jsonb default '[]'::jsonb,

  generated_by text not null default 'insight_engine',
  generated_at timestamptz not null default now(),
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Table pour les événements de rétention client
create table if not exists public.retention_events (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,

  event_type text not null check (event_type in ('inactivity_detected', 'engagement_drop', 'churn_risk', 'reactivated', 'retained')),
  risk_score integer check (risk_score between 0 and 100),
  last_activity timestamptz,
  days_inactive integer,

  -- Actions prises
  action_taken text check (action_taken in ('email_sent', 'notification_sent', 'none', 'manual_outreach')),
  action_timestamp timestamptz,

  -- Résultat
  outcome text check (outcome in ('pending', 'reactivated', 'churned', 'ignored')),
  outcome_timestamp timestamptz,

  details jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour les contrôles légaux
create table if not exists public.legal_checks (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,

  check_type text not null check (check_type in ('cgu_cgv', 'mentions_legales', 'tva', 'contrats', 'rgpd', 'general')),
  check_date timestamptz not null default now(),
  status text not null default 'pending' check (status in ('pending', 'passed', 'warning', 'failed')),

  -- Résultats
  issues_found jsonb default '[]'::jsonb,
  warnings jsonb default '[]'::jsonb,
  checklist jsonb default '[]'::jsonb, -- [{item: "...", status: "ok|warning|error"}]

  -- Échéances
  contract_deadlines jsonb default '[]'::jsonb, -- [{contract_id, deadline, status}]
  upcoming_renewals jsonb default '[]'::jsonb,

  -- Actions correctives
  corrective_actions jsonb default '[]'::jsonb,
  auto_resolved boolean not null default false,

  generated_by text not null default 'legal_guardian',
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Table pour les anomalies détectées
create table if not exists public.anomaly_flags (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,

  anomaly_type text not null check (anomaly_type in ('duplicate_invoice', 'tva_mismatch', 'stock_negative', 'accounting_error', 'data_inconsistency', 'other')),
  severity text not null default 'medium' check (severity in ('low', 'medium', 'high', 'critical')),

  entity_type text not null, -- 'invoice', 'product', 'transaction', etc.
  entity_id uuid,

  description text not null,
  details jsonb default '{}'::jsonb,

  -- État
  status text not null default 'open' check (status in ('open', 'investigating', 'resolved', 'false_positive', 'ignored')),
  resolved_at timestamptz,
  resolved_by uuid references auth.users(id) on delete set null,
  resolution_notes text,

  detected_by text not null default 'anomaly_detector',
  detected_at timestamptz not null default now(),
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour les snapshots d'usage
create table if not exists public.usage_snapshots (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,
  snapshot_date date not null,
  snapshot_hour integer check (snapshot_hour between 0 and 23),

  -- Modules
  active_modules jsonb default '{}'::jsonb, -- {module_slug: usage_count}
  module_by_role jsonb default '{}'::jsonb, -- {role: {module: count}}

  -- Plages horaires
  hourly_distribution jsonb default '{}'::jsonb, -- {hour: event_count}
  peak_hours integer[],

  -- Utilisateurs
  active_users integer not null default 0,
  new_users integer not null default 0,
  roles_distribution jsonb default '{}'::jsonb,

  generated_by text not null default 'learning_reports',
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Index pour performance
create index if not exists idx_insight_reports_org_month on public.insight_reports(org_id, report_month desc);
create index if not exists idx_retention_events_org_user on public.retention_events(org_id, user_id);
create index if not exists idx_retention_events_type on public.retention_events(event_type, created_at desc);
create index if not exists idx_legal_checks_org_type on public.legal_checks(org_id, check_type);
create index if not exists idx_legal_checks_status on public.legal_checks(status, check_date desc);
create index if not exists idx_anomaly_flags_org_type on public.anomaly_flags(org_id, anomaly_type);
create index if not exists idx_anomaly_flags_status on public.anomaly_flags(status, detected_at desc);
create index if not exists idx_anomaly_flags_severity on public.anomaly_flags(severity, status);
create index if not exists idx_usage_snapshots_org_date on public.usage_snapshots(org_id, snapshot_date desc);

-- Triggers updated_at
drop trigger if exists update_retention_events_updated_at on public.retention_events;
create trigger update_retention_events_updated_at
  before update on public.retention_events
  for each row execute function update_updated_at_column();

drop trigger if exists update_anomaly_flags_updated_at on public.anomaly_flags;
create trigger update_anomaly_flags_updated_at
  before update on public.anomaly_flags
  for each row execute function update_updated_at_column();

-- RLS (Row Level Security)
alter table public.insight_reports enable row level security;
alter table public.retention_events enable row level security;
alter table public.legal_checks enable row level security;
alter table public.anomaly_flags enable row level security;
alter table public.usage_snapshots enable row level security;

-- Policies pour insight_reports
drop policy if exists "Organisations can view their insight reports" on public.insight_reports;
create policy "Organisations can view their insight reports"
  on public.insight_reports for select
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active'
  ) or org_id is null);

-- Policies pour retention_events (admin only)
drop policy if exists "Admins can view retention events" on public.retention_events;
create policy "Admins can view retention events"
  on public.retention_events for select
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active' and role in ('owner', 'admin')
  ));

-- Policies pour legal_checks
drop policy if exists "Organisations can view legal checks" on public.legal_checks;
create policy "Organisations can view legal checks"
  on public.legal_checks for select
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active'
  ));

-- Policies pour anomaly_flags
drop policy if exists "Organisations can view anomaly flags" on public.anomaly_flags;
create policy "Organisations can view anomaly flags"
  on public.anomaly_flags for select
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active'
  ));

drop policy if exists "Organisations can update anomaly flags" on public.anomaly_flags;
create policy "Organisations can update anomaly flags"
  on public.anomaly_flags for update
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active' and role in ('owner', 'admin')
  ));

-- Policies pour usage_snapshots
drop policy if exists "Organisations can view usage snapshots" on public.usage_snapshots;
create policy "Organisations can view usage snapshots"
  on public.usage_snapshots for select
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active'
  ));

-- Vues de reporting
create or replace view public.v_retention_dashboard as
select
  event_type,
  count(*) as total_events,
  count(*) filter (where risk_score >= 70) as high_risk,
  count(*) filter (where risk_score between 40 and 69) as medium_risk,
  count(*) filter (where outcome = 'reactivated') as reactivated,
  count(*) filter (where outcome = 'churned') as churned,
  avg(risk_score) as avg_risk_score
from public.retention_events
where created_at >= now() - interval '30 days'
group by event_type;

create or replace view public.v_anomalies_summary as
select
  anomaly_type,
  severity,
  count(*) as total,
  count(*) filter (where status = 'open') as open_count,
  count(*) filter (where status = 'resolved') as resolved_count,
  max(detected_at) as last_detected
from public.anomaly_flags
group by anomaly_type, severity
order by severity desc, total desc;

comment on table public.insight_reports is 'Rapports Intelligence Mensuelle générés par Insight Engine (v2025.11)';
comment on table public.retention_events is 'Événements de rétention client détectés par Client Retention IA (v2025.11)';
comment on table public.legal_checks is 'Contrôles légaux automatiques par Legal Guardian (v2025.11)';
comment on table public.anomaly_flags is 'Anomalies détectées par Anomaly Detector (v2025.11)';
comment on table public.usage_snapshots is 'Snapshots d\'usage pour Learning Reports (v2025.11)';
