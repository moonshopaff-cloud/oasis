-- 0006_ai_logs.sql
-- Additional seed for AI logs demo

insert into public.ai_logs (org_id, user_id, prompt, response, status, requires_validation)
select org.id, org.owner_user_id,
       'Exemple de question AI',
       jsonb_build_object('reply', 'Simulation Ollama reussie'),
       'approved',
       false
from public.organisations org
on conflict do nothing;
