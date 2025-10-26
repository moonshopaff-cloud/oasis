-- 0001_init_core.sql
-- Initial schema for Oasis (organisations, users, catalogue, CRM, documents, modules, quotas)

create extension if not exists "pgcrypto";
create extension if not exists "uuid-ossp";

create table public.organisations (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    siret text,
    vat_number text,
    country_code char(2) not null default 'FR',
    currency char(3) not null default 'EUR',
    logo_url text,
    address jsonb,
    legal_mentions text,
    owner_user_id uuid not null,
    plan text not null default 'free',
    quota_users int not null default 3,
    quota_products int not null default 50,
    quota_clients int not null default 100,
    quota_documents int not null default 100,
    quota_storage_mb int not null default 1024,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now())
);

create table public.users_profiles (
    user_id uuid primary key,
    display_name text,
    locale text default 'fr-FR',
    avatar_url text,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now())
);

create table public.org_members (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    user_id uuid not null,
    role text not null check (role in ('owner','admin','manager','staff','auditor')),
    status text not null default 'active' check (status in ('active','invited','suspended')),
    invited_at timestamptz default timezone('utc', now()),
    joined_at timestamptz,
    created_at timestamptz not null default timezone('utc', now()),
    unique (org_id, user_id)
);

create table public.user_consents (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null,
    org_id uuid not null references public.organisations(id) on delete cascade,
    consent_marketing boolean not null default false,
    consent_rgpd boolean not null default false,
    consent_ai boolean not null default false,
    consented_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    unique (user_id, org_id)
);

create table public.products (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    sku text,
    name text not null,
    description text,
    type text not null default 'product' check (type in ('product','service')),
    price_ht numeric(12,2) not null default 0,
    tax_rate numeric(5,2) not null default 20,
    active boolean not null default true,
    stock_quantity numeric(12,2),
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now())
);

create table public.product_media (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    product_id uuid not null references public.products(id) on delete cascade,
    file_url text not null,
    created_at timestamptz not null default timezone('utc', now())
);

create table public.clients (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    type text not null default 'b2b' check (type in ('b2b','b2c')),
    company text,
    first_name text,
    last_name text,
    email text,
    phone text,
    billing_address jsonb,
    shipping_address jsonb,
    vat_number text,
    siret text,
    notes text,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now())
);

create table public.documents (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    doc_type text not null check (doc_type in ('quote','order','invoice')),
    number text,
    status text not null default 'draft',
    client_id uuid not null references public.clients(id),
    currency char(3) not null default 'EUR',
    total_ht numeric(14,2) not null default 0,
    total_tva numeric(14,2) not null default 0,
    total_ttc numeric(14,2) not null default 0,
    issued_at timestamptz,
    due_at timestamptz,
    meta jsonb default '{}'::jsonb,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now())
);

create table public.document_lines (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    document_id uuid not null references public.documents(id) on delete cascade,
    product_id uuid references public.products(id),
    description text not null,
    qty numeric(12,2) not null default 1,
    unit_price_ht numeric(12,2) not null default 0,
    tax_rate numeric(5,2) not null default 20,
    discount_rate numeric(5,2) not null default 0,
    line_total_ht numeric(14,2) not null default 0,
    position int not null default 1
);

create table public.invoice_counters (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    year int not null,
    next_seq int not null default 1,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    unique (org_id, year)
);

create table public.notifications_log (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    channel text not null,
    recipient text not null,
    template text not null,
    payload jsonb not null,
    status text not null default 'pending',
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now())
);

create table public.audit_log (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    user_id uuid,
    action text not null,
    entity text not null,
    entity_id uuid,
    ip inet,
    user_agent text,
    created_at timestamptz not null default timezone('utc', now())
);

create table public.modules (
    id uuid primary key default gen_random_uuid(),
    code text not null unique,
    name text not null,
    kind text not null check (kind in ('core','micro','pack','standard')),
    price_cents int not null default 0,
    description text,
    metadata jsonb default '{}'::jsonb,
    created_at timestamptz not null default timezone('utc', now())
);

create table public.organisation_modules (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    module_id uuid not null references public.modules(id) on delete cascade,
    status text not null default 'inactive' check (status in ('active','inactive')),
    activated_at timestamptz,
    deactivated_at timestamptz,
    unique (org_id, module_id)
);

create table public.features_flags (
    id uuid primary key default gen_random_uuid(),
    org_id uuid references public.organisations(id) on delete cascade,
    flag text not null,
    value jsonb not null default jsonb_build_object('enabled', true),
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    unique (org_id, flag)
);

create table public.billing_links (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    stripe_customer_id text,
    stripe_subscription_id text,
    status text not null default 'inactive',
    last_invoice_url text,
    created_at timestamptz not null default timezone('utc', now()),
    updated_at timestamptz not null default timezone('utc', now()),
    unique (org_id)
);

create table public.exports_log (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    export_type text not null,
    params jsonb,
    file_url text,
    status text not null default 'pending',
    created_at timestamptz not null default timezone('utc', now())
);

create table public.rgpd_requests (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    user_id uuid,
    request_type text not null check (request_type in ('export','erase')),
    status text not null default 'pending' check (status in ('pending','processing','completed','failed')),
    result_url text,
    created_at timestamptz not null default timezone('utc', now()),
    processed_at timestamptz
);

create table public.ai_logs (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    user_id uuid,
    prompt text not null,
    response jsonb,
    status text not null default 'suggested' check (status in ('suggested','approved','rejected')),
    requires_validation boolean not null default false,
    created_at timestamptz not null default timezone('utc', now()),
    validated_at timestamptz
);

create table public.storage_usage (
    id uuid primary key default gen_random_uuid(),
    org_id uuid not null references public.organisations(id) on delete cascade,
    bucket text not null,
    usage_mb numeric(14,2) not null default 0,
    updated_at timestamptz not null default timezone('utc', now()),
    unique (org_id, bucket)
);

-- Indexes

create index idx_org_members_org on public.org_members(org_id);
create index idx_products_org on public.products(org_id);
create index idx_clients_org on public.clients(org_id);
create index idx_documents_org_type on public.documents(org_id, doc_type);
create index idx_documents_status on public.documents(status);
create index idx_document_lines_doc on public.document_lines(document_id);
create index idx_notifications_org on public.notifications_log(org_id);
create index idx_audit_org on public.audit_log(org_id);
create index idx_org_modules_org on public.organisation_modules(org_id);
create index idx_features_org_flag on public.features_flags(org_id, flag);
create index idx_exports_org on public.exports_log(org_id, created_at desc);
create index idx_rgpd_org on public.rgpd_requests(org_id, created_at desc);
create index idx_user_consents_user_org on public.user_consents(user_id, org_id);
create index idx_ai_logs_org_created on public.ai_logs(org_id, created_at desc);
create index idx_storage_usage_org on public.storage_usage(org_id);

comment on table public.organisations is 'Multi-tenant organisations with freemium quotas enforced via triggers.';
comment on table public.user_consents is 'Stores per-user consent for RGPD, marketing, AI actions.';
comment on table public.ai_logs is 'Audit log for AI interactions and approvals.';
