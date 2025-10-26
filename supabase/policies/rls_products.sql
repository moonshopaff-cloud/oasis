-- Reference policies for products table (applied via 0002_rls_policies.sql migration)

create policy products_select on public.products
for select using (products.org_id = public.request_org_id());

create policy products_write on public.products
for all using (
  products.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin','manager','staff')
)
with check (products.org_id = public.request_org_id());
