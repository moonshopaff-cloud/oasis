-- 20251026000000_app_logs.sql
-- Application logging table for observability and debugging

-- Create app_logs table
create table if not exists public.app_logs (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,
  user_id uuid references auth.users(id) on delete set null,

  -- Log metadata
  level text not null check (level in ('debug', 'info', 'warning', 'error', 'critical')),
  message text not null,

  -- Additional context
  error text,
  stack_trace text,
  context jsonb default '{}'::jsonb,

  -- Environment info
  platform text, -- 'web' or 'mobile'
  environment text default 'production', -- 'development', 'staging', 'production'

  -- Timestamps
  created_at timestamptz not null default now(),

  -- Indexes for query performance
  constraint app_logs_level_check check (level in ('debug', 'info', 'warning', 'error', 'critical'))
);

-- Create indexes for common queries
create index if not exists idx_app_logs_org_id on public.app_logs(org_id);
create index if not exists idx_app_logs_user_id on public.app_logs(user_id);
create index if not exists idx_app_logs_level on public.app_logs(level);
create index if not exists idx_app_logs_created_at on public.app_logs(created_at desc);
create index if not exists idx_app_logs_environment on public.app_logs(environment);

-- Composite index for filtered queries
create index if not exists idx_app_logs_org_level_created
  on public.app_logs(org_id, level, created_at desc);

-- Enable Row Level Security
alter table public.app_logs enable row level security;

-- RLS Policies
-- Admin can view all logs for their org
create policy "Admins can view org logs"
  on public.app_logs for select
  using (
    exists (
      select 1 from public.user_roles ur
      join public.organisations o on ur.org_id = o.id
      where ur.user_id = auth.uid()
        and ur.role = 'admin'
        and o.id = app_logs.org_id
    )
  );

-- System can insert logs (via service role key)
create policy "Service role can insert logs"
  on public.app_logs for insert
  with check (true);

-- Users can view their own logs
create policy "Users can view own logs"
  on public.app_logs for select
  using (user_id = auth.uid());

-- Comment on table and columns
comment on table public.app_logs is 'Application logs for observability and debugging';
comment on column public.app_logs.level is 'Log severity level';
comment on column public.app_logs.message is 'Human-readable log message';
comment on column public.app_logs.context is 'Additional structured context as JSON';
comment on column public.app_logs.platform is 'Platform where log originated (web/mobile)';
comment on column public.app_logs.environment is 'Environment where log occurred';
