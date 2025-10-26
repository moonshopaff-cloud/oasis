-- Onboarding Wizard Migration
create type onboarding_step as enum ('profile', 'client', 'product', 'completed');

create table public.onboarding_state (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  tenant_id uuid not null references public.organisations(id) on delete cascade,
  current_step onboarding_step not null default 'profile',
  completed boolean not null default false,
  completed_at timestamptz,
  profile_data jsonb default '{}'::jsonb,
  client_data jsonb default '{}'::jsonb,
  product_data jsonb default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id, tenant_id)
);

alter table public.onboarding_state enable row level security;

create policy "onboarding_select" on public.onboarding_state for select using (
  user_id = auth.uid()
);

create policy "onboarding_insert" on public.onboarding_state for insert with check (
  user_id = auth.uid()
);

create policy "onboarding_update" on public.onboarding_state for update using (
  user_id = auth.uid()
);

grant select, insert, update on public.onboarding_state to authenticated;

-- Function to mark onboarding as completed
create or replace function public.complete_onboarding(p_tenant_id uuid)
returns void
language plpgsql
security definer
as $$
begin
  update public.onboarding_state
  set current_step = 'completed',
      completed = true,
      completed_at = now(),
      updated_at = now()
  where user_id = auth.uid()
    and tenant_id = p_tenant_id;
end;
$$;
