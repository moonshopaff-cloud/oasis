create table if not exists public.changelog (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,
  title text not null,
  body text not null,
  published_at timestamptz not null default timezone('utc', now()),
  is_pinned boolean not null default false
);

alter table public.changelog enable row level security;

drop policy if exists changelog_select_all on public.changelog;
create policy changelog_select_all
  on public.changelog
  for select
  using (
    org_id is null
    or org_id = public.request_org_id()
    or public.request_role() in ('owner', 'admin', 'auditor')
  );

create table if not exists public.status_banners (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,
  message text not null,
  level text not null default 'info' check (level in ('info','warning','incident')),
  active boolean not null default true,
  created_at timestamptz not null default timezone('utc', now())
);

alter table public.status_banners enable row level security;

drop policy if exists status_banners_select on public.status_banners;
create policy status_banners_select
  on public.status_banners
  for select
  using (
    (org_id is null or org_id = public.request_org_id())
    and (active = true or public.request_role() in ('owner','admin','auditor'))
  );

create table if not exists public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete set null,
  user_id uuid references auth.users(id) on delete set null,
  email text,
  kind text not null check (kind in ('feedback','demo','issue')),
  message text not null,
  status text not null default 'open' check (status in ('open','ack','closed')),
  metadata jsonb,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz
);

alter table public.support_tickets enable row level security;

drop policy if exists support_tickets_insert_self on public.support_tickets;
create policy support_tickets_insert_self
  on public.support_tickets
  for insert
  with check (
    (auth.uid() is null and org_id is null)
    or org_id = public.request_org_id()
  );

drop policy if exists support_tickets_select_self on public.support_tickets;
create policy support_tickets_select_self
  on public.support_tickets
  for select
  using (
    org_id = public.request_org_id()
    or auth.uid() = user_id
    or public.request_role() in ('owner','admin','auditor')
  );

drop policy if exists support_tickets_update_admin on public.support_tickets;
create policy support_tickets_update_admin
  on public.support_tickets
  for update
  using ( public.request_role() in ('owner','admin','auditor') )
  with check ( public.request_role() in ('owner','admin','auditor') );

create table if not exists public.nps_responses (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,
  user_id uuid references auth.users(id) on delete set null,
  score int not null check (score between 0 and 10),
  comment text,
  created_at timestamptz not null default timezone('utc', now())
);

alter table public.nps_responses enable row level security;

drop policy if exists nps_responses_insert_self on public.nps_responses;
create policy nps_responses_insert_self
  on public.nps_responses
  for insert
  with check (
    org_id = public.request_org_id()
    or org_id is null
  );

drop policy if exists nps_responses_select_admin on public.nps_responses;
create policy nps_responses_select_admin
  on public.nps_responses
  for select
  using (
    org_id = public.request_org_id()
    or public.request_role() in ('owner','admin','auditor')
  );

create table if not exists public.legal_documents (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('terms','privacy')),
  version text not null,
  content text not null,
  published_at timestamptz not null default timezone('utc', now()),
  is_active boolean not null default true
);

alter table public.legal_documents enable row level security;

drop policy if exists legal_documents_select_all on public.legal_documents;
create policy legal_documents_select_all
  on public.legal_documents
  for select
  using ( true );

create table if not exists public.user_consent_versions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references public.organisations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  terms_version text,
  privacy_version text,
  created_at timestamptz not null default timezone('utc', now())
);

alter table public.user_consent_versions enable row level security;

drop policy if exists user_consent_versions_select_self on public.user_consent_versions;
create policy user_consent_versions_select_self
  on public.user_consent_versions
  for select
  using (
    user_id = auth.uid()
    or org_id = public.request_org_id()
    or public.request_role() in ('owner','admin','auditor')
  );

drop policy if exists user_consent_versions_insert_self on public.user_consent_versions;
create policy user_consent_versions_insert_self
  on public.user_consent_versions
  for insert
  with check (
    user_id = auth.uid()
    or org_id = public.request_org_id()
  );

alter table public.user_consents
  add column if not exists terms_version text,
  add column if not exists privacy_version text;
