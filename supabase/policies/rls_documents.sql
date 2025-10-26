-- Reference policies for documents table (applied via 0002_rls_policies.sql migration)

create policy documents_select on public.documents
for select using (documents.org_id = public.request_org_id());

create policy documents_write on public.documents
for all using (
  documents.org_id = public.request_org_id()
  and public.request_role() in ('owner','admin','manager','staff')
)
with check (documents.org_id = public.request_org_id());
