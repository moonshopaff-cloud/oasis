-- 0002_rls_policies.sql
-- Row Level Security policies and helper functions

create or replace function public.request_org_id()
returns uuid language sql stable as $$
select nullif(current_setting('request.jwt.claims.org_id', true), '')::uuid;
$$;

create or replace function public.request_role()
returns text language sql stable as $$
select coalesce(nullif(current_setting('request.jwt.claims.role', true), ''), 'anonymous');
$$;

create or replace function public.request_user_id()
returns uuid language sql stable as $$
select coalesce(auth.uid(), nullif(current_setting('request.jwt.claims.sub', true), '')::uuid);
$$;

-- Enable RLS

alter table public.organisations enable row level security;
alter table public.users_profiles enable row level security;
alter table public.org_members enable row level security;
alter table public.user_consents enable row level security;
alter table public.products enable row level security;
alter table public.product_media enable row level security;
alter table public.clients enable row level security;
alter table public.documents enable row level security;
alter table public.document_lines enable row level security;
alter table public.invoice_counters enable row level security;
alter table public.notifications_log enable row level security;
alter table public.audit_log enable row level security;
alter table public.modules enable row level security;
alter table public.organisation_modules enable row level security;
alter table public.features_flags enable row level security;
alter table public.billing_links enable row level security;
alter table public.exports_log enable row level security;
alter table public.rgpd_requests enable row level security;
alter table public.ai_logs enable row level security;
alter table public.storage_usage enable row level security;

-- Organisations

create policy organisations_access on public.organisations
for select using (
  id = public.request_org_id()
  or owner_user_id = public.request_user_id()
  or exists (
    select 1 from public.org_members m
    where m.org_id = organisations.id
      and m.user_id = public.request_user_id()
      and m.status = 'active'
  )
);

create policy organisations_manage on public.organisations
for update using (
  owner_user_id = public.request_user_id()
  or exists (
    select 1 from public.org_members m
    where m.org_id = organisations.id
      and m.user_id = public.request_user_id()
      and m.role in ('owner','admin')
      and m.status = 'active'
  )
)
with check (true);

-- user profiles (self or organisation peers)

create policy user_profiles_self on public.users_profiles
for select using (
  users_profiles.user_id = public.request_user_id()
  or exists (
    select 1 from public.org_members m
    where m.user_id = users_profiles.user_id
      and m.org_id = public.request_org_id()
      and m.status = 'active'
  )
);

create policy user_profiles_update on public.users_profiles
for update using (users_profiles.user_id = public.request_user_id())
with check (users_profiles.user_id = public.request_user_id());

-- org members

create policy org_members_select on public.org_members
for select using (org_members.org_id = public.request_org_id());

create policy org_members_manage on public.org_members
for all using (
  org_members.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin')
)
with check (org_members.org_id = public.request_org_id());

-- user consents

create policy user_consents_select on public.user_consents
for select using (
  user_consents.user_id = public.request_user_id()
  or (user_consents.org_id = public.request_org_id() and public.request_role() in ('owner','admin'))
);

create policy user_consents_manage on public.user_consents
for all using (
  user_consents.user_id = public.request_user_id()
)
with check (user_consents.user_id = public.request_user_id());

-- products

create policy products_select on public.products
for select using (products.org_id = public.request_org_id());

create policy products_write on public.products
for all using (
  products.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin','manager','staff')
)
with check (products.org_id = public.request_org_id());

-- product media

create policy product_media_select on public.product_media
for select using (product_media.org_id = public.request_org_id());

create policy product_media_write on public.product_media
for all using (
  product_media.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin','manager','staff')
)
with check (product_media.org_id = public.request_org_id());

-- clients

create policy clients_select on public.clients
for select using (clients.org_id = public.request_org_id());

create policy clients_write on public.clients
for all using (
  clients.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin','manager','staff')
)
with check (clients.org_id = public.request_org_id());

-- documents

create policy documents_select on public.documents
for select using (documents.org_id = public.request_org_id());

create policy documents_write on public.documents
for all using (
  documents.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin','manager','staff')
)
with check (documents.org_id = public.request_org_id());

-- document lines

create policy document_lines_select on public.document_lines
for select using (document_lines.org_id = public.request_org_id());

create policy document_lines_write on public.document_lines
for all using (
  document_lines.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin','manager','staff')
)
with check (document_lines.org_id = public.request_org_id());

-- invoice counters owner/admin only

create policy invoice_counters_manage on public.invoice_counters
for all using (
  invoice_counters.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin')
);

-- notifications (owner/admin/manager read)

create policy notifications_select on public.notifications_log
for select using (
  notifications_log.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin','manager')
);

-- audit log (owner/admin)

create policy audit_select on public.audit_log
for select using (
  audit_log.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin')
);

create policy audit_insert on public.audit_log
for insert with check (
  auth.uid() is not null
);

-- modules (read all, manage owner/admin)

create policy modules_select on public.modules
for select using (true);

create policy org_modules_select on public.organisation_modules
for select using (organisation_modules.org_id = public.request_org_id());

create policy org_modules_write on public.organisation_modules
for all using (
  organisation_modules.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin')
)
with check (organisation_modules.org_id = public.request_org_id());

-- features flags

create policy features_select on public.features_flags
for select using (coalesce(features_flags.org_id, public.request_org_id()) = public.request_org_id());

create policy features_write on public.features_flags
for all using (
  features_flags.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin')
)
with check (features_flags.org_id = public.request_org_id());

-- billing links

create policy billing_select on public.billing_links
for select using (
  billing_links.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin')
);

create policy billing_update on public.billing_links
for update using (
  billing_links.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin')
)
with check (billing_links.org_id = public.request_org_id());

-- exports log

create policy exports_select on public.exports_log
for select using (exports_log.org_id = public.request_org_id());

create policy exports_insert on public.exports_log
for insert with check (exports_log.org_id = public.request_org_id());

-- RGPD requests

create policy rgpd_select on public.rgpd_requests
for select using (rgpd_requests.org_id = public.request_org_id());

create policy rgpd_insert on public.rgpd_requests
for insert with check (rgpd_requests.org_id = public.request_org_id());

create policy rgpd_update on public.rgpd_requests
for update using (
  rgpd_requests.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin')
)
with check (rgpd_requests.org_id = public.request_org_id());

-- ai_logs

create policy ai_logs_select on public.ai_logs
for select using (ai_logs.org_id = public.request_org_id());

create policy ai_logs_insert on public.ai_logs
for insert with check (ai_logs.org_id = public.request_org_id());

create policy ai_logs_update on public.ai_logs
for update using (
  ai_logs.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin')
)
with check (ai_logs.org_id = public.request_org_id());

-- storage usage

create policy storage_usage_select on public.storage_usage
for select using (storage_usage.org_id = public.request_org_id());

create policy storage_usage_update on public.storage_usage
for update using (
  storage_usage.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin')
)
with check (storage_usage.org_id = public.request_org_id());
