-- ================================================
-- Link new admin user to organisation
-- ================================================

-- Get the new user ID
DO $$
DECLARE
    v_user_id uuid;
    v_org_id uuid := 'b0000000-0000-0000-0000-000000000001'::uuid;
BEGIN
    -- Get user ID
    SELECT id INTO v_user_id FROM auth.users WHERE email = 'admin@oasis2026.demo';

    RAISE NOTICE 'User ID: %', v_user_id;

    -- Update or create organisation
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
        'Organisation de demonstration OASIS 2026'
    ) ON CONFLICT (id) DO UPDATE SET
        owner_user_id = v_user_id,
        updated_at = now();

    -- Create or update user profile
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

    -- Create or update membership
    DELETE FROM public.org_members WHERE org_id = v_org_id;
    INSERT INTO public.org_members (
        org_id,
        user_id,
        role,
        status,
        joined_at
    ) VALUES (
        v_org_id,
        v_user_id,
        'owner',
        'active',
        now()
    );

    -- Create or update consents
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

    -- Activate all modules if not already done
    INSERT INTO public.organisation_modules (org_id, module_id, status, activated_at)
    SELECT
        v_org_id,
        m.id,
        'active',
        now()
    FROM public.modules m
    WHERE NOT EXISTS (
        SELECT 1 FROM public.organisation_modules om
        WHERE om.org_id = v_org_id AND om.module_id = m.id
    );

    RAISE NOTICE 'Organisation linked successfully!';
END $$;

-- Verification
SELECT
    'User' as type,
    u.email,
    u.id,
    CASE WHEN u.email_confirmed_at IS NOT NULL THEN 'Confirmed' ELSE 'Not Confirmed' END as status
FROM auth.users u
WHERE u.email = 'admin@oasis2026.demo';

SELECT
    'Organisation' as type,
    o.name,
    o.owner_user_id,
    o.plan,
    (SELECT COUNT(*) FROM public.organisation_modules WHERE org_id = o.id AND status = 'active') as active_modules
FROM public.organisations o
WHERE o.id = 'b0000000-0000-0000-0000-000000000001'::uuid;

SELECT
    'Membership' as type,
    om.role,
    om.status,
    u.email
FROM public.org_members om
JOIN auth.users u ON om.user_id = u.id
WHERE om.org_id = 'b0000000-0000-0000-0000-000000000001'::uuid;

\echo ''
\echo '=============================================='
\echo 'Admin user linked to organisation successfully!'
\echo '=============================================='
\echo 'You can now login at http://localhost:8080'
\echo 'Email: admin@oasis2026.demo'
\echo 'Password: OasisAdmin2026!'
\echo '=============================================='
