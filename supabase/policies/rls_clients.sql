-- Reference policies for clients table (applied via 0002_rls_policies.sql migration)

create policy clients_select on public.clients
for select using (clients.org_id = public.request_org_id());

create policy clients_write on public.clients
for all using (
  clients.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin','manager','staff')
)
with check (clients.org_id = public.request_org_id());
