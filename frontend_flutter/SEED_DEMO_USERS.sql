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
  'demo-org-1-uuid-0000-0000-000000000001',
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
  'demo-org-2-uuid-0000-0000-000000000002',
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
  last_activity_at
)
VALUES (
  'demo-org-1-uuid-0000-0000-000000000001',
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
  last_activity_at
)
VALUES (
  'demo-org-2-uuid-0000-0000-000000000002',
  (SELECT id FROM auth.users WHERE email = 'demo2@oasis.app' LIMIT 1),
  'owner',
  'active',
  NOW()
)
ON CONFLICT (org_id, user_id) DO NOTHING;

-- ============================================================================
-- ÉTAPE 4: Activer TOUS les modules pour les 2 organisations
-- ============================================================================

-- Liste des 35 modules Oasis
DO $$
DECLARE
  demo_modules TEXT[] := ARRAY[
    -- Finance & Comptabilité
    'billing_advanced',
    'accounting_full',
    'subscriptions_mgmt',
    'invoicing_pro',
    'financial_reports',

    -- Commerce & Vente
    'ecommerce_basic',
    'pos_retail',
    'catalog_advanced',
    'pricing_dynamic',
    'discounts_coupons',

    -- Stock & Logistique
    'inventory_advanced',
    'warehouse_mgmt',
    'logistics_delivery',
    'suppliers_mgmt',
    'barcode_scanner',

    -- RH & Paie
    'rh_planning',
    'rh_payroll',
    'rh_recruitment',
    'rh_performance',

    -- CRM & Marketing
    'crm_full',
    'email_marketing',
    'loyalty_program',
    'campaigns_mgmt',

    -- IA & Automation
    'ai_copilot',
    'ai_forecasting',
    'ai_recommendations',
    'automation_studio',

    -- Reporting & Analytics
    'analytics_advanced',
    'custom_reports',
    'bi_dashboard',

    -- Juridique & Conformité
    'gdpr_compliance',
    'legal_contracts',
    'security_advanced',

    -- Intégrations
    'api_unlimited',
    'webhooks_advanced'
  ];
  module_name TEXT;
  org_uuid UUID;
BEGIN
  -- Pour demo-org-1
  org_uuid := 'demo-org-1-uuid-0000-0000-000000000001';
  FOREACH module_name IN ARRAY demo_modules
  LOOP
    INSERT INTO public.org_modules (
      org_id,
      module_name,
      module_type,
      is_active,
      activated_at,
      monthly_price,
      config,
      settings
    )
    VALUES (
      org_uuid,
      module_name,
      'addon',
      true,
      NOW(),
      0, -- GRATUIT
      '{
        "demo_mode": true,
        "unlimited_usage": true
      }'::jsonb,
      '{
        "free_tier": true,
        "no_expiration": true
      }'::jsonb
    )
    ON CONFLICT (org_id, module_name)
    DO UPDATE SET
      is_active = true,
      monthly_price = 0,
      activated_at = NOW();
  END LOOP;

  -- Pour demo-org-2
  org_uuid := 'demo-org-2-uuid-0000-0000-000000000002';
  FOREACH module_name IN ARRAY demo_modules
  LOOP
    INSERT INTO public.org_modules (
      org_id,
      module_name,
      module_type,
      is_active,
      activated_at,
      monthly_price,
      config,
      settings
    )
    VALUES (
      org_uuid,
      module_name,
      'addon',
      true,
      NOW(),
      0, -- GRATUIT
      '{
        "demo_mode": true,
        "unlimited_usage": true
      }'::jsonb,
      '{
        "free_tier": true,
        "no_expiration": true
      }'::jsonb
    )
    ON CONFLICT (org_id, module_name)
    DO UPDATE SET
      is_active = true,
      monthly_price = 0,
      activated_at = NOW();
  END LOOP;
END $$;

-- ============================================================================
-- ÉTAPE 5: Créer des consentements RGPD pour les utilisateurs
-- ============================================================================

-- Consentements pour demo1@oasis.app
INSERT INTO public.user_consents (
  user_id,
  org_id,
  consent_type,
  is_consented,
  consented_at,
  consent_source
)
SELECT
  (SELECT id FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1),
  'demo-org-1-uuid-0000-0000-000000000001',
  consent_type,
  true,
  NOW(),
  'demo_seed_script'
FROM (
  VALUES
    ('marketing'),
    ('analytics'),
    ('cookies'),
    ('data_processing'),
    ('third_party')
) AS consent_types(consent_type)
ON CONFLICT (user_id, consent_type) DO NOTHING;

-- Consentements pour demo2@oasis.app
INSERT INTO public.user_consents (
  user_id,
  org_id,
  consent_type,
  is_consented,
  consented_at,
  consent_source
)
SELECT
  (SELECT id FROM auth.users WHERE email = 'demo2@oasis.app' LIMIT 1),
  'demo-org-2-uuid-0000-0000-000000000002',
  consent_type,
  true,
  NOW(),
  'demo_seed_script'
FROM (
  VALUES
    ('marketing'),
    ('analytics'),
    ('cookies'),
    ('data_processing'),
    ('third_party')
) AS consent_types(consent_type)
ON CONFLICT (user_id, consent_type) DO NOTHING;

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
  address
)
VALUES
  (
    'demo-org-1-uuid-0000-0000-000000000001',
    'Client Test A',
    'Alice Dupont',
    'alice@client-a.com',
    '+33 1 23 45 67 89',
    '123 Rue de Paris, 75001 Paris'
  ),
  (
    'demo-org-1-uuid-0000-0000-000000000001',
    'Client Test B',
    'Bob Martin',
    'bob@client-b.com',
    '+33 1 98 76 54 32',
    '456 Avenue des Champs, 75008 Paris'
  )
ON CONFLICT DO NOTHING;

-- Quelques clients de test pour demo2
INSERT INTO public.clients (
  org_id,
  company_name,
  contact_name,
  email,
  phone,
  address
)
VALUES
  (
    'demo-org-2-uuid-0000-0000-000000000002',
    'Client Test C',
    'Charlie Dubois',
    'charlie@client-c.com',
    '+33 2 11 22 33 44',
    '789 Boulevard du Commerce, 69001 Lyon'
  ),
  (
    'demo-org-2-uuid-0000-0000-000000000002',
    'Client Test D',
    'Diana Rousseau',
    'diana@client-d.com',
    '+33 4 55 66 77 88',
    '321 Place de la République, 13001 Marseille'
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
  (SELECT COUNT(*) FROM public.org_modules om WHERE om.org_id = o.id AND om.is_active = true) as active_modules
FROM public.organisations o
LEFT JOIN auth.users u ON o.owner_user_id = u.id
WHERE o.id LIKE 'demo-org-%'
ORDER BY o.created_at DESC;

-- Afficher les modules activés
SELECT
  o.name as org_name,
  om.module_name,
  om.is_active,
  om.monthly_price,
  om.activated_at
FROM public.org_modules om
JOIN public.organisations o ON om.org_id = o.id
WHERE o.id LIKE 'demo-org-%'
AND om.is_active = true
ORDER BY o.name, om.module_name;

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
