-- 20251026020000_reporting_metrics.sql
-- Reporting, Metrics and IA Logs infrastructure

-- =====================================================
-- Reports Table
-- =====================================================

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,
  type text not null check (type in ('sales', 'clients', 'products', 'custom')),
  name text not null,
  params jsonb not null default '{}'::jsonb,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_reports_org_id on public.reports(org_id);
create index if not exists idx_reports_type on public.reports(type);
create index if not exists idx_reports_created_at on public.reports(created_at desc);

-- Enable RLS
alter table public.reports enable row level security;

-- RLS Policies
create policy "Admins can view org reports"
  on public.reports for select
  using (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = reports.org_id
        and ur.role in ('admin', 'manager')
    )
  );

create policy "Admins can create reports"
  on public.reports for insert
  with check (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = reports.org_id
        and ur.role in ('admin', 'manager')
    )
  );

comment on table public.reports is 'Saved report configurations';

-- =====================================================
-- Metrics Table
-- =====================================================

create table if not exists public.metrics (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,
  key text not null,
  period_start timestamptz not null,
  period_end timestamptz not null,
  value_numeric numeric,
  value_text text,
  meta jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),

  constraint metrics_key_check check (length(key) >= 2),
  constraint metrics_period_check check (period_end >= period_start)
);

create index if not exists idx_metrics_org_id on public.metrics(org_id);
create index if not exists idx_metrics_key on public.metrics(key);
create index if not exists idx_metrics_period on public.metrics(period_start, period_end);
create index if not exists idx_metrics_org_key_period on public.metrics(org_id, key, period_start desc);

-- Enable RLS
alter table public.metrics enable row level security;

-- RLS Policies
create policy "Admins can view org metrics"
  on public.metrics for select
  using (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = metrics.org_id
        and ur.role in ('admin', 'manager')
    )
  );

create policy "System can insert metrics"
  on public.metrics for insert
  with check (true);

comment on table public.metrics is 'Time-series metrics for reporting';

-- =====================================================
-- IA Logs Table
-- =====================================================

create table if not exists public.ia_logs (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,
  user_id uuid references auth.users(id) on delete set null,
  module text not null,
  prompt_hash text,
  tokens_input int not null default 0,
  tokens_output int not null default 0,
  cost_cents numeric not null default 0,
  duration_ms int,
  status text not null default 'success' check (status in ('success', 'error', 'timeout')),
  meta jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_ia_logs_org_id on public.ia_logs(org_id);
create index if not exists idx_ia_logs_user_id on public.ia_logs(user_id);
create index if not exists idx_ia_logs_module on public.ia_logs(module);
create index if not exists idx_ia_logs_created_at on public.ia_logs(created_at desc);
create index if not exists idx_ia_logs_org_month on public.ia_logs(org_id, date_trunc('month', created_at));

-- Enable RLS
alter table public.ia_logs enable row level security;

-- RLS Policies
create policy "Admins can view org IA logs"
  on public.ia_logs for select
  using (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = ia_logs.org_id
        and ur.role in ('admin', 'manager')
    )
  );

create policy "System can insert IA logs"
  on public.ia_logs for insert
  with check (true);

comment on table public.ia_logs is 'AI usage logs for cost tracking and analytics';

-- =====================================================
-- Aggregated Views
-- =====================================================

-- Sales by month
create or replace view public.v_sales_by_month as
select
  i.org_id,
  date_trunc('month', i.created_at) as month,
  count(*) as total_invoices,
  sum(i.total) as total_amount,
  sum(case when i.status = 'paid' then 1 else 0 end)::float / nullif(count(*), 0) as paid_ratio
from public.invoices i
group by i.org_id, date_trunc('month', i.created_at);

-- Clients activity
create or replace view public.v_clients_activity as
select
  c.org_id,
  date_trunc('month', c.created_at) as period,
  count(*) as new_clients,
  count(distinct case
    when exists (
      select 1 from public.invoices i
      where i.client_id = c.id
        and i.created_at >= date_trunc('month', current_date)
    ) then c.id
  end) as active_clients
from public.clients c
group by c.org_id, date_trunc('month', c.created_at);

-- Top products
create or replace view public.v_products_top as
select
  p.org_id,
  date_trunc('month', i.created_at) as period,
  p.id as product_id,
  p.name as product_name,
  sum((item->>'quantity')::numeric) as qty_sold,
  sum((item->>'total')::numeric) as amount
from public.products p
join public.invoices i on i.org_id = p.org_id
cross join lateral jsonb_array_elements(i.items) as item
where (item->>'product_id')::uuid = p.id
group by p.org_id, date_trunc('month', i.created_at), p.id, p.name;

-- IA usage summary
create or replace view public.v_ia_usage_summary as
select
  org_id,
  date_trunc('month', created_at) as period,
  module,
  count(*) as total_requests,
  sum(tokens_input + tokens_output) as total_tokens,
  sum(cost_cents) as total_cost_cents,
  avg(duration_ms) as avg_duration_ms
from public.ia_logs
group by org_id, date_trunc('month', created_at), module;

comment on view public.v_sales_by_month is 'Monthly sales aggregation';
comment on view public.v_clients_activity is 'Monthly client activity metrics';
comment on view public.v_products_top is 'Top selling products by month';
comment on view public.v_ia_usage_summary is 'AI usage summary by org and module';
