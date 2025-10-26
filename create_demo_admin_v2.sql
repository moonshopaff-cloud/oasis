-- ================================================
-- OASIS 2026 - Demo Admin Account (Version 2)
-- Adapted to existing schema structure
-- ================================================

BEGIN;

-- Step 1: Create demo admin user in Supabase Auth
-- Note: Must use Supabase Auth API or dashboard for user creation
-- This script assumes the user will be created via Supabase UI first

-- Create a demo organisation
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
    (SELECT id FROM auth.users WHERE email = 'admin@oasis2026.demo' LIMIT 1),
    'enterprise',
    999,
    9999,
    9999,
    9999,
    102400, -- 100GB
    'Organisation de démonstration OASIS 2026'
) ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    plan = EXCLUDED.plan,
    updated_at = now();

-- Create user profile
INSERT INTO public.users_profiles (
    user_id,
    display_name,
    locale
) VALUES (
    (SELECT id FROM auth.users WHERE email = 'admin@oasis2026.demo' LIMIT 1),
    'OASIS Administrator',
    'fr-FR'
) ON CONFLICT (user_id) DO UPDATE SET
    display_name = EXCLUDED.display_name;

-- Add user as owner to organisation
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
    (SELECT id FROM auth.users WHERE email = 'admin@oasis2026.demo' LIMIT 1),
    'owner',
    'active',
    now()
) ON CONFLICT (org_id, user_id) DO UPDATE SET
    role = 'owner',
    status = 'active';

-- Create consents for the user
INSERT INTO public.user_consents (
    user_id,
    org_id,
    consent_marketing,
    consent_rgpd,
    consent_ai
) VALUES (
    (SELECT id FROM auth.users WHERE email = 'admin@oasis2026.demo' LIMIT 1),
    'b0000000-0000-0000-0000-000000000001'::uuid,
    true,
    true,
    true
) ON CONFLICT (user_id, org_id) DO UPDATE SET
    consent_ai = true;

-- Activate all modules from modules table
INSERT INTO public.organisation_modules (org_id, module_id, status, activated_at)
SELECT
    'b0000000-0000-0000-0000-000000000001'::uuid,
    m.id,
    'active',
    now()
FROM public.modules m
ON CONFLICT (org_id, module_id) DO UPDATE SET
    status = 'active',
    activated_at = now();

-- Create some demo data
-- Demo client
INSERT INTO public.clients (
    id,
    org_id,
    type,
    company,
    first_name,
    last_name,
    email,
    phone
) VALUES (
    'd0000001-0000-0000-0000-000000000001'::uuid,
    'b0000000-0000-0000-0000-000000000001'::uuid,
    'b2b',
    'Client Demo SA',
    'Jean',
    'Dupont',
    'jean.dupont@clientdemo.fr',
    '+33612345678'
) ON CONFLICT (id) DO NOTHING;

-- Demo product
INSERT INTO public.products (
    id,
    org_id,
    sku,
    name,
    description,
    type,
    price_ht,
    tax_rate,
    active,
    stock_quantity
) VALUES (
    'e0000001-0000-0000-0000-000000000001'::uuid,
    'b0000000-0000-0000-0000-000000000001'::uuid,
    'DEMO-PROD-001',
    'Produit Démo Standard',
    'Un produit de démonstration pour tester OASIS 2026',
    'product',
    99.99,
    20.00,
    true,
    100
) ON CONFLICT (id) DO NOTHING;

-- Demo AI log
INSERT INTO public.ai_logs (
    org_id,
    user_id,
    prompt,
    response,
    status,
    requires_validation
) VALUES (
    'b0000000-0000-0000-0000-000000000001'::uuid,
    (SELECT id FROM auth.users WHERE email = 'admin@oasis2026.demo' LIMIT 1),
    'Générer un contenu marketing pour le lancement',
    '{"suggestion": "Contenu généré avec succès", "confidence": 0.95}'::jsonb,
    'suggested',
    false
);

COMMIT;

-- Verification queries
SELECT 'Organisation created:' as status, id, name, plan FROM public.organisations WHERE id = 'b0000000-0000-0000-0000-000000000001'::uuid;
SELECT 'Modules activated:' as status, COUNT(*) as count FROM public.organisation_modules WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid AND status = 'active';
SELECT 'User membership:' as status, role, status FROM public.org_members WHERE org_id = 'b0000000-0000-0000-0000-000000000001'::uuid;
