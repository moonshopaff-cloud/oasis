-- Consolidated schema for advanced modules (POS, accounting, IA, etc.)
-- Generated from the legacy m_*.sql files to ensure they are applied remotely.
do $$
declare
  module_tables constant jsonb := jsonb_build_array(
    jsonb_build_object('table', 'mod_accounting'),
    jsonb_build_object('table', 'mod_ai_copilot'),
    jsonb_build_object('table', 'mod_allergens'),
    jsonb_build_object('table', 'mod_anomaly_detection'),
    jsonb_build_object('table', 'mod_banking'),
    jsonb_build_object('table', 'mod_barcodes'),
    jsonb_build_object('table', 'mod_catalog'),
    jsonb_build_object('table', 'mod_delivery'),
    jsonb_build_object('table', 'mod_demand_forecast'),
    jsonb_build_object('table', 'mod_expenses'),
    jsonb_build_object('table', 'mod_fec_export'),
    jsonb_build_object('table', 'mod_feeds'),
    jsonb_build_object('table', 'mod_inventory'),
    jsonb_build_object('table', 'mod_invoicing'),
    jsonb_build_object('table', 'mod_kds'),
    jsonb_build_object('table', 'mod_marketplace_hub'),
    jsonb_build_object('table', 'mod_menu'),
    jsonb_build_object('table', 'mod_ocr_invoices'),
    jsonb_build_object('table', 'mod_payments'),
    jsonb_build_object('table', 'mod_payroll_basic'),
    jsonb_build_object('table', 'mod_pos'),
    jsonb_build_object('table', 'mod_price_rules'),
    jsonb_build_object('table', 'mod_purchase_orders'),
    jsonb_build_object('table', 'mod_quotations'),
    jsonb_build_object('table', 'mod_recommendations'),
    jsonb_build_object('table', 'mod_reservations'),
    jsonb_build_object('table', 'mod_shipping'),
    jsonb_build_object('table', 'mod_shopify_sync'),
    jsonb_build_object('table', 'mod_subscriptions'),
    jsonb_build_object('table', 'mod_suppliers'),
    jsonb_build_object('table', 'mod_support_bot'),
    jsonb_build_object('table', 'mod_tables'),
    jsonb_build_object('table', 'mod_vat'),
    jsonb_build_object('table', 'mod_warehouses'),
    jsonb_build_object('table', 'mod_webhooks'),
    jsonb_build_object('table', 'mod_woo_sync')
  );
  item jsonb;
  table_name text;
  policy_name text;
  constraint_name text;
begin
  for item in select * from jsonb_array_elements(module_tables)
  loop
    table_name := item->>'table';
    policy_name := format('p_%s_isolation', table_name);
    constraint_name := format('%s_company_unique', table_name);

    execute format(
      'create table if not exists public.%I (
         id uuid primary key default gen_random_uuid(),
         company_id uuid not null default current_company_id(),
         data jsonb not null default ''{}''::jsonb,
         created_at timestamptz not null default now(),
         updated_at timestamptz not null default now()
       )', table_name);

    execute format('alter table public.%I enable row level security', table_name);
    execute format('drop policy if exists %I on public.%I', policy_name, table_name);
    execute format(
      'create policy %I on public.%I
         for all using (company_id = current_company_id())',
      policy_name,
      table_name
    );

    if not exists (
      select 1 from pg_constraint
      where conname = constraint_name
    ) then
      execute format(
        'alter table public.%I
           add constraint %I unique (company_id)',
        table_name,
        constraint_name
      );
    end if;
  end loop;
end
$$;
