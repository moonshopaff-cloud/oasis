-- ============================================================================
-- OASIS v2025.11 - "Intelligence & Business Expansion"
-- Migration 0013 - Business & Support Tables
-- ============================================================================

-- Table pour les politiques Eco Manager
create table if not exists public.eco_policies (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,

  policy_type text not null check (policy_type in ('module_sleep', 'log_rotation', 'index_optimization', 'cache_cleanup')),
  policy_name text not null,
  is_active boolean not null default true,

  -- Configuration
  config jsonb not null default '{}'::jsonb,
  schedule_cron text, -- format cron si planifié
  last_run timestamptz,
  next_run timestamptz,

  -- Résultats
  total_runs integer not null default 0,
  total_savings_mb numeric not null default 0,
  last_savings_mb numeric,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  metadata jsonb default '{}'::jsonb
);

-- Table pour les scores de partenaires
create table if not exists public.partner_scores (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,

  partner_name text not null,
  partner_type text not null check (partner_type in ('supplier', 'vendor', 'reseller', 'service_provider', 'other')),

  -- Scores (0-100)
  overall_score integer check (overall_score between 0 and 100),
  reliability_score integer check (reliability_score between 0 and 100),
  delivery_score integer check (delivery_score between 0 and 100),
  margin_score integer check (margin_score between 0 and 100),
  quality_score integer check (quality_score between 0 and 100),

  -- Métriques
  avg_delivery_days numeric,
  on_time_delivery_percent numeric,
  defect_rate_percent numeric,
  avg_margin_percent numeric,

  total_orders integer not null default 0,
  total_value numeric not null default 0,

  last_analysis timestamptz,
  analyzed_by text not null default 'partnership_analyzer',

  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour les scores de modules
create table if not exists public.module_scores (
  id uuid primary key default gen_random_uuid(),
  module_slug text not null unique references public.modules_registry(slug) on delete cascade,

  -- Scores (0-100)
  overall_score integer check (overall_score between 0 and 100),
  stability_score integer check (stability_score between 0 and 100),
  satisfaction_score integer check (satisfaction_score between 0 and 100),
  usage_score integer check (usage_score between 0 and 100),
  performance_score integer check (performance_score between 0 and 100),

  -- Métriques
  total_installs integer not null default 0,
  active_installs integer not null default 0,
  avg_uptime_percent numeric,
  error_rate_percent numeric,
  avg_response_time_ms numeric,

  -- Feedback utilisateurs
  total_ratings integer not null default 0,
  avg_rating numeric check (avg_rating between 0 and 5),
  positive_feedback_percent numeric,

  last_analysis timestamptz,
  analyzed_by text not null default 'module_rating_engine',

  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour Oasis Hub Intelligence (ANONYMISÉ, OPT-IN)
create table if not exists public.hub_exports (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,

  export_date timestamptz not null default now(),
  is_anonymous boolean not null default true,
  opt_in_status boolean not null default false, -- DÉSACTIVÉ par défaut

  -- Données agrégées ANONYMISÉES
  aggregated_data jsonb not null default '{}'::jsonb, -- {modules_usage: {...}, avg_metrics: {...}}

  export_size_kb numeric,
  export_hash text, -- pour vérifier intégrité

  exported_by text not null default 'hub_exporter',
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Table pour les tickets support
create table if not exists public.tickets (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,
  created_by uuid not null references auth.users(id) on delete cascade,
  assigned_to uuid references auth.users(id) on delete set null,

  ticket_number text not null unique,
  subject text not null,
  description text not null,
  category text not null check (category in ('bug', 'feature_request', 'question', 'billing', 'technical', 'other')),
  priority text not null default 'medium' check (priority in ('low', 'medium', 'high', 'urgent')),

  status text not null default 'open' check (status in ('open', 'in_progress', 'waiting_customer', 'resolved', 'closed')),

  -- Metadata
  attachments jsonb default '[]'::jsonb,
  tags text[],

  -- Temps
  first_response_at timestamptz,
  resolved_at timestamptz,
  closed_at timestamptz,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  metadata jsonb default '{}'::jsonb
);

-- Table pour les commentaires de tickets
create table if not exists public.ticket_comments (
  id uuid primary key default gen_random_uuid(),
  ticket_id uuid not null references public.tickets(id) on delete cascade,
  author_id uuid not null references auth.users(id) on delete cascade,

  content text not null,
  is_internal boolean not null default false, -- Notes internes vs réponses client

  attachments jsonb default '[]'::jsonb,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour les versions de backup
create table if not exists public.backup_versions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,

  backup_date timestamptz not null default now(),
  backup_type text not null check (backup_type in ('full', 'incremental', 'differential')),
  retention_days integer not null default 30,

  -- Données sauvegardées
  tables_included text[],
  total_size_mb numeric,
  compression_ratio numeric,

  -- Localisation
  storage_location text not null, -- 's3://...', 'local://...', etc.
  storage_path text not null,

  -- Métadonnées
  checksum text,
  encryption_enabled boolean not null default true,

  status text not null default 'completed' check (status in ('in_progress', 'completed', 'failed')),
  error_message text,

  expires_at timestamptz,
  restored_at timestamptz,

  created_at timestamptz not null default now(),
  metadata jsonb default '{}'::jsonb
);

-- Table pour la file d'attente d'exports
create table if not exists public.exports_queue (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,
  requested_by uuid not null references auth.users(id) on delete cascade,

  export_type text not null check (export_type in ('csv', 'pdf', 'json', 'xml')),
  entity_type text not null, -- 'invoices', 'clients', 'products', etc.
  filters jsonb default '{}'::jsonb,

  status text not null default 'pending' check (status in ('pending', 'processing', 'completed', 'failed')),

  -- Résultat
  file_url text,
  file_size_mb numeric,
  rows_exported integer,

  -- Intégrations externes (mock si pas de clé)
  destination text check (destination in ('local', 'drive', 'dropbox', 'onedrive')),
  destination_url text,

  started_at timestamptz,
  completed_at timestamptz,
  error_message text,

  created_at timestamptz not null default now(),
  metadata jsonb default '{}'::jsonb
);

-- Table pour les métriques de monitoring
create table if not exists public.monitor_metrics (
  id uuid primary key default gen_random_uuid(),
  metric_type text not null check (metric_type in ('cpu', 'ram', 'latency', 'errors', 'success_rate', 'quotas')),
  metric_name text not null,

  value numeric not null,
  unit text not null, -- 'percent', 'ms', 'count', 'mb'

  threshold_warning numeric,
  threshold_critical numeric,
  is_alert boolean not null default false,

  source text not null, -- 'ai_service', 'supabase', 'frontend', etc.

  timestamp timestamptz not null default now(),
  metadata jsonb default '{}'::jsonb
);

-- Table pour le registre de plugins
create table if not exists public.plugins_registry (
  id uuid primary key default gen_random_uuid(),
  plugin_slug text not null unique,
  plugin_name text not null,
  plugin_version text not null,

  plugin_type text not null check (plugin_type in ('official', 'internal')),
  is_active boolean not null default false, -- DÉSACTIVÉ par défaut

  -- Métadonnées
  description text,
  author text,
  routes jsonb default '[]'::jsonb,
  providers jsonb default '[]'::jsonb,

  required_permissions text[],
  dependencies text[],

  installed_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  metadata jsonb default '{}'::jsonb
);

-- Table pour le centre de notifications unifié
create table if not exists public.notifications_center (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,

  notification_type text not null check (notification_type in ('ai_alert', 'error', 'payment', 'update', 'info', 'warning')),
  priority text not null default 'normal' check (priority in ('low', 'normal', 'high', 'urgent')),

  title text not null,
  message text not null,

  action_url text,
  action_label text,

  is_read boolean not null default false,
  read_at timestamptz,

  created_at timestamptz not null default now(),
  metadata jsonb default '{}'::jsonb
);

-- Table pour les taux de change multi-devise
create table if not exists public.multi_currency_rates (
  id uuid primary key default gen_random_uuid(),
  currency_code text not null, -- EUR, USD, GBP, etc.
  base_currency text not null default 'EUR',

  rate numeric not null, -- Taux par rapport à EUR

  valid_from timestamptz not null default now(),
  valid_until timestamptz,

  source text not null default 'manual', -- 'manual', 'api', 'ecb'

  created_at timestamptz not null default now(),
  metadata jsonb default '{}'::jsonb
);

-- Table pour les langues supportées
create table if not exists public.languages (
  id uuid primary key default gen_random_uuid(),
  language_code text not null unique, -- fr, en, es, de, pt
  language_name text not null,
  is_active boolean not null default true,
  is_default boolean not null default false,

  translations jsonb default '{}'::jsonb, -- Clés i18n critiques

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Index
create index if not exists idx_eco_policies_org on public.eco_policies(org_id, is_active);
create index if not exists idx_partner_scores_org on public.partner_scores(org_id, partner_type);
create index if not exists idx_module_scores_slug on public.module_scores(module_slug);
create index if not exists idx_hub_exports_org on public.hub_exports(org_id, export_date desc);
create index if not exists idx_tickets_org on public.tickets(org_id, status);
create index if not exists idx_tickets_number on public.tickets(ticket_number);
create index if not exists idx_ticket_comments_ticket on public.ticket_comments(ticket_id, created_at);
create index if not exists idx_backup_versions_org on public.backup_versions(org_id, backup_date desc);
create index if not exists idx_exports_queue_org on public.exports_queue(org_id, status);
create index if not exists idx_monitor_metrics_type on public.monitor_metrics(metric_type, timestamp desc);
create index if not exists idx_monitor_metrics_alert on public.monitor_metrics(is_alert, timestamp desc) where is_alert = true;
create index if not exists idx_plugins_active on public.plugins_registry(is_active) where is_active = true;
create index if not exists idx_notifications_user on public.notifications_center(user_id, is_read, created_at desc);
create index if not exists idx_currency_rates_code on public.multi_currency_rates(currency_code, valid_from desc);

-- Triggers
drop trigger if exists update_eco_policies_updated_at on public.eco_policies;
create trigger update_eco_policies_updated_at before update on public.eco_policies for each row execute function update_updated_at_column();

drop trigger if exists update_partner_scores_updated_at on public.partner_scores;
create trigger update_partner_scores_updated_at before update on public.partner_scores for each row execute function update_updated_at_column();

drop trigger if exists update_module_scores_updated_at on public.module_scores;
create trigger update_module_scores_updated_at before update on public.module_scores for each row execute function update_updated_at_column();

drop trigger if exists update_tickets_updated_at on public.tickets;
create trigger update_tickets_updated_at before update on public.tickets for each row execute function update_updated_at_column();

drop trigger if exists update_ticket_comments_updated_at on public.ticket_comments;
create trigger update_ticket_comments_updated_at before update on public.ticket_comments for each row execute function update_updated_at_column();

drop trigger if exists update_plugins_updated_at on public.plugins_registry;
create trigger update_plugins_updated_at before update on public.plugins_registry for each row execute function update_updated_at_column();

drop trigger if exists update_languages_updated_at on public.languages;
create trigger update_languages_updated_at before update on public.languages for each row execute function update_updated_at_column();

-- Function pour générer numéro de ticket
create or replace function generate_ticket_number()
returns text as $$
declare
  new_number text;
  counter integer;
begin
  select count(*) + 1 into counter from public.tickets;
  new_number := 'TKT-' || to_char(now(), 'YYYYMMDD') || '-' || lpad(counter::text, 5, '0');
  return new_number;
end;
$$ language plpgsql;

-- Trigger pour auto-générer ticket_number
create or replace function set_ticket_number()
returns trigger as $$
begin
  if new.ticket_number is null then
    new.ticket_number := generate_ticket_number();
  end if;
  return new;
end;
$$ language plpgsql;

drop trigger if exists set_ticket_number_trigger on public.tickets;
create trigger set_ticket_number_trigger
  before insert on public.tickets
  for each row execute function set_ticket_number();

-- RLS
alter table public.eco_policies enable row level security;
alter table public.partner_scores enable row level security;
alter table public.module_scores enable row level security;
alter table public.hub_exports enable row level security;
alter table public.tickets enable row level security;
alter table public.ticket_comments enable row level security;
alter table public.backup_versions enable row level security;
alter table public.exports_queue enable row level security;
alter table public.monitor_metrics enable row level security;
alter table public.plugins_registry enable row level security;
alter table public.notifications_center enable row level security;
alter table public.multi_currency_rates enable row level security;
alter table public.languages enable row level security;

-- Policies (lecture publique pour certaines tables statiques)
drop policy if exists "Public can read module scores" on public.module_scores;
create policy "Public can read module scores" on public.module_scores for select using (true);

drop policy if exists "Public can read active plugins" on public.plugins_registry;
create policy "Public can read active plugins" on public.plugins_registry for select using (is_active = true);

drop policy if exists "Public can read currency rates" on public.multi_currency_rates;
create policy "Public can read currency rates" on public.multi_currency_rates for select using (true);

drop policy if exists "Public can read active languages" on public.languages;
create policy "Public can read active languages" on public.languages for select using (is_active = true);

-- Policies pour tickets
drop policy if exists "Organisations can manage their tickets" on public.tickets;
create policy "Organisations can manage their tickets" on public.tickets for all using (
  org_id in (select org_id from public.org_members where user_id = auth.uid() and status = 'active')
);

drop policy if exists "Users can view ticket comments" on public.ticket_comments;
create policy "Users can view ticket comments" on public.ticket_comments for select using (
  ticket_id in (select id from public.tickets where org_id in (
    select org_id from public.org_members where user_id = auth.uid() and status = 'active'
  ))
);

-- Policies pour notifications
drop policy if exists "Users can view their notifications" on public.notifications_center;
create policy "Users can view their notifications" on public.notifications_center for select using (user_id = auth.uid());

drop policy if exists "Users can update their notifications" on public.notifications_center;
create policy "Users can update their notifications" on public.notifications_center for update using (user_id = auth.uid());

-- Insérer langues par défaut
insert into public.languages (language_code, language_name, is_active, is_default, translations)
values
  ('fr', 'Français', true, true, '{"app_name": "Oasis", "welcome": "Bienvenue"}'::jsonb),
  ('en', 'English', true, false, '{"app_name": "Oasis", "welcome": "Welcome"}'::jsonb),
  ('es', 'Español', true, false, '{"app_name": "Oasis", "welcome": "Bienvenido"}'::jsonb),
  ('de', 'Deutsch', true, false, '{"app_name": "Oasis", "welcome": "Willkommen"}'::jsonb),
  ('pt', 'Português', true, false, '{"app_name": "Oasis", "welcome": "Bem-vindo"}'::jsonb)
on conflict (language_code) do nothing;

-- Insérer taux de change initiaux (EUR = base)
insert into public.multi_currency_rates (currency_code, base_currency, rate, source)
values
  ('EUR', 'EUR', 1.0, 'manual'),
  ('USD', 'EUR', 1.09, 'manual'),
  ('GBP', 'EUR', 0.86, 'manual'),
  ('CHF', 'EUR', 0.93, 'manual'),
  ('CAD', 'EUR', 1.47, 'manual')
on conflict do nothing;

comment on table public.eco_policies is 'Politiques Eco Manager pour optimisation ressources (v2025.11)';
comment on table public.partner_scores is 'Scores partenaires/fournisseurs par Partnership Analyzer (v2025.11)';
comment on table public.module_scores is 'Scores qualité modules par Module Rating Engine (v2025.11)';
comment on table public.hub_exports is 'Exports Hub Intelligence ANONYMISÉS et OPT-IN (v2025.11)';
comment on table public.tickets is 'Système de tickets support interne (v2025.11)';
comment on table public.backup_versions is 'Versions de backup avec restauration point-in-time (v2025.11)';
comment on table public.exports_queue is 'File d\'attente pour exports universels (v2025.11)';
comment on table public.monitor_metrics is 'Métriques de monitoring système (v2025.11)';
comment on table public.notifications_center is 'Centre de notifications unifié (v2025.11)';
comment on table public.multi_currency_rates is 'Taux de change multi-devises (v2025.11)';
comment on table public.languages is 'Langues supportées FR/EN/ES/DE/PT (v2025.11)';
