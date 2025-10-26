-- ================================================
-- OASIS 2026 - Demo Admin Account Setup
-- ================================================
-- Creates a fully functional admin account with:
-- - Email: admin@oasis2026.demo
-- - Password: OasisAdmin2026!
-- - Full access to all 32 modules
-- ================================================

BEGIN;

-- ================================================
-- 1. CREATE DEMO ADMIN USER
-- ================================================

-- Insert user into auth.users
INSERT INTO auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    confirmation_token,
    recovery_token,
    email_change_token_new,
    email_change,
    last_sign_in_at,
    raw_app_meta_data,
    raw_user_meta_data,
    is_super_admin,
    created_at,
    updated_at,
    phone,
    phone_confirmed_at,
    phone_change,
    phone_change_token,
    email_change_token_current,
    email_change_confirm_status,
    banned_until,
    reauthentication_token,
    reauthentication_sent_at,
    is_sso_user,
    deleted_at
) VALUES (
    '00000000-0000-0000-0000-000000000000',
    'a0000000-0000-0000-0000-000000000001'::uuid,
    'authenticated',
    'authenticated',
    'admin@oasis2026.demo',
    crypt('OasisAdmin2026!', gen_salt('bf')), -- Bcrypt hash
    NOW(),
    '',
    '',
    '',
    '',
    NOW(),
    '{"provider":"email","providers":["email"],"role":"super_admin"}',
    '{"full_name":"OASIS Administrator","role":"super_admin"}',
    true,
    NOW(),
    NOW(),
    NULL,
    NULL,
    '',
    '',
    '',
    0,
    NULL,
    '',
    NULL,
    false,
    NULL
) ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    email_confirmed_at = EXCLUDED.email_confirmed_at,
    updated_at = NOW();

-- Insert identity record
INSERT INTO auth.identities (
    id,
    user_id,
    identity_data,
    provider,
    last_sign_in_at,
    created_at,
    updated_at
) VALUES (
    'a0000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000001'::uuid,
    jsonb_build_object(
        'sub', 'a0000000-0000-0000-0000-000000000001',
        'email', 'admin@oasis2026.demo'
    ),
    'email',
    NOW(),
    NOW(),
    NOW()
) ON CONFLICT (id, provider) DO NOTHING;

-- ================================================
-- 2. CREATE DEMO ORGANIZATION
-- ================================================

INSERT INTO public.organizations (
    id,
    name,
    slug,
    description,
    logo_url,
    website,
    industry,
    size,
    country,
    created_at,
    updated_at
) VALUES (
    'b0000000-0000-0000-0000-000000000001'::uuid,
    'Demo OASIS 2026',
    'demo-oasis-2026',
    'Organisation de démonstration pour OASIS 2026 - Plateforme SaaS Enterprise complète',
    NULL,
    'https://demo.oasis2026.com',
    'Technology',
    '10-50',
    'FR',
    NOW(),
    NOW()
) ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    updated_at = NOW();

-- ================================================
-- 3. LINK USER TO ORGANIZATION
-- ================================================

INSERT INTO public.organization_members (
    id,
    organization_id,
    user_id,
    role,
    created_at,
    updated_at
) VALUES (
    'c0000000-0000-0000-0000-000000000001'::uuid,
    'b0000000-0000-0000-0000-000000000001'::uuid,
    'a0000000-0000-0000-0000-000000000001'::uuid,
    'owner',
    NOW(),
    NOW()
) ON CONFLICT (id) DO UPDATE SET
    role = 'owner',
    updated_at = NOW();

-- ================================================
-- 4. ASSIGN ALL 32 MODULES TO ORGANIZATION
-- ================================================

-- Collaboration Modules (8)
INSERT INTO public.organization_modules (organization_id, module_name, enabled, config)
VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'chat_hub', true, '{"max_channels": 100, "file_sharing": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'video_conf', true, '{"max_participants": 50, "recording": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'shared_workspace', true, '{"storage_gb": 100}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'team_calendar', true, '{"integrations": ["google", "outlook"]}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'task_sync', true, '{"auto_sync": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'knowledge_base', true, '{"ai_search": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'feedback_loop', true, '{"anonymous": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'collaboration_analytics', true, '{"realtime": true}'::jsonb)
ON CONFLICT (organization_id, module_name) DO UPDATE SET enabled = true;

-- Projets Modules (4)
INSERT INTO public.organization_modules (organization_id, module_name, enabled, config)
VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'project_hub', true, '{"methodologies": ["agile", "waterfall"]}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'time_tracker', true, '{"precision": "minute"}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'milestone_manager', true, '{"auto_notifications": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'resource_planner', true, '{"capacity_planning": true}'::jsonb)
ON CONFLICT (organization_id, module_name) DO UPDATE SET enabled = true;

-- Marketing Modules (4)
INSERT INTO public.organization_modules (organization_id, module_name, enabled, config)
VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'campaign_manager', true, '{"channels": ["email", "social", "sms"]}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'content_studio', true, '{"ai_generation": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'social_scheduler', true, '{"platforms": ["linkedin", "twitter", "facebook"]}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'lead_tracker', true, '{"scoring": true}'::jsonb)
ON CONFLICT (organization_id, module_name) DO UPDATE SET enabled = true;

-- RH Modules (4)
INSERT INTO public.organization_modules (organization_id, module_name, enabled, config)
VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'employee_hub', true, '{"self_service": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'payroll_manager', true, '{"auto_calculation": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'talent_acquisition', true, '{"ats_integration": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'performance_tracker', true, '{"360_feedback": true}'::jsonb)
ON CONFLICT (organization_id, module_name) DO UPDATE SET enabled = true;

-- Legal Modules (4)
INSERT INTO public.organization_modules (organization_id, module_name, enabled, config)
VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'contract_manager', true, '{"e_signature": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'compliance_tracker', true, '{"regulations": ["gdpr", "ccpa"]}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'legal_docs', true, '{"templates": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'audit_trail', true, '{"retention_years": 7}'::jsonb)
ON CONFLICT (organization_id, module_name) DO UPDATE SET enabled = true;

-- BI Modules (4)
INSERT INTO public.organization_modules (organization_id, module_name, enabled, config)
VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'analytics_engine', true, '{"realtime": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'reporting_suite', true, '{"scheduled_reports": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'data_warehouse', true, '{"etl_enabled": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'predictive_analytics', true, '{"ml_models": ["forecasting", "clustering"]}'::jsonb)
ON CONFLICT (organization_id, module_name) DO UPDATE SET enabled = true;

-- Commerce Modules (4)
INSERT INTO public.organization_modules (organization_id, module_name, enabled, config)
VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'order_manager', true, '{"multi_currency": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'inventory_control', true, '{"auto_reorder": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'payment_gateway', true, '{"providers": ["stripe", "paypal"]}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'customer_portal', true, '{"self_service": true}'::jsonb)
ON CONFLICT (organization_id, module_name) DO UPDATE SET enabled = true;

-- IA Avancée Modules (4)
INSERT INTO public.organization_modules (organization_id, module_name, enabled, config)
VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'ai_autopilot', true, '{"agents": 13, "local_llm": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'memory_engine', true, '{"vector_db": true}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'predictive_ai', true, '{"models": ["forecasting", "anomaly_detection"]}'::jsonb),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'ai_orchestrator', true, '{"multi_agent": true}'::jsonb)
ON CONFLICT (organization_id, module_name) DO UPDATE SET enabled = true;

-- ================================================
-- 5. GRANT ADMIN PERMISSIONS
-- ================================================

INSERT INTO public.user_permissions (
    user_id,
    organization_id,
    resource_type,
    resource_id,
    permission,
    granted_by,
    created_at
) VALUES
    -- Global admin permissions
    ('a0000000-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'organization', 'b0000000-0000-0000-0000-000000000001'::uuid, 'admin', 'a0000000-0000-0000-0000-000000000001'::uuid, NOW()),
    ('a0000000-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'modules', '*', 'admin', 'a0000000-0000-0000-0000-000000000001'::uuid, NOW()),
    ('a0000000-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'users', '*', 'admin', 'a0000000-0000-0000-0000-000000000001'::uuid, NOW()),
    ('a0000000-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'settings', '*', 'admin', 'a0000000-0000-0000-0000-000000000001'::uuid, NOW())
ON CONFLICT (user_id, organization_id, resource_type, resource_id) DO UPDATE SET permission = 'admin';

-- ================================================
-- 6. CREATE SAMPLE DEMONSTRATION DATA
-- ================================================

-- Sample projects
INSERT INTO public.projects (
    id,
    organization_id,
    name,
    description,
    status,
    owner_id,
    created_at
) VALUES
    ('d0000000-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'Projet Demo Marketing', 'Campagne de lancement produit 2026', 'active', 'a0000000-0000-0000-0000-000000000001'::uuid, NOW()),
    ('d0000000-0000-0000-0000-000000000002'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'Projet Demo Tech', 'Migration infrastructure cloud', 'planning', 'a0000000-0000-0000-0000-000000000001'::uuid, NOW())
ON CONFLICT (id) DO NOTHING;

-- Sample employees
INSERT INTO public.employees (
    id,
    organization_id,
    user_id,
    employee_code,
    first_name,
    last_name,
    email,
    department,
    position,
    hire_date,
    status
) VALUES
    ('e0000000-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'a0000000-0000-0000-0000-000000000001'::uuid, 'ADMIN001', 'Admin', 'OASIS', 'admin@oasis2026.demo', 'Management', 'Super Administrator', NOW(), 'active')
ON CONFLICT (id) DO NOTHING;

-- Sample AI agent logs
INSERT INTO public.ai_agent_logs (
    organization_id,
    agent_name,
    action,
    status,
    metadata,
    created_at
) VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'autopilot_v2', 'system_initialization', 'success', '{"modules_loaded": 32, "agents_active": 13}'::jsonb, NOW()),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'content_agent', 'demo_content_generated', 'success', '{"items": 5}'::jsonb, NOW());

COMMIT;

-- ================================================
-- VERIFICATION QUERIES
-- ================================================

-- Verify admin user
SELECT
    u.id,
    u.email,
    u.is_super_admin,
    u.email_confirmed_at IS NOT NULL as email_confirmed,
    u.created_at
FROM auth.users u
WHERE u.email = 'admin@oasis2026.demo';

-- Verify organization
SELECT
    o.id,
    o.name,
    o.slug,
    COUNT(om.module_name) as modules_count
FROM public.organizations o
LEFT JOIN public.organization_modules om ON o.id = om.organization_id AND om.enabled = true
WHERE o.slug = 'demo-oasis-2026'
GROUP BY o.id, o.name, o.slug;

-- Verify organization membership
SELECT
    om.user_id,
    om.organization_id,
    om.role,
    u.email
FROM public.organization_members om
JOIN auth.users u ON om.user_id = u.id
WHERE om.organization_id = 'b0000000-0000-0000-0000-000000000001'::uuid;

-- List all enabled modules
SELECT
    module_name,
    enabled,
    config
FROM public.organization_modules
WHERE organization_id = 'b0000000-0000-0000-0000-000000000001'::uuid
ORDER BY module_name;
