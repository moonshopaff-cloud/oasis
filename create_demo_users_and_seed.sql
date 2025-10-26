-- Script complet pour créer les utilisateurs de démo et leurs données
-- Usage: psql postgresql://postgres:postgres@localhost:54322/postgres -f create_demo_users_and_seed.sql

-- ============================================================================
-- ÉTAPE 1: Créer les utilisateurs dans auth.users
-- ============================================================================

-- Note: On utilise gen_random_uuid() pour les IDs
-- Le mot de passe 'demo123456' sera haché avec crypt

-- Fonction pour créer un utilisateur avec mot de passe
DO $$
DECLARE
  user1_id UUID;
  user2_id UUID;
BEGIN
  -- Créer demo1@oasis.app
  INSERT INTO auth.users (
    id,
    instance_id,
    email,
    encrypted_password,
    email_confirmed_at,
    created_at,
    updated_at,
    raw_app_meta_data,
    raw_user_meta_data,
    is_super_admin,
    role,
    aud
  )
  VALUES (
    gen_random_uuid(),
    '00000000-0000-0000-0000-000000000000',
    'demo1@oasis.app',
    crypt('demo123456', gen_salt('bf')),
    NOW(),
    NOW(),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{}'::jsonb,
    false,
    'authenticated',
    'authenticated'
  )
  ON CONFLICT (email) DO UPDATE
  SET updated_at = NOW()
  RETURNING id INTO user1_id;

  -- Créer demo2@oasis.app
  INSERT INTO auth.users (
    id,
    instance_id,
    email,
    encrypted_password,
    email_confirmed_at,
    created_at,
    updated_at,
    raw_app_meta_data,
    raw_user_meta_data,
    is_super_admin,
    role,
    aud
  )
  VALUES (
    gen_random_uuid(),
    '00000000-0000-0000-0000-000000000000',
    'demo2@oasis.app',
    crypt('demo123456', gen_salt('bf')),
    NOW(),
    NOW(),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{}'::jsonb,
    false,
    'authenticated',
    'authenticated'
  )
  ON CONFLICT (email) DO UPDATE
  SET updated_at = NOW()
  RETURNING id INTO user2_id;

  RAISE NOTICE 'Utilisateurs créés: demo1=%  demo2=%', user1_id, user2_id;
END $$;

-- ============================================================================
-- ÉTAPE 2: Créer les organisations
-- ============================================================================

INSERT INTO public.organisations (
  id,
  name,
  owner_user_id,
  currency
)
SELECT
  '00000000-0000-0000-0000-000000000001'::uuid,
  'Demo Organization 1',
  id,
  'EUR'
FROM auth.users
WHERE email = 'demo1@oasis.app'
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.organisations (
  id,
  name,
  owner_user_id,
  currency
)
SELECT
  '00000000-0000-0000-0000-000000000002'::uuid,
  'Demo Organization 2',
  id,
  'EUR'
FROM auth.users
WHERE email = 'demo2@oasis.app'
ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- ÉTAPE 3: Ajouter les membres
-- ============================================================================

INSERT INTO public.org_members (
  org_id,
  user_id,
  role,
  status,
  joined_at
)
SELECT
  '00000000-0000-0000-0000-000000000001'::uuid,
  id,
  'owner',
  'active',
  NOW()
FROM auth.users
WHERE email = 'demo1@oasis.app'
ON CONFLICT (org_id, user_id) DO NOTHING;

INSERT INTO public.org_members (
  org_id,
  user_id,
  role,
  status,
  joined_at
)
SELECT
  '00000000-0000-0000-0000-000000000002'::uuid,
  id,
  'owner',
  'active',
  NOW()
FROM auth.users
WHERE email = 'demo2@oasis.app'
ON CONFLICT (org_id, user_id) DO NOTHING;

-- ============================================================================
-- ÉTAPE 4: Activer les modules
-- ============================================================================

DO $$
DECLARE
  demo_modules TEXT[] := ARRAY[
    'billing_advanced','accounting_full','subscriptions_mgmt','invoicing_pro','financial_reports',
    'ecommerce_basic','pos_retail','catalog_advanced','pricing_dynamic','discounts_coupons',
    'inventory_advanced','warehouse_mgmt','logistics_delivery','suppliers_mgmt','barcode_scanner',
    'rh_planning','rh_payroll','rh_recruitment','rh_performance',
    'crm_full','email_marketing','loyalty_program','campaigns_mgmt',
    'ai_copilot','ai_forecasting','ai_recommendations','automation_studio',
    'analytics_advanced','custom_reports','bi_dashboard',
    'gdpr_compliance','legal_contracts','security_advanced',
    'api_unlimited','webhooks_advanced'
  ];
  module_name TEXT;
  org_uuid UUID;
BEGIN
  -- Créer les entrées dans modules_registry
  FOREACH module_name IN ARRAY demo_modules
  LOOP
    INSERT INTO public.modules_registry(key,label,category,is_freemium,pricing_tier)
    VALUES (
      module_name,
      initcap(replace(module_name, '_', ' ')),
      'Demo',
      true,
      'free'
    )
    ON CONFLICT (key) DO NOTHING;
  END LOOP;

  -- Activer pour org 1
  org_uuid := '00000000-0000-0000-0000-000000000001'::uuid;
  FOREACH module_name IN ARRAY demo_modules
  LOOP
    INSERT INTO public.modules_installed (company_id, module_key, is_active, activated_at)
    VALUES (org_uuid, module_name, true, NOW())
    ON CONFLICT (company_id, module_key)
    DO UPDATE SET is_active = true, activated_at = NOW();
  END LOOP;

  -- Activer pour org 2
  org_uuid := '00000000-0000-0000-0000-000000000002'::uuid;
  FOREACH module_name IN ARRAY demo_modules
  LOOP
    INSERT INTO public.modules_installed (company_id, module_key, is_active, activated_at)
    VALUES (org_uuid, module_name, true, NOW())
    ON CONFLICT (company_id, module_key)
    DO UPDATE SET is_active = true, activated_at = NOW();
  END LOOP;

  RAISE NOTICE 'Modules activés: % modules pour 2 organisations', array_length(demo_modules, 1);
END $$;

-- ============================================================================
-- ÉTAPE 5: Consentements
-- ============================================================================

INSERT INTO public.user_consents (
  user_id,
  org_id,
  consent_marketing,
  consent_rgpd,
  consent_ai,
  consented_at
)
SELECT
  id,
  '00000000-0000-0000-0000-000000000001'::uuid,
  true,
  true,
  true,
  NOW()
FROM auth.users WHERE email = 'demo1@oasis.app'
ON CONFLICT (user_id, org_id) DO UPDATE SET
  consent_marketing = true,
  consent_rgpd = true,
  consent_ai = true;

INSERT INTO public.user_consents (
  user_id,
  org_id,
  consent_marketing,
  consent_rgpd,
  consent_ai,
  consented_at
)
SELECT
  id,
  '00000000-0000-0000-0000-000000000002'::uuid,
  true,
  true,
  true,
  NOW()
FROM auth.users WHERE email = 'demo2@oasis.app'
ON CONFLICT (user_id, org_id) DO UPDATE SET
  consent_marketing = true,
  consent_rgpd = true,
  consent_ai = true;

-- ============================================================================
-- ÉTAPE 6: Clients de test
-- ============================================================================

INSERT INTO public.clients (
  org_id,
  company,
  first_name,
  last_name,
  email,
  phone,
  billing_address
)
VALUES
  (
    '00000000-0000-0000-0000-000000000001'::uuid,
    'Client Test A',
    'Alice',
    'Dupont',
    'alice@client-a.com',
    '+33 1 23 45 67 89',
    '{"street":"123 Rue de Paris","zip":"75001","city":"Paris"}'::jsonb
  ),
  (
    '00000000-0000-0000-0000-000000000001'::uuid,
    'Client Test B',
    'Bob',
    'Martin',
    'bob@client-b.com',
    '+33 1 98 76 54 32',
    '{"street":"456 Avenue des Champs","zip":"75008","city":"Paris"}'::jsonb
  ),
  (
    '00000000-0000-0000-0000-000000000002'::uuid,
    'Client Test C',
    'Charlie',
    'Dubois',
    'charlie@client-c.com',
    '+33 2 11 22 33 44',
    '{"street":"789 Boulevard du Commerce","zip":"69001","city":"Lyon"}'::jsonb
  ),
  (
    '00000000-0000-0000-0000-000000000002'::uuid,
    'Client Test D',
    'Diana',
    'Rousseau',
    'diana@client-d.com',
    '+33 4 55 66 77 88',
    '{"street":"321 Place de la République","zip":"13001","city":"Marseille"}'::jsonb
  )
ON CONFLICT DO NOTHING;

-- ============================================================================
-- VÉRIFICATION
-- ============================================================================

\echo ''
\echo '========================================='
\echo 'RÉSUMÉ DE LA CRÉATION'
\echo '========================================='

\echo ''
\echo 'Utilisateurs créés:'
SELECT email, id, email_confirmed_at IS NOT NULL as confirmed
FROM auth.users
WHERE email IN ('demo1@oasis.app', 'demo2@oasis.app');

\echo ''
\echo 'Organisations créées:'
SELECT o.name, u.email as owner, o.currency
FROM public.organisations o
JOIN auth.users u ON o.owner_user_id = u.id
WHERE o.id IN ('00000000-0000-0000-0000-000000000001'::uuid, '00000000-0000-0000-0000-000000000002'::uuid);

\echo ''
\echo 'Modules activés par organisation:'
SELECT o.name, COUNT(*) as nb_modules
FROM public.modules_installed mi
JOIN public.organisations o ON mi.company_id = o.id
WHERE o.id IN ('00000000-0000-0000-0000-000000000001'::uuid, '00000000-0000-0000-0000-000000000002'::uuid)
AND mi.is_active = true
GROUP BY o.name;

\echo ''
\echo 'Clients créés par organisation:'
SELECT o.name, COUNT(*) as nb_clients
FROM public.clients c
JOIN public.organisations o ON c.org_id = o.id
WHERE o.id IN ('00000000-0000-0000-0000-000000000001'::uuid, '00000000-0000-0000-0000-000000000002'::uuid)
GROUP BY o.name;

\echo ''
\echo '========================================='
\echo 'CONNEXION'
\echo '========================================='
\echo 'Email: demo1@oasis.app'
\echo 'Password: demo123456'
\echo ''
\echo 'Email: demo2@oasis.app'
\echo 'Password: demo123456'
\echo '========================================='
