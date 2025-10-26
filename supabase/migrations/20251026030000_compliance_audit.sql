-- =====================================================
-- Migration: Compliance & Audit (C12)
-- Description: RGPD, audit trail, access logs, consents
-- =====================================================

-- =====================================================
-- 1) AUDIT TRAIL
-- =====================================================
create table if not exists public.audit_trail (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.organisations(id) on delete cascade,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null, -- 'create', 'update', 'delete', 'export', 'login', etc.
  entity text not null, -- 'invoice', 'client', 'user', 'consent', etc.
  entity_id uuid,
  ip_address inet,
  user_agent text,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index idx_audit_trail_tenant_created on public.audit_trail(tenant_id, created_at desc);
create index idx_audit_trail_actor on public.audit_trail(actor_id, created_at desc);
create index idx_audit_trail_entity on public.audit_trail(entity, entity_id);
create index idx_audit_trail_action on public.audit_trail(action);

comment on table public.audit_trail is 'Audit trail for all significant actions (RGPD requirement)';

-- RLS policies
alter table public.audit_trail enable row level security;

create policy "audit_trail_select_own_org" on public.audit_trail
  for select
  using (
    tenant_id in (
      select org_id from public.user_roles where user_id = auth.uid()
    )
  );

create policy "audit_trail_insert_service" on public.audit_trail
  for insert
  with check (true); -- Inserts via Edge Functions or triggers

-- =====================================================
-- 2) ACCESS LOGS
-- =====================================================
create table if not exists public.access_logs (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid references public.organisations(id) on delete cascade,
  user_id uuid references auth.users(id) on delete set null,
  resource text not null, -- '/api/v1/invoices', '/admin/reports', etc.
  method text not null, -- 'GET', 'POST', 'PUT', 'DELETE'
  status_code int,
  ip_address inet,
  user_agent text,
  response_time_ms int,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index idx_access_logs_tenant_created on public.access_logs(tenant_id, created_at desc);
create index idx_access_logs_user on public.access_logs(user_id, created_at desc);
create index idx_access_logs_resource on public.access_logs(resource);
create index idx_access_logs_status on public.access_logs(status_code);

comment on table public.access_logs is 'Access logs for security monitoring and rate limiting';

-- RLS policies
alter table public.access_logs enable row level security;

create policy "access_logs_select_admin" on public.access_logs
  for select
  using (
    exists (
      select 1 from public.user_roles
      where user_id = auth.uid()
        and (role = 'admin' or role = 'owner')
        and org_id = access_logs.tenant_id
    )
  );

create policy "access_logs_insert_service" on public.access_logs
  for insert
  with check (true); -- Inserts via Edge Functions

-- =====================================================
-- 3) DATA ERASURE QUEUE (RGPD Right to Erasure)
-- =====================================================
create type erasure_status as enum ('pending', 'processing', 'completed', 'failed');

create table if not exists public.data_erasure_queue (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  tenant_id uuid not null references public.organisations(id) on delete cascade,
  status erasure_status not null default 'pending',
  reason text,
  requested_at timestamptz not null default now(),
  processed_at timestamptz,
  completed_at timestamptz,
  error_message text,
  metadata jsonb default '{}'::jsonb
);

create index idx_erasure_queue_status on public.data_erasure_queue(status, requested_at);
create index idx_erasure_queue_user on public.data_erasure_queue(user_id);
create index idx_erasure_queue_tenant on public.data_erasure_queue(tenant_id, requested_at desc);

comment on table public.data_erasure_queue is 'Queue for RGPD data erasure requests (Art. 17)';

-- RLS policies
alter table public.data_erasure_queue enable row level security;

create policy "erasure_queue_select_own" on public.data_erasure_queue
  for select
  using (
    user_id = auth.uid()
    or exists (
      select 1 from public.user_roles
      where user_id = auth.uid()
        and (role = 'admin' or role = 'owner')
        and org_id = data_erasure_queue.tenant_id
    )
  );

create policy "erasure_queue_insert_own" on public.data_erasure_queue
  for insert
  with check (user_id = auth.uid());

create policy "erasure_queue_update_admin" on public.data_erasure_queue
  for update
  using (
    exists (
      select 1 from public.user_roles
      where user_id = auth.uid()
        and (role = 'admin' or role = 'owner')
        and org_id = data_erasure_queue.tenant_id
    )
  );

-- =====================================================
-- 4) CONSENTS (RGPD Art. 6-7)
-- =====================================================
create type consent_type as enum (
  'terms_of_service',
  'privacy_policy',
  'marketing',
  'analytics',
  'cookies_functional',
  'cookies_analytics',
  'cookies_marketing',
  'data_processing',
  'third_party_sharing'
);

create table if not exists public.consents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  tenant_id uuid references public.organisations(id) on delete cascade,
  consent_type consent_type not null,
  version text not null, -- '1.0', '2.1', etc.
  given boolean not null default false,
  given_at timestamptz,
  revoked_at timestamptz,
  ip_address inet,
  user_agent text,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index idx_consents_user_type on public.consents(user_id, consent_type, tenant_id)
  where revoked_at is null;

create index idx_consents_user on public.consents(user_id, created_at desc);
create index idx_consents_tenant on public.consents(tenant_id, created_at desc);
create index idx_consents_type on public.consents(consent_type);

comment on table public.consents is 'User consents for RGPD compliance (Art. 6-7)';

-- RLS policies
alter table public.consents enable row level security;

create policy "consents_select_own" on public.consents
  for select
  using (
    user_id = auth.uid()
    or exists (
      select 1 from public.user_roles
      where user_id = auth.uid()
        and (role = 'admin' or role = 'owner')
        and org_id = consents.tenant_id
    )
  );

create policy "consents_insert_own" on public.consents
  for insert
  with check (user_id = auth.uid());

create policy "consents_update_own" on public.consents
  for update
  using (user_id = auth.uid());

-- =====================================================
-- 5) DATA RETENTION POLICY
-- =====================================================
create table if not exists public.data_retention_policies (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.organisations(id) on delete cascade,
  entity_type text not null, -- 'audit_trail', 'access_logs', 'invoices', etc.
  retention_days int not null default 2555, -- 7 years (legal requirement for invoices)
  enabled boolean not null default true,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index idx_retention_tenant_entity on public.data_retention_policies(tenant_id, entity_type);

comment on table public.data_retention_policies is 'Data retention policies per tenant and entity type';

-- RLS policies
alter table public.data_retention_policies enable row level security;

create policy "retention_select_admin" on public.data_retention_policies
  for select
  using (
    exists (
      select 1 from public.user_roles
      where user_id = auth.uid()
        and (role = 'admin' or role = 'owner')
        and org_id = data_retention_policies.tenant_id
    )
  );

create policy "retention_update_admin" on public.data_retention_policies
  for update
  using (
    exists (
      select 1 from public.user_roles
      where user_id = auth.uid()
        and role = 'owner'
        and org_id = data_retention_policies.tenant_id
    )
  );

-- =====================================================
-- 6) DEFAULT RETENTION POLICIES
-- =====================================================
-- Insert default retention policies for existing orgs
insert into public.data_retention_policies (tenant_id, entity_type, retention_days)
select
  o.id,
  entity,
  days
from public.organisations o
cross join (
  values
    ('audit_trail', 2555),    -- 7 years
    ('access_logs', 365),     -- 1 year
    ('invoices', 3650),       -- 10 years (legal)
    ('quotes', 730),          -- 2 years
    ('clients', 2555),        -- 7 years
    ('products', 1825)        -- 5 years
) as t(entity, days)
on conflict (tenant_id, entity_type) do nothing;

-- =====================================================
-- 7) HELPER FUNCTION: Log Audit Event
-- =====================================================
create or replace function public.log_audit_event(
  p_tenant_id uuid,
  p_actor_id uuid,
  p_action text,
  p_entity text,
  p_entity_id uuid default null,
  p_metadata jsonb default '{}'::jsonb
) returns uuid
language plpgsql
security definer
as $$
declare
  v_event_id uuid;
  v_ip_address inet;
  v_user_agent text;
begin
  -- Get request context (if available)
  v_ip_address := current_setting('request.headers', true)::json->>'x-forwarded-for';
  v_user_agent := current_setting('request.headers', true)::json->>'user-agent';

  insert into public.audit_trail (
    tenant_id,
    actor_id,
    action,
    entity,
    entity_id,
    ip_address,
    user_agent,
    metadata
  ) values (
    p_tenant_id,
    p_actor_id,
    p_action,
    p_entity,
    p_entity_id,
    v_ip_address,
    v_user_agent,
    p_metadata
  ) returning id into v_event_id;

  return v_event_id;
end;
$$;

-- =====================================================
-- 8) HELPER FUNCTION: Log Access
-- =====================================================
create or replace function public.log_access(
  p_tenant_id uuid,
  p_user_id uuid,
  p_resource text,
  p_method text,
  p_status_code int,
  p_response_time_ms int default null,
  p_metadata jsonb default '{}'::jsonb
) returns uuid
language plpgsql
security definer
as $$
declare
  v_log_id uuid;
  v_ip_address inet;
  v_user_agent text;
begin
  v_ip_address := current_setting('request.headers', true)::json->>'x-forwarded-for';
  v_user_agent := current_setting('request.headers', true)::json->>'user-agent';

  insert into public.access_logs (
    tenant_id,
    user_id,
    resource,
    method,
    status_code,
    ip_address,
    user_agent,
    response_time_ms,
    metadata
  ) values (
    p_tenant_id,
    p_user_id,
    p_resource,
    p_method,
    p_status_code,
    v_ip_address,
    v_user_agent,
    p_response_time_ms,
    p_metadata
  ) returning id into v_log_id;

  return v_log_id;
end;
$$;

-- =====================================================
-- 9) CRON JOB: Cleanup old logs based on retention
-- =====================================================
-- Note: Actual CRON setup via Supabase dashboard or pg_cron
-- Example query to be scheduled:
/*
select public.cleanup_old_data();
*/

create or replace function public.cleanup_old_data()
returns void
language plpgsql
security definer
as $$
begin
  -- Clean audit_trail based on retention policy
  delete from public.audit_trail
  where (tenant_id, created_at) in (
    select at.tenant_id, at.created_at
    from public.audit_trail at
    join public.data_retention_policies drp
      on drp.tenant_id = at.tenant_id
      and drp.entity_type = 'audit_trail'
      and drp.enabled = true
    where at.created_at < now() - (drp.retention_days || ' days')::interval
  );

  -- Clean access_logs
  delete from public.access_logs
  where (tenant_id, created_at) in (
    select al.tenant_id, al.created_at
    from public.access_logs al
    join public.data_retention_policies drp
      on drp.tenant_id = al.tenant_id
      and drp.entity_type = 'access_logs'
      and drp.enabled = true
    where al.created_at < now() - (drp.retention_days || ' days')::interval
  );

  -- Log cleanup event
  insert into public.audit_trail (tenant_id, action, entity, metadata)
  select
    id,
    'data_cleanup',
    'system',
    jsonb_build_object(
      'type', 'scheduled_retention_cleanup',
      'timestamp', now()
    )
  from public.organisations;
end;
$$;

-- =====================================================
-- 10) COMPLIANCE METRICS VIEW
-- =====================================================
create or replace view public.v_compliance_metrics as
select
  o.id as org_id,
  o.name as org_name,
  -- Consent stats
  (select count(*) from public.consents c where c.tenant_id = o.id and c.given = true) as active_consents,
  (select count(*) from public.consents c where c.tenant_id = o.id and c.revoked_at is not null) as revoked_consents,
  -- Erasure queue stats
  (select count(*) from public.data_erasure_queue deq where deq.tenant_id = o.id and deq.status = 'pending') as pending_erasures,
  (select count(*) from public.data_erasure_queue deq where deq.tenant_id = o.id and deq.status = 'completed') as completed_erasures,
  -- Audit stats (last 30 days)
  (select count(*) from public.audit_trail at where at.tenant_id = o.id and at.created_at > now() - interval '30 days') as audit_events_30d,
  -- Access stats (last 24h)
  (select count(*) from public.access_logs al where al.tenant_id = o.id and al.created_at > now() - interval '24 hours') as access_logs_24h,
  -- Retention policies
  (select count(*) from public.data_retention_policies drp where drp.tenant_id = o.id and drp.enabled = true) as active_retention_policies
from public.organisations o;

comment on view public.v_compliance_metrics is 'Compliance metrics per organization';

-- =====================================================
-- 11) GRANT PERMISSIONS
-- =====================================================
grant select on public.audit_trail to authenticated;
grant select on public.access_logs to authenticated;
grant all on public.data_erasure_queue to authenticated;
grant all on public.consents to authenticated;
grant select on public.data_retention_policies to authenticated;
grant update on public.data_retention_policies to authenticated;
grant select on public.v_compliance_metrics to authenticated;
