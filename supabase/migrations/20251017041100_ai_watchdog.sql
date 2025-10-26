-- 002_ai_watchdog.sql
create table if not exists ai_watchdog_logs (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null,
  source text not null,
  level text not null check (level in ('info','warning','error','critical')),
  message text not null,
  created_at timestamp with time zone default now()
);
create index if not exists idx_watchdog_company on ai_watchdog_logs(company_id);
create index if not exists idx_watchdog_level on ai_watchdog_logs(level);

create table if not exists ai_watchdog_reports (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null,
  summary text not null,
  recommendations jsonb not null,
  created_at timestamp with time zone default now()
);

alter table ai_watchdog_logs enable row level security;
alter table ai_watchdog_reports enable row level security;

create policy "company_can_read_logs" on ai_watchdog_logs
for select using (true);

create policy "company_can_insert_logs" on ai_watchdog_logs
for insert with check (true);

create policy "company_can_read_reports" on ai_watchdog_reports
for select using (true);

create policy "company_can_insert_reports" on ai_watchdog_reports
for insert with check (true);
