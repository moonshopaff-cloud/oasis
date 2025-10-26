-- 20251026010000_api_keys_webhooks.sql
-- Public API and Webhooks infrastructure

-- =====================================================
-- API Keys Table
-- =====================================================

create table if not exists public.api_keys (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,
  name text not null,
  key_hash text not null unique, -- bcrypt hash of the actual key
  key_prefix text not null, -- First 8 chars for identification (e.g., "ak_live_")
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  last_used_at timestamptz,
  expires_at timestamptz,
  is_active boolean not null default true,

  -- Permissions
  scopes jsonb not null default '["read"]'::jsonb, -- e.g., ["read", "write", "delete"]

  -- Metadata
  metadata jsonb default '{}'::jsonb,

  constraint api_keys_name_check check (length(name) >= 3)
);

-- Indexes
create index if not exists idx_api_keys_org_id on public.api_keys(org_id);
create index if not exists idx_api_keys_key_hash on public.api_keys(key_hash);
create index if not exists idx_api_keys_key_prefix on public.api_keys(key_prefix);
create index if not exists idx_api_keys_active on public.api_keys(is_active) where is_active = true;

-- Enable RLS
alter table public.api_keys enable row level security;

-- RLS Policies
create policy "Admins can view org API keys"
  on public.api_keys for select
  using (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = api_keys.org_id
        and ur.role = 'admin'
    )
  );

create policy "Admins can create API keys"
  on public.api_keys for insert
  with check (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = api_keys.org_id
        and ur.role = 'admin'
    )
  );

create policy "Admins can update org API keys"
  on public.api_keys for update
  using (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = api_keys.org_id
        and ur.role = 'admin'
    )
  );

create policy "Admins can delete org API keys"
  on public.api_keys for delete
  using (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = api_keys.org_id
        and ur.role = 'admin'
    )
  );

-- Comments
comment on table public.api_keys is 'API keys for public API access';
comment on column public.api_keys.key_hash is 'Bcrypt hash of the API key';
comment on column public.api_keys.key_prefix is 'Prefix for key identification (e.g., ak_live_abc12345)';
comment on column public.api_keys.scopes is 'Array of permissions: read, write, delete';

-- =====================================================
-- Webhook Subscriptions Table
-- =====================================================

create table if not exists public.webhook_subscriptions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organisations(id) on delete cascade,
  name text not null,
  event text not null, -- e.g., "client.created", "invoice.updated"
  target_url text not null,
  secret text not null, -- Used for HMAC signature
  is_active boolean not null default true,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  -- Retry configuration
  max_retries int not null default 3,
  retry_delay_seconds int not null default 60,

  -- Statistics
  success_count int not null default 0,
  failure_count int not null default 0,
  last_triggered_at timestamptz,
  last_status text,

  -- Metadata
  headers jsonb default '{}'::jsonb, -- Custom headers to send
  metadata jsonb default '{}'::jsonb,

  constraint webhook_subscriptions_event_check check (length(event) >= 3),
  constraint webhook_subscriptions_url_check check (target_url ~* '^https?://')
);

-- Indexes
create index if not exists idx_webhook_subscriptions_org_id on public.webhook_subscriptions(org_id);
create index if not exists idx_webhook_subscriptions_event on public.webhook_subscriptions(event);
create index if not exists idx_webhook_subscriptions_active on public.webhook_subscriptions(is_active) where is_active = true;

-- Enable RLS
alter table public.webhook_subscriptions enable row level security;

-- RLS Policies
create policy "Admins can view org webhooks"
  on public.webhook_subscriptions for select
  using (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = webhook_subscriptions.org_id
        and ur.role = 'admin'
    )
  );

create policy "Admins can create webhooks"
  on public.webhook_subscriptions for insert
  with check (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = webhook_subscriptions.org_id
        and ur.role = 'admin'
    )
  );

create policy "Admins can update org webhooks"
  on public.webhook_subscriptions for update
  using (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = webhook_subscriptions.org_id
        and ur.role = 'admin'
    )
  );

create policy "Admins can delete org webhooks"
  on public.webhook_subscriptions for delete
  using (
    exists (
      select 1 from public.user_roles ur
      where ur.user_id = auth.uid()
        and ur.org_id = webhook_subscriptions.org_id
        and ur.role = 'admin'
    )
  );

-- Comments
comment on table public.webhook_subscriptions is 'Webhook subscriptions for outgoing event notifications';
comment on column public.webhook_subscriptions.event is 'Event type: client.created, invoice.updated, etc.';
comment on column public.webhook_subscriptions.secret is 'Secret for HMAC signature verification';

-- =====================================================
-- Webhook Delivery Log Table
-- =====================================================

create table if not exists public.webhook_deliveries (
  id uuid primary key default gen_random_uuid(),
  webhook_id uuid not null references public.webhook_subscriptions(id) on delete cascade,
  event text not null,
  payload jsonb not null,
  target_url text not null,
  status_code int,
  response_body text,
  error text,
  attempt_number int not null default 1,
  created_at timestamptz not null default now(),

  constraint webhook_deliveries_attempt_check check (attempt_number > 0 and attempt_number <= 10)
);

-- Indexes
create index if not exists idx_webhook_deliveries_webhook_id on public.webhook_deliveries(webhook_id);
create index if not exists idx_webhook_deliveries_created_at on public.webhook_deliveries(created_at desc);

-- Enable RLS
alter table public.webhook_deliveries enable row level security;

-- RLS Policy (admins can view their org's webhook deliveries)
create policy "Admins can view org webhook deliveries"
  on public.webhook_deliveries for select
  using (
    exists (
      select 1 from public.webhook_subscriptions ws
      join public.user_roles ur on ur.org_id = ws.org_id
      where ws.id = webhook_deliveries.webhook_id
        and ur.user_id = auth.uid()
        and ur.role = 'admin'
    )
  );

-- Comments
comment on table public.webhook_deliveries is 'Log of webhook delivery attempts';
comment on column public.webhook_deliveries.attempt_number is 'Retry attempt number (1-10)';

-- =====================================================
-- Trigger to update webhook statistics
-- =====================================================

create or replace function update_webhook_stats()
returns trigger as $$
begin
  update public.webhook_subscriptions
  set
    success_count = case when NEW.status_code between 200 and 299 then success_count + 1 else success_count end,
    failure_count = case when NEW.status_code not between 200 and 299 or NEW.status_code is null then failure_count + 1 else failure_count end,
    last_triggered_at = NEW.created_at,
    last_status = case
      when NEW.status_code between 200 and 299 then 'success'
      when NEW.status_code is not null then 'failed'
      else 'error'
    end
  where id = NEW.webhook_id;

  return NEW;
end;
$$ language plpgsql;

create trigger webhook_delivery_stats_trigger
  after insert on public.webhook_deliveries
  for each row
  execute function update_webhook_stats();
