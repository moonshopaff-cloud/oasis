-- ================================================
-- OASIS 2026 - Complete Demo Admin Setup
-- Creates user + organisation + demo data
-- ================================================

-- IMPORTANT: Run this as superuser/postgres role

DO $$
DECLARE
    v_user_id uuid := 'a0000000-0000-0000-0000-000000000001'::uuid;
    v_org_id uuid := 'b0000000-0000-0000-0000-000000000001'::uuid;
    v_email text := 'admin@oasis2026.demo';
    v_password text := 'OasisAdmin2026!';
    v_encrypted_password text;
BEGIN
    -- Generate encrypted password (Supabase uses bcrypt)
    v_encrypted_password := crypt(v_password, gen_salt('bf'));

    -- 1. Create auth user if not exists
    INSERT INTO auth.users (
        instance_id,
        id,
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
        '00000000-0000-0000-0000-000000000000',
        v_user_id,
        'authenticated',
        'authenticated',
        v_email,
        v_encrypted_password,
        now(),
        now(),
        now(),
        '{"provider":"email","providers":["email"]}'::jsonb,
        '{"full_name":"OASIS Administrator"}'::jsonb,
        now(),
        now(),
        '',
        '',
        '',
        ''
    ) ON CONFLICT (id) DO UPDATE SET
        email = EXCLUDED.email,
        email_confirmed_at = now(),
        updated_at = now();

    -- 2. Create identity for email provider
    INSERT INTO auth.identities (
        id,
        user_id,
        identity_data,
        provider,
        last_sign_in_at,
        created_at,
        updated_at
    ) VALUES (
        v_user_id,
        v_user_id,
        format('{"sub":"%s","email":"%s"}', v_user_id, v_email)::jsonb,
        'email',
        now(),
        now(),
        now()
    ) ON CONFLICT (provider, id) DO NOTHING;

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
        v_org_id,
        'Demo OASIS 2026',
        '12345678901234',
        'FR',
        'EUR',
        v_user_id,
        'enterprise',
        999,
        9999,
        9999,
        9999,
        102400,
        'Organisation de démonstration OASIS 2026 - Tous modules activés'
    ) ON CONFLICT (id) DO UPDATE SET
        name = EXCLUDED.name,
        plan = EXCLUDED.plan,
        updated_at = now();

    -- 4. Create user profile
    INSERT INTO public.users_profiles (
        user_id,
        display_name,
        locale
    ) VALUES (
        v_user_id,
        'OASIS Administrator',
        'fr-FR'
    ) ON CONFLICT (user_id) DO UPDATE SET
        display_name = EXCLUDED.display_name;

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
        v_org_id,
        v_user_id,
        'owner',
        'active',
        now()
    ) ON CONFLICT (org_id, user_id) DO UPDATE SET
        role = 'owner',
        status = 'active';

    -- 6. Create consents
    INSERT INTO public.user_consents (
        user_id,
        org_id,
        consent_marketing,
        consent_rgpd,
        consent_ai
    ) VALUES (
        v_user_id,
        v_org_id,
        true,
        true,
        true
    ) ON CONFLICT (user_id, org_id) DO UPDATE SET
        consent_ai = true,
        updated_at = now();

    -- 7. Activate ALL modules
    INSERT INTO public.organisation_modules (org_id, module_id, status, activated_at)
    SELECT
        v_org_id,
        m.id,
        'active',
        now()
    FROM public.modules m
    ON CONFLICT (org_id, module_id) DO UPDATE SET
        status = 'active',
        activated_at = now();

    RAISE NOTICE 'Demo admin created successfully!';
    RAISE NOTICE 'Email: %', v_email;
    RAISE NOTICE 'Password: %', v_password;
    RAISE NOTICE 'User ID: %', v_user_id;
    RAISE NOTICE 'Org ID: %', v_org_id;

END $$;

-- ================================================
-- DEMO DATA
-- ================================================

-- Demo clients
INSERT INTO public.clients (id, org_id, type, company, first_name, last_name, email, phone)
VALUES
    ('d0000001-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'b2b', 'TechCorp SA', 'Marie', 'Martin', 'marie.martin@techcorp.fr', '+33612345678'),
    ('d0000002-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'b2b', 'InnoSolutions', 'Pierre', 'Durand', 'p.durand@innosolutions.fr', '+33623456789'),
    ('d0000003-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'b2c', NULL, 'Sophie', 'Bernard', 'sophie.bernard@email.fr', '+33634567890')
ON CONFLICT (id) DO NOTHING;

-- Demo products
INSERT INTO public.products (id, org_id, sku, name, description, type, price_ht, tax_rate, active, stock_quantity)
VALUES
    ('e0000001-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'OASIS-STD-001', 'OASIS Standard', 'Solution OASIS Standard avec 10 modules', 'service', 499.00, 20.00, true, NULL),
    ('e0000002-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'OASIS-PRO-001', 'OASIS Professional', 'Solution OASIS Pro avec 20 modules', 'service', 999.00, 20.00, true, NULL),
    ('e0000003-0000-0000-0000-000000000001'::uuid, 'b0000000-0000-0000-0000-000000000001'::uuid, 'OASIS-ENT-001', 'OASIS Enterprise', 'Solution OASIS Enterprise - Tous modules + IA', 'service', 2499.00, 20.00, true, NULL)
ON CONFLICT (id) DO NOTHING;

-- Demo AI logs
INSERT INTO public.ai_logs (org_id, user_id, prompt, response, status, requires_validation)
VALUES
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'a0000000-0000-0000-0000-000000000001'::uuid, 'Analyse des ventes Q1 2026', '{"insight": "Croissance de 25% vs Q4 2025", "recommendation": "Focus sur segment B2B"}'::jsonb, 'approved', false),
    ('b0000000-0000-0000-0000-000000000001'::uuid, 'a0000000-0000-0000-0000-000000000001'::uuid, 'Générer campagne marketing produit', '{"campaign_name": "Lancement OASIS 2026", "channels": ["email", "social"]}'::jsonb, 'suggested', true)
ON CONFLICT DO NOTHING;

-- ================================================
-- VERIFICATION
-- ================================================

-- Check user
SELECT
    '✅ USER CREATED' as status,
    id,
    email,
    email_confirmed_at IS NOT NULL as email_confirmed
FROM auth.users
WHERE email = 'admin@oasis2026.demo';

-- Check organisation
SELECT
    '✅ ORGANISATION CREATED' as status,
    id,
    name,
    plan,
    (SELECT COUNT(*) FROM public.organisation_modules WHERE org_id = organisations.id AND status = 'active') as active_modules
FROM public.organisations
WHERE id = 'b0000000-0000-0000-0000-000000000001'::uuid;

-- Check membership
SELECT
    '✅ MEMBERSHIP CREATED' as status,
    om.role,
    om.status,
    u.email
FROM public.org_members om
JOIN auth.users u ON om.user_id = u.id
WHERE om.org_id = 'b0000000-0000-0000-0000-000000000001'::uuid;

-- Count demo data
SELECT
    '✅ DEMO DATA' as status,
    (SELECT COUNT(*) FROM public.clients WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid) as clients,
    (SELECT COUNT(*) FROM public.products WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid) as products,
    (SELECT COUNT(*) FROM public.ai_logs WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid) as ai_logs;

-- List activated modules
SELECT
    '✅ ACTIVE MODULES' as status,
    m.code,
    m.name,
    m.kind
FROM public.organisation_modules om
JOIN public.modules m ON om.module_id = m.id
WHERE om.org_id = 'b0000000-0000-0000-0000-000000000001'::uuid
AND om.status = 'active'
ORDER BY m.name;
