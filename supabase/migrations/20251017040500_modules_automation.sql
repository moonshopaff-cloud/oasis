-- Automation: sync module-specific tables when organisation modules are activated/deactivated

create or replace function public.fn_module_table_name(p_module_id uuid)
returns text
language plpgsql
as $$
declare
  module_code text;
  candidate text;
begin
  select code into module_code from public.modules where id = p_module_id;
  if module_code is null then
    return null;
  end if;
  candidate := format('mod_%s', module_code);
  if not exists (
    select 1
    from information_schema.tables
    where table_schema = 'public'
      and table_name = candidate
  ) then
    return null;
  end if;
  return candidate;
end;
$$;

create or replace function public.fn_sync_module_tables()
returns trigger
language plpgsql
as $$
declare
  target_table text;
  target_constraint text;
  target_sql text;
  affected_org uuid;
  target_module uuid;
begin
  if TG_OP = 'DELETE' then
    affected_org := OLD.org_id;
    target_module := OLD.module_id;
  else
    affected_org := NEW.org_id;
    target_module := NEW.module_id;
  end if;

  target_table := public.fn_module_table_name(target_module);
  if target_table is null then
    return NEW;
  end if;

  target_constraint := format('%s_company_unique', target_table);

  if TG_OP = 'DELETE' or (TG_OP = 'UPDATE' and NEW.status <> 'active') then
    execute format('delete from public.%I where company_id = $1', target_table)
      using affected_org;
    return NEW;
  end if;

  if TG_OP = 'UPDATE' and OLD.status = NEW.status then
    return NEW;
  end if;

  target_sql := format(
    'insert into public.%I (company_id)
       values ($1)
     on conflict on constraint %I do nothing',
    target_table,
    target_constraint
  );
  execute target_sql using affected_org;
  return NEW;
end;
$$;

drop trigger if exists trg_sync_module_tables on public.organisation_modules;
create trigger trg_sync_module_tables
after insert or update or delete on public.organisation_modules
for each row
execute function public.fn_sync_module_tables();
