-- Seed autonome et idempotent pour démo (demo1/demo2)
-- Usage recommandé:
-- psql "postgres://<user>:<pwd>@<host>:5432/postgres?sslmode=require" -v ON_ERROR_STOP=1 -f "seed_demo_quick.sql"

-- Safety: require demo users exist in auth.users
DO $$
DECLARE
  v_u1 uuid;
  v_u2 uuid;
BEGIN
  SELECT id INTO v_u1 FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1;
  SELECT id INTO v_u2 FROM auth.users WHERE email = 'demo2@oasis.app' LIMIT 1;
  IF v_u1 IS NULL OR v_u2 IS NULL THEN
    RAISE EXCEPTION 'Missing demo auth users. Create demo1@oasis.app and demo2@oasis.app first (Supabase Auth Dashboard or service_role).';
  END IF;
END $$;

-- 1) Organisations
INSERT INTO public.organisations (id, name, owner_user_id, currency)
VALUES
  ('00000000-0000-0000-0000-000000000001'::uuid, 'Demo Organization 1', (SELECT id FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1), 'EUR'),
  ('00000000-0000-0000-0000-000000000002'::uuid, 'Demo Organization 2', (SELECT id FROM auth.users WHERE email = 'demo2@oasis.app' LIMIT 1), 'EUR')
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, owner_user_id = EXCLUDED.owner_user_id, currency = EXCLUDED.currency;

-- 2) Org members
INSERT INTO public.org_members (org_id, user_id, role, status, created_at)
VALUES
  ('00000000-0000-0000-0000-000000000001'::uuid, (SELECT id FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1), 'owner', 'active', NOW()),
  ('00000000-0000-0000-0000-000000000002'::uuid, (SELECT id FROM auth.users WHERE email = 'demo2@oasis.app' LIMIT 1), 'owner', 'active', NOW())
ON CONFLICT (org_id, user_id) DO NOTHING;

-- 3) Modules installed (uses real module codes from the system)
DO $$
DECLARE
  demo_modules TEXT[] := ARRAY[
    -- Commerce & Vente
    'pos','invoicing','quotations','catalog','payments','subscriptions',
    -- Stock & Logistique
    'inventory','warehouses','purchase_orders','suppliers','shipping','barcodes',
    -- Finance & Comptabilité
    'accounting','expenses','banking','vat','fec_export','payroll_basic',
    -- Restauration & Hôtellerie
    'menu','tables','reservations','kds','delivery','allergens',
    -- Intelligence Artificielle
    'ai_copilot','demand_forecast','anomaly_detection','ocr_invoices','support_bot','recommendations',
    -- E-Commerce & API
    'woo_sync','shopify_sync','marketplace_hub','price_rules','feeds','webhooks',
    -- Administration
    'admin_hub','access_auditor',
    -- Juridique & Sécurité
    'dpo_suite','privacy_requests',
    -- RH
    'hr_directory'
  ];
  m TEXT;
  org1 uuid := '00000000-0000-0000-0000-000000000001'::uuid;
  org2 uuid := '00000000-0000-0000-0000-000000000002'::uuid;
  v_module_id uuid;
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'organisation_modules') THEN
    -- Use organisation_modules table (current schema)
    FOREACH m IN ARRAY demo_modules LOOP
      -- Ensure module exists in public.modules
      IF NOT EXISTS (SELECT 1 FROM public.modules WHERE code = m) THEN
        INSERT INTO public.modules (code, name, kind, price_cents, created_at)
        VALUES (m, initcap(replace(m,'_',' ')), 'micro', 1000, NOW())
        ON CONFLICT (code) DO NOTHING;
      END IF;

      -- Get module ID
      SELECT id INTO v_module_id FROM public.modules WHERE code = m LIMIT 1;

      IF v_module_id IS NOT NULL THEN
        -- Activate for org1
        INSERT INTO public.organisation_modules (org_id, module_id, status, activated_at)
          VALUES (org1, v_module_id, 'active', NOW())
          ON CONFLICT (org_id, module_id) DO UPDATE SET status = 'active', activated_at = NOW();

        -- Activate for org2
        INSERT INTO public.organisation_modules (org_id, module_id, status, activated_at)
          VALUES (org2, v_module_id, 'active', NOW())
          ON CONFLICT (org_id, module_id) DO UPDATE SET status = 'active', activated_at = NOW();
      END IF;
    END LOOP;
    RAISE NOTICE 'Activated % modules for 2 demo organisations', array_length(demo_modules, 1);
  ELSIF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'modules_installed') THEN
    -- Legacy schema fallback
    FOREACH m IN ARRAY demo_modules LOOP
      INSERT INTO public.modules_installed (company_id, module_key, is_active, activated_at)
        VALUES (org1, m, true, NOW())
        ON CONFLICT (company_id, module_key) DO UPDATE SET is_active = true, activated_at = NOW();
      INSERT INTO public.modules_installed (company_id, module_key, is_active, activated_at)
        VALUES (org2, m, true, NOW())
        ON CONFLICT (company_id, module_key) DO UPDATE SET is_active = true, activated_at = NOW();
    END LOOP;
    RAISE NOTICE 'Activated % modules for 2 demo organisations (legacy schema)', array_length(demo_modules, 1);
  ELSE
    RAISE NOTICE 'No modules_installed or organisation_modules table found; skipping module activation.';
  END IF;
END $$;

-- 4) User consents — demo1: all consents true; demo2: ai consent false
DO $$
DECLARE
  v_user1 uuid := (SELECT id FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1);
  v_user2 uuid := (SELECT id FROM auth.users WHERE email = 'demo2@oasis.app' LIMIT 1);
  v_org1 uuid := '00000000-0000-0000-0000-000000000001'::uuid;
  v_org2 uuid := '00000000-0000-0000-0000-000000000002'::uuid;
BEGIN
  -- Demo user 1: all consents accepted
  IF v_user1 IS NOT NULL THEN
    INSERT INTO public.user_consents (user_id, org_id, accepted_terms, accepted_privacy, consent_marketing, consent_rgpd, consent_ai, ip_address, consented_at, updated_at)
      VALUES (v_user1, v_org1, true, true, true, true, true, '127.0.0.1', NOW(), NOW())
      ON CONFLICT (user_id, org_id) DO UPDATE SET
        accepted_terms = EXCLUDED.accepted_terms,
        accepted_privacy = EXCLUDED.accepted_privacy,
        consent_marketing = EXCLUDED.consent_marketing,
        consent_rgpd = EXCLUDED.consent_rgpd,
        consent_ai = EXCLUDED.consent_ai,
        ip_address = EXCLUDED.ip_address,
        consented_at = EXCLUDED.consented_at,
        updated_at = NOW();
  END IF;

  -- Demo user 2: all consents accepted except AI
  IF v_user2 IS NOT NULL THEN
    INSERT INTO public.user_consents (user_id, org_id, accepted_terms, accepted_privacy, consent_marketing, consent_rgpd, consent_ai, ip_address, consented_at, updated_at)
      VALUES (v_user2, v_org2, true, true, true, true, false, '127.0.0.1', NOW(), NOW())
      ON CONFLICT (user_id, org_id) DO UPDATE SET
        accepted_terms = EXCLUDED.accepted_terms,
        accepted_privacy = EXCLUDED.accepted_privacy,
        consent_marketing = EXCLUDED.consent_marketing,
        consent_rgpd = EXCLUDED.consent_rgpd,
        consent_ai = EXCLUDED.consent_ai,
        ip_address = EXCLUDED.ip_address,
        consented_at = EXCLUDED.consented_at,
        updated_at = NOW();
  END IF;
END $$;

-- 5) Clients (B2B and B2C demo data)
INSERT INTO public.clients (org_id, type, company, first_name, last_name, email, phone, billing_address, shipping_address, vat_number, siret)
VALUES
  -- Org 1 clients
  ('00000000-0000-0000-0000-000000000001'::uuid, 'b2b', 'Client Test A SARL', 'Alice', 'Dupont', 'alice@client-a.com', '+33123456789',
   '{"street":"123 Rue de Paris","zip":"75001","city":"Paris","country":"France"}'::jsonb,
   '{"street":"123 Rue de Paris","zip":"75001","city":"Paris","country":"France"}'::jsonb,
   'FR12345678901', '12345678900001'),

  ('00000000-0000-0000-0000-000000000001'::uuid, 'b2c', null, 'Bob', 'Martin', 'bob@client-b.com', '+33198765432',
   '{"street":"456 Avenue des Champs","zip":"75008","city":"Paris","country":"France"}'::jsonb,
   '{"street":"456 Avenue des Champs","zip":"75008","city":"Paris","country":"France"}'::jsonb,
   null, null),

  -- Org 2 clients
  ('00000000-0000-0000-0000-000000000002'::uuid, 'b2b', 'Client Test C SAS', 'Charlie', 'Dubois', 'charlie@client-c.com', '+33211223344',
   '{"street":"789 Boulevard du Commerce","zip":"69001","city":"Lyon","country":"France"}'::jsonb,
   '{"street":"789 Boulevard du Commerce","zip":"69001","city":"Lyon","country":"France"}'::jsonb,
   'FR98765432109', '98765432100001'),

  ('00000000-0000-0000-0000-000000000002'::uuid, 'b2c', null, 'Diana', 'Rousseau', 'diana@client-d.com', '+33455667788',
   '{"street":"321 Place de la République","zip":"13001","city":"Marseille","country":"France"}'::jsonb,
   '{"street":"321 Place de la République","zip":"13001","city":"Marseille","country":"France"}'::jsonb,
   null, null)
ON CONFLICT DO NOTHING;

-- End of seed_demo_quick.sql
