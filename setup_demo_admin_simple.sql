-- ================================================
-- OASIS 2026 - Simplified Demo Admin Setup
-- ================================================

-- Delete existing test data if any
DELETE FROM public.org_members WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid;
DELETE FROM public.organisations WHERE id = 'b0000000-0000-0000-0000-000000000001'::uuid;
DELETE FROM auth.identities WHERE user_id = 'a0000000-0000-0000-0000-000000000001'::uuid;
DELETE FROM auth.users WHERE id = 'a0000000-0000-0000-0000-000000000001'::uuid;

-- 1. Create auth user
INSERT INTO auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at,
    confirmation_token,
    email_change,
    email_change_token_new,
    recovery_token
) VALUES (
    '00000000-0000-0000-0000-000000000000',
    'a0000000-0000-0000-0000-000000000001'::uuid,
    'authenticated',
    'authenticated',
    'admin@oasis2026.demo',
    crypt('OasisAdmin2026!', gen_salt('bf')),
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"OASIS Administrator"}'::jsonb,
    now(),
    now(),
    '',
    '',
    '',
    ''
);

-- 2. Create identity
INSERT INTO auth.identities (
    provider_id,
    user_id,
    identity_data,
    provider,
    last_sign_in_at,
    created_at,
    updated_at
) VALUES (
    'a0000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000001'::uuid,
    '{"sub":"a0000000-0000-0000-0000-000000000001","email":"admin@oasis2026.demo"}'::jsonb,
    'email',
    now(),
    now(),
    now()
);

-- 3. Create organisation
INSERT INTO public.organisations (
    id,
    name,
    siret,
    country_code,
    currency,
    owner_user_id,
    plan,
    quota_users,
    quota_products,
    quota_clients,
    quota_documents,
    quota_storage_mb,
    legal_mentions
) VALUES (
    'b0000000-0000-0000-0000-000000000001'::uuid,
    'Demo OASIS 2026',
    '12345678901234',
    'FR',
    'EUR',
    'a0000000-0000-0000-0000-000000000001'::uuid,
    'enterprise',
    999,
    9999,
    9999,
    9999,
    102400,
    'Organisation de démonstration OASIS 2026'
);

-- 4. Create user profile
INSERT INTO public.users_profiles (
    user_id,
    display_name,
    locale
) VALUES (
    'a0000000-0000-0000-0000-000000000001'::uuid,
    'OASIS Administrator',
    'fr-FR'
);

-- 5. Add user as owner
INSERT INTO public.org_members (
    id,
    org_id,
    user_id,
    role,
    status,
    joined_at
) VALUES (
    'c0000000-0000-0000-0000-000000000001'::uuid,
    'b0000000-0000-0000-0000-000000000001'::uuid,
    'a0000000-0000-0000-0000-000000000001'::uuid,
    'owner',
    'active',
    now()
);

-- 6. Create consents
INSERT INTO public.user_consents (
    user_id,
    org_id,
    consent_marketing,
    consent_rgpd,
    consent_ai
) VALUES (
    'a0000000-0000-0000-0000-000000000001'::uuid,
    'b0000000-0000-0000-0000-000000000001'::uuid,
    true,
    true,
    true
);

-- 7. Activate ALL modules
INSERT INTO public.organisation_modules (org_id, module_id, status, activated_at)
SELECT
    'b0000000-0000-0000-0000-000000000001'::uuid,
    m.id,
    'active',
    now()
FROM public.modules m;

-- 8. Demo data - Clients
INSERT INTO public.clients (id, org_id, type, company, first_name, last_name, email, phone)
VALUES
    ('d0000001-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'b2b', 'TechCorp SA', 'Marie', 'Martin', 'marie.martin@techcorp.fr', '+33612345678'),
    ('d0000002-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'b2b', 'InnoSolutions', 'Pierre', 'Durand', 'p.durand@innosolutions.fr', '+33623456789'),
    ('d0000003-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'b2c', NULL, 'Sophie', 'Bernard', 'sophie.bernard@email.fr', '+33634567890');

-- 9. Demo data - Products
INSERT INTO public.products (id, org_id, sku, name, description, type, price_ht, tax_rate, active, stock_quantity)
VALUES
    ('e0000001-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'OASIS-STD-001', 'OASIS Standard', 'Solution OASIS Standard', 'service', 499.00, 20.00, true, NULL),
    ('e0000002-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'OASIS-PRO-001', 'OASIS Professional', 'Solution OASIS Pro', 'service', 999.00, 20.00, true, NULL),
    ('e0000003-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'OASIS-ENT-001', 'OASIS Enterprise', 'Solution OASIS Enterprise', 'service', 2499.00, 20.00, true, NULL);

-- 10. Demo data - AI logs
INSERT INTO public.ai_logs (org_id, user_id, prompt, response, status, requires_validation)
VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'a0000000-0000-0000-0000-000000000001'::uuid, 'Analyse des ventes Q1 2026', '{"insight": "Croissance de 25%"}'::jsonb, 'approved', false),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'a0000000-0000-0000-0000-000000000001'::uuid, 'Générer campagne marketing', '{"campaign": "Lancement 2026"}'::jsonb, 'suggested', true);

-- ================================================
-- VERIFICATION
-- ================================================

\echo '=================================='
\echo '✅ DEMO ADMIN SETUP COMPLETE'
\echo '=================================='
\echo ''
\echo 'Login Credentials:'
\echo '  Email: admin@oasis2026.demo'
\echo '  Password: OasisAdmin2026!'
\echo ''

SELECT
    'User' as type,
    u.id,
    u.email,
    CASE WHEN u.email_confirmed_at IS NOT NULL THEN 'Confirmed' ELSE 'Not Confirmed' END as status
FROM auth.users u
WHERE u.email = 'admin@oasis2026.demo';

SELECT
    'Organisation' as type,
    o.id,
    o.name,
    o.plan,
    COUNT(om.id) FILTER (WHERE om.status = 'active') as active_modules
FROM public.organisations o
LEFT JOIN public.organisation_modules om ON o.id = om.org_id
WHERE o.id = 'b0000000-0000-0000-0000-000000000001'::uuid
GROUP BY o.id, o.name, o.plan;

SELECT
    'Membership' as type,
    orgm.role,
    orgm.status,
    u.email
FROM public.org_members orgm
JOIN auth.users u ON orgm.user_id = u.id
WHERE orgm.org_id = 'b0000000-0000-0000-0000-000000000001'::uuid;

SELECT
    'Demo Data' as type,
    COUNT(DISTINCT c.id) as clients,
    COUNT(DISTINCT p.id) as products,
    COUNT(DISTINCT al.id) as ai_logs
FROM public.organisations o
LEFT JOIN public.clients c ON c.org_id = o.id
LEFT JOIN public.products p ON p.org_id = o.id
LEFT JOIN public.ai_logs al ON al.org_id = o.id
WHERE o.id = 'b0000000-0000-0000-0000-000000000001'::uuid;

\echo ''
\echo 'Active Modules:'
SELECT
    m.code,
    m.name,
    m.kind
FROM public.organisation_modules om
JOIN public.modules m ON om.module_id = m.id
WHERE om.org_id = 'b0000000-0000-0000-0000-000000000001'::uuid
AND om.status = 'active'
ORDER BY m.code
LIMIT 10;

\echo ''
\echo '=================================='
\echo 'Ready to login at http://localhost:8080'
\echo '=================================='
