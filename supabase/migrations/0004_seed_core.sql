-- 0004_seed_core.sql
-- Seed freemium modules, feature flags, demo organisation/user

insert into public.modules (code, name, kind, price_cents, description, metadata)
values
  ('org_identity', 'Identite & Organisations', 'core', 0, 'Gestion de l’organisation, identite visuelle, quotas.', jsonb_build_object('feature_flags', array['org_identity'])),
  ('catalog_basic', 'Catalogue Basic', 'core', 0, 'Catalogue produits/services avec variantes simples.', jsonb_build_object('feature_flags', array['catalog_basic'])),
  ('crm_basic', 'CRM Basic', 'core', 0, 'Gestion clients B2B/B2C, tags, notes.', jsonb_build_object('feature_flags', array['crm_basic'])),
  ('doc_lite', 'Documents Lite', 'core', 0, 'Workflow devis > commande > facture avec PDF et TVA.', jsonb_build_object('feature_flags', array['doc_lite'])),
  ('notif_core', 'Notifications & Exports Core', 'core', 0, 'E-mails transactionnels, exports CSV, audit minimal.', jsonb_build_object('feature_flags', array['notif_core']))
on conflict (code) do nothing;

-- Demo organisation + membership (simulation)

with demo_org as (
  insert into public.organisations (name, owner_user_id, plan)
  values ('Oasis Demo', gen_random_uuid(), 'free')
  returning id, owner_user_id
)
insert into public.org_members (org_id, user_id, role, status)
select id, owner_user_id, 'owner', 'active' from demo_org;

-- Activate core modules for demo org

insert into public.organisation_modules (org_id, module_id, status, activated_at)
select demo.id, modules.id, 'active', timezone('utc', now())
from (select id from public.organisations order by created_at asc limit 1) as demo
cross join public.modules
where modules.kind = 'core'
on conflict (org_id, module_id) do update set status = 'active', activated_at = excluded.activated_at;

-- Feature flags defaults per module

insert into public.features_flags (org_id, flag, value)
select demo.id, flag, jsonb_build_object('enabled', true)
from (
  select 'org_identity'::text as flag union all
  select 'catalog_basic' union all
  select 'crm_basic' union all
  select 'doc_lite' union all
  select 'notif_core'
) as flags
cross join (select id from public.organisations order by created_at asc limit 1) as demo
on conflict (org_id, flag) do update set value = excluded.value, updated_at = timezone('utc', now());
