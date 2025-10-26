-- demo_data.sql
-- Sample data for local testing in simulation mode

insert into public.clients (org_id, type, company, email, billing_address)
select fo.id, 'b2b', 'ACME Corp', 'contact@acme.test', jsonb_build_object('line1', '1 rue de la Demo')
from public.organisations fo
where not exists (
  select 1 from public.clients c where c.org_id = fo.id
);

insert into public.products (org_id, sku, name, description, type, price_ht, tax_rate)
select fo.id, 'SKU-001', 'Service mensuel', 'Abonnement support', 'service', 99, 20
from public.organisations fo
where not exists (
  select 1 from public.products p where p.org_id = fo.id
);

with first_org as (
  select id from public.organisations order by created_at asc limit 1
),
product_row as (
  select price_ht, tax_rate from public.products where org_id = (select id from first_org) order by created_at asc limit 1
),
client_row as (
  select id from public.clients where org_id = (select id from first_org) order by created_at asc limit 1
),
new_invoice as (
  insert into public.documents (org_id, doc_type, status, client_id, currency, total_ht, total_tva, total_ttc, issued_at, due_at, meta)
  select
    fo.id,
    'invoice',
    'issued',
    cr.id,
    'EUR',
    pr.price_ht,
    pr.price_ht * (pr.tax_rate / 100),
    pr.price_ht + pr.price_ht * (pr.tax_rate / 100),
    timezone('utc', now()),
    timezone('utc', now()) + interval '15 days',
    jsonb_build_object('last_overdue_stage', 0)
  from first_org fo
  join client_row cr on true
  join product_row pr on true
  where not exists (
    select 1 from public.documents d where d.org_id = fo.id and d.doc_type = 'invoice'
  )
  returning id, org_id
)
insert into public.document_lines (org_id, document_id, description, qty, unit_price_ht, tax_rate, discount_rate, line_total_ht, position)
select
  ni.org_id,
  ni.id,
  'Service mensuel',
  1,
  pr.price_ht,
  pr.tax_rate,
  0,
  pr.price_ht,
  1
from new_invoice ni
join product_row pr on true;
