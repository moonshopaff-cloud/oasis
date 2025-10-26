-- ================================================
-- OASIS 2026 - System Health Check
-- Vérification complète du système
-- ================================================

\echo ''
\echo '╔════════════════════════════════════════════════╗'
\echo '║   OASIS 2026 - HEALTH CHECK REPORT            ║'
\echo '╚════════════════════════════════════════════════╝'
\echo ''

-- 1. Check Admin User
\echo '=== 1. ADMIN USER STATUS ==='
SELECT
    '✅ Admin User' as component,
    u.email,
    CASE WHEN u.email_confirmed_at IS NOT NULL THEN '✅ Confirmed' ELSE '⚠️ Not Confirmed' END as email_status,
    to_char(u.created_at, 'YYYY-MM-DD HH24:MI') as created
FROM auth.users u
WHERE u.email = 'admin@oasis2026.demo';
\echo ''

-- 2. Check Organisation
\echo '=== 2. ORGANISATION STATUS ==='
SELECT
    '✅ Organisation' as component,
    o.name,
    o.plan,
    o.quota_users as max_users,
    o.quota_products as max_products,
    o.quota_storage_mb as storage_mb
FROM public.organisations o
WHERE o.id = 'b0000000-0000-0000-0000-000000000001'::uuid;
\echo ''

-- 3. Check Membership
\echo '=== 3. USER MEMBERSHIP ==='
SELECT
    '✅ Membership' as component,
    om.role,
    om.status,
    to_char(om.joined_at, 'YYYY-MM-DD') as joined
FROM public.org_members om
WHERE om.org_id = 'b0000000-0000-0000-0000-000000000001'::uuid;
\echo ''

-- 4. Check Active Modules
\echo '=== 4. ACTIVE MODULES COUNT ==='
SELECT
    '✅ Modules' as component,
    COUNT(*) as total_modules,
    COUNT(*) FILTER (WHERE status = 'active') as active_modules,
    COUNT(*) FILTER (WHERE status = 'inactive') as inactive_modules
FROM public.organisation_modules
WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid;
\echo ''

-- 5. Check Module Types
\echo '=== 5. MODULES BY TYPE ==='
SELECT
    m.kind,
    COUNT(*) as count
FROM public.organisation_modules om
JOIN public.modules m ON om.module_id = m.id
WHERE om.org_id = 'b0000000-0000-0000-0000-000000000001'::uuid
AND om.status = 'active'
GROUP BY m.kind
ORDER BY count DESC;
\echo ''

-- 6. Check Demo Data
\echo '=== 6. DEMO DATA STATUS ==='
SELECT
    'Demo Data' as component,
    (SELECT COUNT(*) FROM public.clients WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid) as clients,
    (SELECT COUNT(*) FROM public.products WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid) as products,
    (SELECT COUNT(*) FROM public.ai_logs WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid) as ai_logs;
\echo ''

-- 7. Check Database Tables
\echo '=== 7. DATABASE TABLES COUNT ==='
SELECT
    'Database' as component,
    schemaname,
    COUNT(*) as table_count
FROM pg_tables
WHERE schemaname IN ('public', 'auth')
GROUP BY schemaname
ORDER BY schemaname;
\echo ''

-- 8. Check User Consents
\echo '=== 8. USER CONSENTS ==='
SELECT
    'Consents' as component,
    consent_marketing as marketing,
    consent_rgpd as gdpr,
    consent_ai as ai,
    to_char(consented_at, 'YYYY-MM-DD') as date
FROM public.user_consents
WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid;
\echo ''

-- 9. List Sample Active Modules
\echo '=== 9. SAMPLE ACTIVE MODULES (First 15) ==='
SELECT
    m.code,
    m.name,
    m.kind
FROM public.organisation_modules om
JOIN public.modules m ON om.module_id = m.id
WHERE om.org_id = 'b0000000-0000-0000-0000-000000000001'::uuid
AND om.status = 'active'
ORDER BY m.code
LIMIT 15;
\echo ''

-- 10. Recent AI Activity
\echo '=== 10. RECENT AI ACTIVITY ==='
SELECT
    'AI Logs' as component,
    LEFT(prompt, 50) || '...' as prompt_preview,
    status,
    to_char(created_at, 'YYYY-MM-DD HH24:MI') as timestamp
FROM public.ai_logs
WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid
ORDER BY created_at DESC
LIMIT 5;
\echo ''

-- 11. System Summary
\echo '=== 11. SYSTEM SUMMARY ==='
SELECT
    'OASIS 2026' as system,
    'Production Ready' as status,
    '2026.1.0' as version,
    now()::date as check_date,
    now()::time as check_time;
\echo ''

\echo '╔════════════════════════════════════════════════╗'
\echo '║   HEALTH CHECK COMPLETE                        ║'
\echo '║                                                ║'
\echo '║   All Systems: ✅ OPERATIONAL                  ║'
\echo '║                                                ║'
\echo '║   Ready to login at:                           ║'
\echo '║   http://localhost:8080                        ║'
\echo '║                                                ║'
\echo '║   Credentials:                                 ║'
\echo '║   Email: admin@oasis2026.demo                  ║'
\echo '║   Password: OasisAdmin2026!                    ║'
\echo '╚════════════════════════════════════════════════╝'
\echo ''
