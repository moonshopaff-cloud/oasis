
alter table public.user_consents
  add column if not exists accepted_terms boolean not null default false,
  add column if not exists accepted_privacy boolean not null default false,
  add column if not exists ip_address text;

update public.user_consents
set accepted_terms = consent_rgpd,
    accepted_privacy = consent_rgpd
where consent_rgpd = true;

alter table public.audit_log
  add column if not exists details jsonb not null default '{}'::jsonb;

comment on column public.audit_log.details is 'Structured metadata for the audited action.';
