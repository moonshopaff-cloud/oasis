-- Mise à jour des catégories des modules
-- Exécuter avec: psql "postgresql://postgres:postgres@localhost:54322/postgres" -f update_modules_categories.sql

-- Commerce & Vente
UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Commerce & Vente"')
WHERE code IN ('pos', 'invoicing', 'quotations', 'catalog', 'payments', 'subscriptions');

-- Stock & Logistique
UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Stock & Logistique"')
WHERE code IN ('inventory', 'warehouses', 'purchase_orders', 'suppliers', 'shipping', 'barcodes');

-- Finance & Comptabilité
UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Finance & Comptabilite"')
WHERE code IN ('accounting', 'expenses', 'banking', 'vat', 'fec_export', 'payroll_basic');

-- Restauration & Hôtellerie
UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Restauration & Hotellerie"')
WHERE code IN ('menu', 'tables', 'reservations', 'kds', 'delivery', 'allergens');

-- Intelligence Artificielle
UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Intelligence Artificielle"')
WHERE code IN ('ai_copilot', 'demand_forecast', 'anomaly_detection', 'ocr_invoices', 'support_bot', 'recommendations');

-- E-Commerce & API
UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"E-Commerce & API"')
WHERE code IN ('woo_sync', 'shopify_sync', 'marketplace_hub', 'price_rules', 'feeds', 'webhooks');

-- Administration & Autogestion
UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Administration & Autogestion"')
WHERE code IN ('admin_hub', 'access_auditor');

-- Juridique & Sécurité
UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Juridique & Securite"')
WHERE code IN ('dpo_suite', 'privacy_requests');

-- Ressources Humaines
UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Ressources Humaines"')
WHERE code IN ('hr_directory');

-- Modules de base (créés par les migrations)
UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Commerce & Vente"')
WHERE code IN ('catalog_basic');

UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Administration & Autogestion"')
WHERE code IN ('org_identity', 'notif_core');

UPDATE public.modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Commerce & Vente"')
WHERE code IN ('crm_basic', 'doc_lite');

-- Vérifier les résultats
SELECT code, name, metadata->>'category' as category, price_cents FROM public.modules ORDER BY metadata->>'category', name;
