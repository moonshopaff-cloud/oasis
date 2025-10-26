-- 0005_features_billing_rgpd.sql
-- Additional data structures for flags, billing, RGPD, exports and consent

-- Seed feature flags for all organisations (fallback)

insert into public.features_flags (org_id, flag, value)
select org.id, f.flag, jsonb_build_object('enabled', true)
from public.organisations org
cross join (values
  ('org_identity'),
  ('catalog_basic'),
  ('crm_basic'),
  ('doc_lite'),
  ('notif_core')
) as f(flag)
on conflict (org_id, flag) do nothing;

-- Seed billing links placeholder

insert into public.billing_links (org_id, stripe_customer_id, stripe_subscription_id, status)
select id, null, null, 'inactive' from public.organisations
on conflict (org_id) do nothing;

-- Demo exports / RGPD requests

insert into public.exports_log (org_id, export_type, params, file_url, status)
select id, 'clients', jsonb_build_object('format','csv'), null, 'pending'
from public.organisations
on conflict do nothing;

insert into public.rgpd_requests (org_id, user_id, request_type, status)
select id, owner_user_id, 'export', 'pending'
from public.organisations
on conflict do nothing;
