-- 0003_functions_triggers.sql
-- Core functions, quotas, triggers, and helper utilities

create or replace function public.fn_next_invoice_number(p_org_id uuid, p_issue_at timestamptz default timezone('utc', now()))
returns text
language plpgsql
as $$
declare
  v_year int := extract(year from coalesce(p_issue_at, timezone('utc', now())));
  v_seq int;
begin
  loop
    update public.invoice_counters
      set next_seq = next_seq + 1,
          updated_at = timezone('utc', now())
      where org_id = p_org_id
        and year = v_year
      returning next_seq - 1 into v_seq;

    if found then
      exit;
    end if;

    begin
      insert into public.invoice_counters (org_id, year, next_seq)
      values (p_org_id, v_year, 2)
      returning 1 into v_seq;
      exit;
    exception when unique_violation then
      -- retry
    end;
  end loop;

  return format('CMP-%s-%s', v_year, lpad(v_seq::text, 5, '0'));
end;
$$;

comment on function public.fn_next_invoice_number is 'Generates CMP-YYYY-00001 compliant invoice numbers per organisation.';

create or replace function public.fn_rgpd_export(p_org_id uuid, p_user_id uuid)
returns jsonb
language sql
as $$
with org as (
  select * from public.organisations where id = p_org_id
),
clients as (
  select * from public.clients where org_id = p_org_id
),
documents as (
  select * from public.documents where org_id = p_org_id
),
lines as (
  select * from public.document_lines where org_id = p_org_id
),
consents as (
  select * from public.user_consents where org_id = p_org_id and user_id = p_user_id
)
select jsonb_build_object(
  'organisation', coalesce((select to_jsonb(o) from org o limit 1), '{}'::jsonb),
  'clients', coalesce((select jsonb_agg(to_jsonb(c)) from clients c), '[]'::jsonb),
  'documents', coalesce((select jsonb_agg(to_jsonb(d)) from documents d), '[]'::jsonb),
  'document_lines', coalesce((select jsonb_agg(to_jsonb(l)) from lines l), '[]'::jsonb),
  'user_consents', coalesce((select jsonb_agg(to_jsonb(cs)) from consents cs), '[]'::jsonb)
);
$$;

comment on function public.fn_rgpd_export is 'Returns a JSON export of an organisation''s data for RGPD compliance.';

create or replace function public.fn_document_invoice_number()
returns trigger
language plpgsql
as $$
begin
  if new.doc_type = 'invoice' and (new.number is null or new.number = '') then
    new.number := public.fn_next_invoice_number(new.org_id, coalesce(new.issued_at, timezone('utc', now())));
  end if;
  return new;
end;
$$;

create or replace function public.fn_document_number_guard()
returns trigger
language plpgsql
as $$
begin
  if old.doc_type = 'invoice' and new.number is distinct from old.number then
    raise exception 'Invoice number is immutable once assigned';
  end if;
  return new;
end;
$$;

create or replace function public.fn_audit_log()
returns trigger
language plpgsql
as $$
declare
  v_entity text := tg_table_name;
  v_entity_id uuid := coalesce(coalesce(new.id, old.id), gen_random_uuid());
  v_org uuid := coalesce(new.org_id, old.org_id);
  v_action text := lower(tg_op);
begin
  if v_org is null then
    return coalesce(new, old);
  end if;

  insert into public.audit_log (org_id, user_id, action, entity, entity_id, created_at)
  values (
    v_org,
    public.request_user_id(),
    v_action,
    v_entity,
    v_entity_id,
    timezone('utc', now())
  );

  return coalesce(new, old);
end;
$$;

create or replace function public.fn_documents_notify()
returns trigger
language plpgsql
as $$
declare
  v_template text;
  v_email text;
begin
  select email into v_email from public.clients where id = new.client_id;
  if v_email is null then
    return new;
  end if;

  if new.doc_type = 'invoice' then
    if new.status = 'paid' then
      v_template := 'invoice_paid';
    elsif new.status in ('issued','sent') then
      v_template := 'invoice_issued';
    end if;
  elsif new.doc_type = 'quote' and new.status = 'sent' then
    v_template := 'quote_sent';
  end if;

  if v_template is not null then
    insert into public.notifications_log (org_id, channel, recipient, template, payload, status)
    values (
      new.org_id,
      'email',
      v_email,
      v_template,
      jsonb_build_object('document_id', new.id, 'number', new.number, 'status', new.status),
      'pending'
    );
  end if;

  return new;
end;
$$;

-- Freemium quota enforcement

create or replace function public.fn_check_quota()
returns trigger
language plpgsql
as $$
declare
  v_org record;
  v_count int;
  v_limit int;
begin
  select * into v_org from public.organisations where id = coalesce(new.org_id, old.org_id);
  if v_org.plan <> 'free' then
    return coalesce(new, old);
  end if;

  if tg_table_name = 'org_members' then
    select count(*) into v_count from public.org_members where org_id = v_org.id and status = 'active';
    v_limit := v_org.quota_users;
  elsif tg_table_name = 'products' then
    select count(*) into v_count from public.products where org_id = v_org.id;
    v_limit := v_org.quota_products;
  elsif tg_table_name = 'clients' then
    select count(*) into v_count from public.clients where org_id = v_org.id;
    v_limit := v_org.quota_clients;
  elsif tg_table_name = 'documents' then
    select count(*) into v_count from public.documents where org_id = v_org.id;
    v_limit := v_org.quota_documents;
  else
    return coalesce(new, old);
  end if;

  if v_count > v_limit then
    raise exception 'Quota exceeded for %: % > %', tg_table_name, v_count, v_limit;
  end if;

  return coalesce(new, old);
end;
$$;

-- Triggers

drop trigger if exists trg_documents_invoice_number on public.documents;
create trigger trg_documents_invoice_number
before insert on public.documents
for each row
execute function public.fn_document_invoice_number();

drop trigger if exists trg_documents_number_guard on public.documents;
create trigger trg_documents_number_guard
before update on public.documents
for each row
execute function public.fn_document_number_guard();

drop trigger if exists trg_documents_notify on public.documents;
create trigger trg_documents_notify
after insert or update on public.documents
for each row
execute function public.fn_documents_notify();

-- Audit triggers

create or replace function public.fn_attach_audit_triggers(table_name text)
returns void
language plpgsql
as $$
declare
  sql text;
begin
  sql := format('drop trigger if exists trg_%1$s_audit on public.%1$s;', table_name);
  execute sql;
  sql := format('create trigger trg_%1$s_audit after insert or update or delete on public.%1$s for each row execute function public.fn_audit_log();', table_name);
  execute sql;
end;
$$;

select public.fn_attach_audit_triggers('products');
select public.fn_attach_audit_triggers('clients');
select public.fn_attach_audit_triggers('documents');
select public.fn_attach_audit_triggers('organisation_modules');
select public.fn_attach_audit_triggers('features_flags');

-- Quota triggers

drop trigger if exists trg_quota_members on public.org_members;
create trigger trg_quota_members
after insert on public.org_members
for each row execute function public.fn_check_quota();

drop trigger if exists trg_quota_products on public.products;
create trigger trg_quota_products
after insert on public.products
for each row execute function public.fn_check_quota();

drop trigger if exists trg_quota_clients on public.clients;
create trigger trg_quota_clients
after insert on public.clients
for each row execute function public.fn_check_quota();

drop trigger if exists trg_quota_documents on public.documents;
create trigger trg_quota_documents
after insert on public.documents
for each row execute function public.fn_check_quota();
