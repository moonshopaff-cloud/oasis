-- 001_ai_licenses.sql
create table if not exists ai_licenses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  company_id uuid not null,
  modules text[] not null,
  valid_until date,
  status text not null default 'active' check (status in ('active','expired','revoked')),
  created_at timestamp with time zone default now()
);
create index if not exists idx_ai_licenses_company on ai_licenses(company_id);
create index if not exists idx_ai_licenses_user on ai_licenses(user_id);
alter table ai_licenses enable row level security;
create policy "owner_can_read" on ai_licenses for select using (auth.uid() = user_id);
create policy "owner_can_insert" on ai_licenses for insert with check (auth.uid() = user_id);
create policy "owner_can_update" on ai_licenses for update using (auth.uid() = user_id);
create policy "owner_can_delete" on ai_licenses for delete using (auth.uid() = user_id);
