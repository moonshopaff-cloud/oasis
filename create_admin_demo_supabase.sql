-- Création de l'utilisateur admin demo pour OASIS 2026
-- À exécuter dans Supabase Studio ou via psql

-- 1. Insérer l'utilisateur dans auth.users
INSERT INTO auth.users (
    id,
    instance_id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    recovery_sent_at,
    last_sign_in_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    confirmation_token,
    email_change,
    email_change_token_new,
    recovery_token
) VALUES (
    gen_random_uuid(),
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'admin@oasis2026.demo',
    crypt('OasisDemo2026!', gen_salt('bf')),
    NOW(),
    NOW(),
    NOW(),
    '{"provider": "email", "providers": ["email"]}',
    '{"name": "Admin Demo", "role": "super_admin"}',
    NOW(),
    NOW(),
    '',
    '',
    '',
    ''
) ON CONFLICT (email) DO NOTHING;

-- 2. Créer l'organisation de démonstration
INSERT INTO organizations (
    id,
    name,
    slug,
    subscription_tier,
    settings,
    created_at,
    updated_at
) VALUES (
    gen_random_uuid(),
    'Demo OASIS 2026',
    'demo-oasis-2026',
    'business',
    '{"demo": true, "full_access": true}',
    NOW(),
    NOW()
) ON CONFLICT (slug) DO NOTHING;

-- 3. Associer l'utilisateur à l'organisation
WITH demo_user AS (
    SELECT id FROM auth.users WHERE email = 'admin@oasis2026.demo' LIMIT 1
),
demo_org AS (
    SELECT id FROM organizations WHERE slug = 'demo-oasis-2026' LIMIT 1
)
INSERT INTO organization_members (
    user_id,
    organization_id,
    role,
    permissions,
    created_at,
    updated_at
) 
SELECT 
    demo_user.id,
    demo_org.id,
    'admin',
    '{"all_modules": true, "super_admin": true}',
    NOW(),
    NOW()
FROM demo_user, demo_org
ON CONFLICT (user_id, organization_id) DO NOTHING;

-- 4. Activer tous les modules pour l'organisation demo
WITH demo_org AS (
    SELECT id FROM organizations WHERE slug = 'demo-oasis-2026' LIMIT 1
)
INSERT INTO organization_modules (
    organization_id,
    module_id,
    is_active,
    settings,
    created_at,
    updated_at
)
SELECT 
    demo_org.id,
    module_name,
    true,
    '{"demo": true, "full_access": true}',
    NOW(),
    NOW()
FROM demo_org,
(VALUES 
    ('collaboration_chat_hub'),
    ('collaboration_video_conf'),
    ('collaboration_shared_workspace'),
    ('collaboration_team_calendar'),
    ('collaboration_task_sync'),
    ('collaboration_knowledge_base'),
    ('collaboration_feedback_loop'),
    ('collaboration_analytics'),
    ('projets_project_hub'),
    ('projets_time_tracker'),
    ('projets_milestone_manager'),
    ('projets_resource_planner'),
    ('marketing_campaign_manager'),
    ('marketing_content_studio'),
    ('marketing_social_scheduler'),
    ('marketing_lead_tracker'),
    ('rh_employee_hub'),
    ('rh_payroll_manager'),
    ('rh_talent_acquisition'),
    ('rh_performance_tracker'),
    ('legal_contract_manager'),
    ('legal_compliance_tracker'),
    ('legal_docs'),
    ('legal_audit_trail'),
    ('bi_analytics_engine'),
    ('bi_reporting_suite'),
    ('bi_data_warehouse'),
    ('bi_predictive_analytics'),
    ('commerce_order_manager'),
    ('commerce_inventory_control'),
    ('commerce_payment_gateway'),
    ('commerce_customer_portal'),
    ('ia_avancee_ai_autopilot'),
    ('ia_avancee_memory_engine'),
    ('ia_avancee_predictive_ai'),
    ('ia_avancee_ai_orchestrator')
) AS modules(module_name)
ON CONFLICT (organization_id, module_id) DO NOTHING;

-- Vérification
SELECT 
    u.email,
    o.name as organization,
    om.role,
    COUNT(org_mod.module_id) as modules_count
FROM auth.users u
JOIN organization_members om ON u.id = om.user_id
JOIN organizations o ON om.organization_id = o.id
LEFT JOIN organization_modules org_mod ON o.id = org_mod.organization_id AND org_mod.is_active = true
WHERE u.email = 'admin@oasis2026.demo'
GROUP BY u.email, o.name, om.role;