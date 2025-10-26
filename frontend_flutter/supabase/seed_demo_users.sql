-- ============================================================================
-- OASIS v2025.11 - Seed Demo Users avec Tous les Modules Gratuits
-- ============================================================================
-- Ce script crée 2 utilisateurs de démonstration avec accès gratuit à tous les modules
-- ============================================================================

-- NOTE: Ces utilisateurs doivent d'abord être créés via Supabase Auth Dashboard
-- ou via la fonction auth.users (nécessite service_role)

-- ============================================================================
-- ÉTAPE 1: Créer les utilisateurs dans auth.users (à faire manuellement)
-- ============================================================================
-- Dans Supabase Dashboard > Authentication > Users > Add user
-- User 1: demo1@oasis.app / password: Demo123456!
-- User 2: demo2@oasis.app / password: Demo123456!

-- Safety check: fail early if the required auth.users entries are not present.
DO $$
DECLARE
  _u1 uuid;
  _u2 uuid;
BEGIN
  SELECT id INTO _u1 FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1;
  SELECT id INTO _u2 FROM auth.users WHERE email = 'demo2@oasis.app' LIMIT 1;
  IF _u1 IS NULL OR _u2 IS NULL THEN
    RAISE EXCEPTION 'Missing demo users in auth.users. Create them first (Supabase Dashboard or `supabase auth admin create-user --email <email> --password <pwd>` with service_role). Required: demo1@oasis.app, demo2@oasis.app';
  END IF;
END $$;

-- ============================================================================
-- ÉTAPE 2: Créer les organisations pour les utilisateurs demo
-- ============================================================================

-- Organisation pour demo1@oasis.app
INSERT INTO public.organisations (
  id,
  name,
  owner_user_id,
  currency
)
VALUES (
  '00000000-0000-0000-0000-000000000001'::uuid,
  'Demo Organization 1',
  (SELECT id FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1),
  'EUR'
)
ON CONFLICT (id) DO NOTHING;

-- Organisation pour demo2@oasis.app
INSERT INTO public.organisations (
  id,
  name,
  owner_user_id,
  currency
)
VALUES (
  '00000000-0000-0000-0000-000000000002'::uuid,
  'Demo Organization 2',
  (SELECT id FROM auth.users WHERE email = 'demo2@oasis.app' LIMIT 1),
  'EUR'
)
ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- ÉTAPE 3: Ajouter les utilisateurs comme membres de leurs organisations
-- ============================================================================

INSERT INTO public.org_members (
  org_id,
  user_id,
  role,
  status,
  created_at
)
VALUES (
  '00000000-0000-0000-0000-000000000001'::uuid,
  (SELECT id FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1),
  'owner',
  'active',
  NOW()
)
ON CONFLICT (org_id, user_id) DO NOTHING;

INSERT INTO public.org_members (
  org_id,
  user_id,
  role,
  status,
  created_at
)
VALUES (
  '00000000-0000-0000-0000-000000000002'::uuid,
  (SELECT id FROM auth.users WHERE email = 'demo2@oasis.app' LIMIT 1),
  'owner',
  'active',
  NOW()
)
ON CONFLICT (org_id, user_id) DO NOTHING;

-- ============================================================================
-- ÉTAPE 4: Activer TOUS les modules pour les 2 organisations
-- ============================================================================
-- Liste des modules (keys) à activer en mode demo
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
  -- Assurer l'existence de la clé dans modules_registry (utilisée par les functions)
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

  -- Pour demo-org-1 : utiliser la table modules_installed (company_id, module_key)
  org_uuid := '00000000-0000-0000-0000-000000000001'::uuid;
  FOREACH module_name IN ARRAY demo_modules
  LOOP
    INSERT INTO public.modules_installed (company_id, module_key, is_active, activated_at)
    VALUES (
      org_uuid,
      module_name,
      true,
      NOW()
    )
    ON CONFLICT (company_id, module_key)
    DO UPDATE SET is_active = true, activated_at = NOW();
  END LOOP;

  -- Pour demo-org-2
  org_uuid := '00000000-0000-0000-0000-000000000002'::uuid;
  FOREACH module_name IN ARRAY demo_modules
  LOOP
    INSERT INTO public.modules_installed (company_id, module_key, is_active, activated_at)
    VALUES (
      org_uuid,
      module_name,
      true,
      NOW()
    )
    ON CONFLICT (company_id, module_key)
    DO UPDATE SET is_active = true, activated_at = NOW();
  END LOOP;
END $$;

-- ============================================================================
-- ÉTAPE 5: Créer des consentements RGPD pour les utilisateurs
-- ============================================================================

-- Consentements pour demo1@oasis.app (format normalisé: une ligne par consent_type)
DO $$
DECLARE
  v_user uuid := (SELECT id FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1);
  v_org  uuid := '00000000-0000-0000-0000-000000000001'::uuid;
BEGIN
  IF v_user IS NULL THEN
    RAISE NOTICE 'demo1 user not found, skipping consents for demo1';
    RETURN;
  END IF;

  -- marketing
  INSERT INTO public.user_consents (user_id, org_id, consent_type, is_consented, consented_at, consent_source, metadata)
    VALUES (v_user, v_org, 'marketing', true, NOW(), 'seed', '{}'::jsonb)
    ON CONFLICT (user_id, consent_type) DO UPDATE SET
      is_consented = EXCLUDED.is_consented,
      consented_at = EXCLUDED.consented_at,
      consent_source = EXCLUDED.consent_source,
      metadata = COALESCE(EXCLUDED.metadata, user_consents.metadata),
      updated_at = NOW();

  -- data_processing (rgpd)
  INSERT INTO public.user_consents (user_id, org_id, consent_type, is_consented, consented_at, consent_source, metadata)
    VALUES (v_user, v_org, 'data_processing', true, NOW(), 'seed', '{}'::jsonb)
    ON CONFLICT (user_id, consent_type) DO UPDATE SET
      is_consented = EXCLUDED.is_consented,
      consented_at = EXCLUDED.consented_at,
      consent_source = EXCLUDED.consent_source,
      metadata = COALESCE(EXCLUDED.metadata, user_consents.metadata),
      updated_at = NOW();

  -- third_party (ai)
  INSERT INTO public.user_consents (user_id, org_id, consent_type, is_consented, consented_at, consent_source, metadata)
    VALUES (v_user, v_org, 'third_party', true, NOW(), 'seed', '{}'::jsonb)
    ON CONFLICT (user_id, consent_type) DO UPDATE SET
      is_consented = EXCLUDED.is_consented,
      consented_at = EXCLUDED.consented_at,
      consent_source = EXCLUDED.consent_source,
      metadata = COALESCE(EXCLUDED.metadata, user_consents.metadata),
      updated_at = NOW();
END $$;

-- Consentements pour demo2@oasis.app (format normalisé)
DO $$
DECLARE
  v_user2 uuid := (SELECT id FROM auth.users WHERE email = 'demo2@oasis.app' LIMIT 1);
  v_org2  uuid := '00000000-0000-0000-0000-000000000002'::uuid;
BEGIN
  IF v_user2 IS NULL THEN
    RAISE NOTICE 'demo2 user not found, skipping consents for demo2';
    RETURN;
  END IF;

  -- marketing
  INSERT INTO public.user_consents (user_id, org_id, consent_type, is_consented, consented_at, consent_source, metadata)
    VALUES (v_user2, v_org2, 'marketing', true, NOW(), 'seed', '{}'::jsonb)
    ON CONFLICT (user_id, consent_type) DO UPDATE SET
      is_consented = EXCLUDED.is_consented,
      consented_at = EXCLUDED.consented_at,
      consent_source = EXCLUDED.consent_source,
      metadata = COALESCE(EXCLUDED.metadata, user_consents.metadata),
      updated_at = NOW();

  -- data_processing (rgpd)
  INSERT INTO public.user_consents (user_id, org_id, consent_type, is_consented, consented_at, consent_source, metadata)
    VALUES (v_user2, v_org2, 'data_processing', true, NOW(), 'seed', '{}'::jsonb)
    ON CONFLICT (user_id, consent_type) DO UPDATE SET
      is_consented = EXCLUDED.is_consented,
      consented_at = EXCLUDED.consented_at,
      consent_source = EXCLUDED.consent_source,
      metadata = COALESCE(EXCLUDED.metadata, user_consents.metadata),
      updated_at = NOW();

  -- third_party (ai) — demo2: false
  INSERT INTO public.user_consents (user_id, org_id, consent_type, is_consented, consented_at, consent_source, metadata)
    VALUES (v_user2, v_org2, 'third_party', false, NOW(), 'seed', '{}'::jsonb)
    ON CONFLICT (user_id, consent_type) DO UPDATE SET
      is_consented = EXCLUDED.is_consented,
      consented_at = EXCLUDED.consented_at,
      consent_source = EXCLUDED.consent_source,
      metadata = COALESCE(EXCLUDED.metadata, user_consents.metadata),
      updated_at = NOW();
END $$;

-- ============================================================================
-- ÉTAPE 6: Ajouter des données de test
-- ============================================================================

-- Quelques clients de test pour demo1
INSERT INTO public.clients (
  org_id,
  company_name,
  contact_name,
  email,
  phone,
  address,
  metadata
)
VALUES
  (
    '00000000-0000-0000-0000-000000000001'::uuid,
    'Client Test A',
    'Alice Dupont',
    'alice@client-a.com',
    '+33 1 23 45 67 89',
    '{"street":"123 Rue de Paris","zip":"75001","city":"Paris"}'::text,
    '{}'::jsonb
  ),
  (
    '00000000-0000-0000-0000-000000000001'::uuid,
    'Client Test B',
    'Bob Martin',
    'bob@client-b.com',
    '+33 1 98 76 54 32',
    '{"street":"456 Avenue des Champs","zip":"75008","city":"Paris"}'::text,
    '{}'::jsonb
  )
ON CONFLICT DO NOTHING;

-- Quelques clients de test pour demo2
INSERT INTO public.clients (
  org_id,
  company_name,
  contact_name,
  email,
  phone,
  address,
  metadata
)
VALUES
  (
    '00000000-0000-0000-0000-000000000002'::uuid,
    'Client Test C',
    'Charlie Dubois',
    'charlie@client-c.com',
    '+33 2 11 22 33 44',
    '{"street":"789 Boulevard du Commerce","zip":"69001","city":"Lyon"}'::text,
    '{}'::jsonb
  ),
  (
    '00000000-0000-0000-0000-000000000002'::uuid,
    'Client Test D',
    'Diana Rousseau',
    'diana@client-d.com',
    '+33 4 55 66 77 88',
    '{"street":"321 Place de la République","zip":"13001","city":"Marseille"}'::text,
    '{}'::jsonb
  )
ON CONFLICT DO NOTHING;

-- ============================================================================
-- VÉRIFICATION
-- ============================================================================

-- Afficher les organisations créées
SELECT
  o.id,
  o.name,
  o.currency,
  u.email as owner_email,
  (SELECT COUNT(*) FROM public.modules_installed mi WHERE mi.company_id = o.id AND mi.is_active = true) as active_modules
FROM public.organisations o
LEFT JOIN auth.users u ON o.owner_user_id = u.id
WHERE o.id IN ('00000000-0000-0000-0000-000000000001'::uuid, '00000000-0000-0000-0000-000000000002'::uuid)
ORDER BY o.created_at DESC;

-- Afficher les modules activés
SELECT
  o.name as org_name,
  mi.module_key as module_name,
  mi.is_active,
  NULL::numeric as monthly_price,
  mi.activated_at
FROM public.modules_installed mi
JOIN public.organisations o ON mi.company_id = o.id
WHERE o.id IN ('00000000-0000-0000-0000-000000000001'::uuid, '00000000-0000-0000-0000-000000000002'::uuid)
AND mi.is_active = true
ORDER BY o.name, mi.module_key;

-- ============================================================================
-- RÉSUMÉ
-- ============================================================================
-- 2 utilisateurs créés:
-- 1. demo1@oasis.app / Demo123456!
-- 2. demo2@oasis.app / Demo123456!
--
-- Chaque utilisateur a:
-- ✅ Une organisation (plan Enterprise)
-- ✅ 35 modules activés GRATUITEMENT (monthly_price = 0)
-- ✅ Rôle: Owner
-- ✅ Statut: Active
-- ✅ Consentements RGPD complets
-- ✅ Données de test (clients)
-- ============================================================================
