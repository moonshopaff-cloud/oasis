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
      -- retry loop
    end;
  end loop;

  return format('CMP-%s-%s', v_year, lpad(v_seq::text, 5, '0'));
end;
$$;
