-- ============================================================================
-- OASIS v2025.10 - "Autonomous SEO Edition"
-- Migration 0010 - IA & SEO Tables
-- ============================================================================

-- Table pour les tâches IA
create table if not exists public.ai_tasks (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,
  agent_type text not null check (agent_type in (
    'billing_guardian', 'inventory_planner', 'logistics_router', 'rh_manager',
    'compliance_dpo', 'security_sentry', 'marketing_ai', 'backup_guardian',
    'meta_admin', 'strategic_advisor', 'auto_maintainer', 'forecast_analyst', 'seo_agent'
  )),
  task_name text not null,
  task_description text,
  status text not null default 'pending' check (status in ('pending', 'running', 'completed', 'failed', 'cancelled')),
  priority integer not null default 5 check (priority between 1 and 10),
  input_data jsonb default '{}'::jsonb,
  output_data jsonb default '{}'::jsonb,
  error_message text,
  started_at timestamptz,
  completed_at timestamptz,
  execution_time_ms integer,
  cpu_usage_percent numeric,
  memory_usage_mb numeric,
  scheduled_for timestamptz,
  recurrence text check (recurrence in ('once', 'hourly', 'daily', 'weekly', 'monthly')),
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour les préférences IA
create table if not exists public.ai_prefs (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade unique,
  enabled_agents jsonb not null default '[]'::jsonb,
  auto_pilot_enabled boolean not null default false,
  notification_level text not null default 'important' check (notification_level in ('all', 'important', 'critical', 'none')),
  max_daily_tasks integer not null default 100,
  preferred_execution_time time,
  config jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour les logs IA
create table if not exists public.ai_logs (
  id uuid primary key default gen_random_uuid(),
  task_id uuid references public.ai_tasks(id) on delete cascade,
  org_id uuid references public.organisations(id) on delete cascade,
  agent_type text not null,
  log_level text not null check (log_level in ('debug', 'info', 'warning', 'error', 'critical')),
  message text not null,
  details jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Table pour les rapports SEO
create table if not exists public.seo_reports (
  id uuid primary key default gen_random_uuid(),
  report_type text not null check (report_type in ('monthly', 'weekly', 'on_demand', 'automated')),
  report_date timestamptz not null default now(),
  overall_score numeric check (overall_score between 0 and 100),
  visibility_score numeric check (visibility_score between 0 and 100),
  technical_score numeric check (technical_score between 0 and 100),
  content_score numeric check (content_score between 0 and 100),
  total_pages_analyzed integer not null default 0,
  total_keywords_tracked integer not null default 0,
  total_backlinks integer not null default 0,
  organic_traffic_estimate integer not null default 0,
  recommendations jsonb default '[]'::jsonb,
  issues_found jsonb default '[]'::jsonb,
  improvements jsonb default '[]'::jsonb,
  metadata jsonb default '{}'::jsonb,
  generated_by text not null default 'seo_agent',
  created_at timestamptz not null default now()
);

-- Table pour les mots-clés SEO
create table if not exists public.seo_keywords (
  id uuid primary key default gen_random_uuid(),
  keyword text not null,
  search_volume integer,
  difficulty integer check (difficulty between 0 and 100),
  current_position integer,
  target_position integer,
  page_url text,
  status text not null default 'tracking' check (status in ('tracking', 'paused', 'achieved', 'dropped')),
  last_check timestamptz,
  history jsonb default '[]'::jsonb,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour les pages SEO optimisées
create table if not exists public.seo_pages (
  id uuid primary key default gen_random_uuid(),
  page_url text not null unique,
  page_title text not null,
  meta_description text,
  meta_keywords text,
  h1_tag text,
  canonical_url text,
  og_title text,
  og_description text,
  og_image text,
  twitter_card text,
  last_optimized timestamptz,
  optimization_score numeric check (optimization_score between 0 and 100),
  load_time_ms integer,
  mobile_friendly boolean not null default true,
  indexed boolean not null default false,
  sitemap_included boolean not null default true,
  robots_txt_allowed boolean not null default true,
  content_hash text,
  auto_generated boolean not null default false,
  generated_by text,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Table pour les articles de blog générés par l'IA
create table if not exists public.blog_articles (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  excerpt text,
  content text not null,
  featured_image text,
  category text,
  tags jsonb default '[]'::jsonb,
  author text not null default 'Oasis AI',
  status text not null default 'draft' check (status in ('draft', 'published', 'archived')),
  seo_score numeric check (seo_score between 0 and 100),
  read_time_minutes integer,
  views_count integer not null default 0,
  published_at timestamptz,
  auto_generated boolean not null default true,
  generated_by text not null default 'seo_agent',
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Index pour performance
create index if not exists idx_ai_tasks_org_id on public.ai_tasks(org_id);
create index if not exists idx_ai_tasks_agent_type on public.ai_tasks(agent_type);
create index if not exists idx_ai_tasks_status on public.ai_tasks(status);
create index if not exists idx_ai_tasks_scheduled on public.ai_tasks(scheduled_for) where status = 'pending';

create index if not exists idx_ai_logs_task_id on public.ai_logs(task_id);
create index if not exists idx_ai_logs_agent_type on public.ai_logs(agent_type);
create index if not exists idx_ai_logs_created_at on public.ai_logs(created_at);

create index if not exists idx_seo_reports_date on public.seo_reports(report_date desc);
create index if not exists idx_seo_keywords_keyword on public.seo_keywords(keyword);
create index if not exists idx_seo_keywords_status on public.seo_keywords(status);
create index if not exists idx_seo_pages_url on public.seo_pages(page_url);
create index if not exists idx_blog_articles_slug on public.blog_articles(slug);
create index if not exists idx_blog_articles_status on public.blog_articles(status);
create index if not exists idx_blog_articles_published on public.blog_articles(published_at desc) where status = 'published';

-- Triggers pour updated_at
drop trigger if exists update_ai_tasks_updated_at on public.ai_tasks;
create trigger update_ai_tasks_updated_at
  before update on public.ai_tasks
  for each row execute function update_updated_at_column();

drop trigger if exists update_ai_prefs_updated_at on public.ai_prefs;
create trigger update_ai_prefs_updated_at
  before update on public.ai_prefs
  for each row execute function update_updated_at_column();

drop trigger if exists update_seo_keywords_updated_at on public.seo_keywords;
create trigger update_seo_keywords_updated_at
  before update on public.seo_keywords
  for each row execute function update_updated_at_column();

drop trigger if exists update_seo_pages_updated_at on public.seo_pages;
create trigger update_seo_pages_updated_at
  before update on public.seo_pages
  for each row execute function update_updated_at_column();

drop trigger if exists update_blog_articles_updated_at on public.blog_articles;
create trigger update_blog_articles_updated_at
  before update on public.blog_articles
  for each row execute function update_updated_at_column();

-- RLS (Row Level Security)
alter table public.ai_tasks enable row level security;
alter table public.ai_prefs enable row level security;
alter table public.ai_logs enable row level security;
alter table public.seo_reports enable row level security;
alter table public.seo_keywords enable row level security;
alter table public.seo_pages enable row level security;
alter table public.blog_articles enable row level security;

-- Policies pour ai_tasks
drop policy if exists "Organisations can view their own AI tasks" on public.ai_tasks;
create policy "Organisations can view their own AI tasks"
  on public.ai_tasks for select
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active'
  ) or org_id is null);

drop policy if exists "System can manage all AI tasks" on public.ai_tasks;
create policy "System can manage all AI tasks"
  on public.ai_tasks for all
  using (true);

-- Policies pour ai_prefs
drop policy if exists "Organisations can manage their AI preferences" on public.ai_prefs;
create policy "Organisations can manage their AI preferences"
  on public.ai_prefs for all
  using (org_id in (
    select org_id from public.org_members
    where user_id = auth.uid() and status = 'active' and role in ('owner', 'admin')
  ));

-- Policies pour seo_* (public read, system write)
drop policy if exists "Public can read SEO reports" on public.seo_reports;
create policy "Public can read SEO reports"
  on public.seo_reports for select
  using (true);

drop policy if exists "Public can read SEO keywords" on public.seo_keywords;
create policy "Public can read SEO keywords"
  on public.seo_keywords for select
  using (true);

drop policy if exists "Public can read SEO pages" on public.seo_pages;
create policy "Public can read SEO pages"
  on public.seo_pages for select
  using (true);

drop policy if exists "Public can read published blog articles" on public.blog_articles;
create policy "Public can read published blog articles"
  on public.blog_articles for select
  using (status = 'published');

-- Vue pour dashboard IA
create or replace view public.v_ai_dashboard as
select
  agent_type,
  count(*) filter (where status = 'pending') as pending_tasks,
  count(*) filter (where status = 'running') as running_tasks,
  count(*) filter (where status = 'completed') as completed_tasks,
  count(*) filter (where status = 'failed') as failed_tasks,
  avg(execution_time_ms) filter (where status = 'completed') as avg_execution_time,
  max(updated_at) as last_activity
from public.ai_tasks
group by agent_type;

comment on table public.ai_tasks is 'Tâches des 13 agents IA autonomes (CPU only)';
comment on table public.ai_prefs is 'Préférences IA par organisation';
comment on table public.ai_logs is 'Logs détaillés des agents IA';
comment on table public.seo_reports is 'Rapports SEO générés automatiquement';
comment on table public.seo_keywords is 'Mots-clés suivis pour le référencement';
comment on table public.seo_pages is 'Pages optimisées SEO avec métadonnées';
comment on table public.blog_articles is 'Articles de blog générés par l\'agent SEO';
