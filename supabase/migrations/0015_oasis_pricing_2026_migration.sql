-- Migration Oasis 2026 - Nouveau Business Model TTC
-- Date: 2025-10-24
-- Version: 2026.1.0

BEGIN;

-- Sauvegarde des anciens plans
CREATE TABLE IF NOT EXISTS public.pricing_plans_backup_2025 AS 
SELECT * FROM public.pricing_plans;

-- Mise à jour de la table pricing_plans pour 2026
ALTER TABLE public.pricing_plans 
ADD COLUMN IF NOT EXISTS price_monthly_ht numeric,
ADD COLUMN IF NOT EXISTS price_yearly_ht numeric,
ADD COLUMN IF NOT EXISTS vat_rate numeric DEFAULT 0.20,
ADD COLUMN IF NOT EXISTS ai_tokens_monthly bigint DEFAULT 0,
ADD COLUMN IF NOT EXISTS support_level text DEFAULT 'community',
ADD COLUMN IF NOT EXISTS max_storage_gb integer;

-- Mise à jour des contraintes
ALTER TABLE public.pricing_plans 
ALTER COLUMN max_storage_mb DROP NOT NULL;

-- Suppression des anciens plans
DELETE FROM public.pricing_plans;

-- Insertion des nouveaux plans TTC 2026
INSERT INTO public.pricing_plans (
  plan_code, plan_name, plan_description,
  price_monthly, price_yearly, 
  price_monthly_ht, price_yearly_ht,
  vat_rate,
  max_users, max_clients, max_documents, max_storage_gb,
  ai_tokens_monthly, support_level,
  included_modules, features,
  is_active, display_order
) VALUES 
  -- Plan Core (Gratuit)
  (
    'core',
    'Core', 
    'Gratuit - Fonctionnalités essentielles pour démarrer',
    0, 0, 0, 0, 0.20,
    3, 30, 50, 1, 1000, 'community',
    '["org_identity", "catalog_basic", "clients_basic", "ai_copilot_basic", "dashboard_basic"]'::jsonb,
    '["5 modules de base inclus", "Copilot IA basique", "1 GB de stockage", "Support communautaire", "Watermark Oasis"]'::jsonb,
    true, 1
  ),
  
  -- Plan Starter (18€ TTC)  
  (
    'starter',
    'Starter',
    'TPE - IA et modules essentiels pour petites entreprises', 
    18, 195, 15, 162.5, 0.20,
    5, 200, 500, 5, 10000, 'email',
    '["pos", "invoicing", "quotations", "catalog", "clients", "ai_copilot", "dashboard", "exports", "marketplace_basic", "inventory_basic", "suppliers_basic", "accounting_basic", "menu_basic", "tables_basic", "hr_directory"]'::jsonb,
    '["15 modules inclus", "IA + RAG avancé", "5 GB de stockage", "Support email", "Sans watermark", "Intégrations de base"]'::jsonb,
    true, 2
  ),

  -- Plan Business (47€ TTC) - POPULAIRE
  (
    'business', 
    'Business',
    'PME - Modules avancés + IA pour croissance',
    47, 508, 39.17, 423.33, 0.20,
    15, 1000, 5000, 25, 100000, 'priority',
    '["pos", "invoicing", "quotations", "catalog", "clients", "payments", "subscriptions", "inventory", "warehouses", "purchase_orders", "suppliers", "shipping", "barcodes", "accounting", "expenses", "banking", "vat", "payroll_basic", "menu", "tables", "reservations", "kds", "delivery", "allergens", "ai_copilot", "demand_forecast", "anomaly_detection", "ocr_invoices", "support_bot", "recommendations", "woo_sync", "shopify_sync", "marketplace_hub", "admin_hub", "hr_directory"]'::jsonb,
    '["35 modules inclus", "IA + Agents spécialisés", "25 GB de stockage", "Support prioritaire", "Intégrations avancées", "Automatisations workflow"]'::jsonb,
    true, 3
  ),

  -- Plan Pro (71€ TTC)
  (
    'pro',
    'Pro', 
    'Grandes PME - Autopilot V2 et modules illimités',
    71, 767, 59.17, 639.17, 0.20,
    50, -1, -1, 100, 500000, 'phone',
    '[]'::jsonb,
    '["55 modules inclus", "Autopilot V2 complet", "100 GB de stockage", "Support téléphonique", "API développeur", "Workflow builder avancé", "Memory Engine IA"]'::jsonb,
    true, 4
  ),

  -- Plan Corporate (107€ TTC)
  (
    'corporate',
    'Corporate',
    'Entreprises - IA personnalisée et modules illimités', 
    107, 1156, 89.17, 963.33, 0.20,
    -1, -1, -1, 500, 2000000, 'dedicated',
    '[]'::jsonb,
    '["Modules illimités", "Custom AI Builder", "500 GB de stockage", "Support dédié", "API illimitée", "White-label options", "Formation on-site", "SLA 99.9%"]'::jsonb,
    true, 5
  ),

  -- Plan Dedicated (155€ TTC)
  (
    'dedicated',
    'Dedicated',
    'Groupes - Infrastructure dédiée et support premium',
    155, 1674, 129.17, 1395, 0.20,
    -1, -1, -1, 2048, -1, 'premium_24_7',
    '[]'::jsonb,
    '["Infrastructure dédiée", "Private Cloud local", "2 TB de stockage", "Support 24/7 Premium", "Développement custom", "Intégrations sur mesure", "Audit sécurité inclus", "SLA 99.99%"]'::jsonb,
    true, 6
  );

-- Table pour les add-ons 2026
CREATE TABLE IF NOT EXISTS public.pricing_addons_2026 (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  addon_code text NOT NULL UNIQUE,
  addon_name text NOT NULL,
  addon_description text,
  category text NOT NULL, -- 'modules', 'ai', 'storage', 'support'
  price_monthly_ttc numeric NOT NULL,
  price_monthly_ht numeric NOT NULL,
  vat_rate numeric DEFAULT 0.20,
  is_active boolean DEFAULT true,
  metadata jsonb DEFAULT '{}',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Insertion des add-ons
INSERT INTO public.pricing_addons_2026 (addon_code, addon_name, addon_description, category, price_monthly_ttc, price_monthly_ht) VALUES
  ('extra_module', 'Module additionnel', 'Module métier supplémentaire', 'modules', 12, 10),
  ('extra_tokens_1k', '1000 tokens IA', 'Tokens IA supplémentaires', 'ai', 1.2, 1.0),
  ('custom_agent', 'Agent IA personnalisé', 'Agent IA sur mesure', 'ai', 60, 50),
  ('private_model', 'Modèle IA privé', 'Modèle IA dédié', 'ai', 120, 100),
  ('extra_storage_gb', 'Stockage +1GB', 'Stockage additionnel', 'storage', 0.6, 0.5),
  ('priority_support', 'Support prioritaire', 'Réponse < 4h', 'support', 24, 20),
  ('dedicated_support', 'Support dédié', 'Account manager', 'support', 120, 100);

-- Vue comparative des plans 2026
CREATE OR REPLACE VIEW public.v_pricing_comparison_2026 AS
SELECT
  plan_code,
  plan_name,
  plan_description,
  price_monthly AS price_monthly_ttc,
  price_yearly AS price_yearly_ttc,
  price_monthly_ht,
  price_yearly_ht,
  CASE 
    WHEN max_users = -1 THEN 'Illimité'
    ELSE max_users::text
  END as users_limit,
  CASE
    WHEN max_clients = -1 THEN 'Illimité' 
    ELSE max_clients::text
  END as clients_limit,
  CASE
    WHEN max_documents = -1 THEN 'Illimité'
    ELSE max_documents::text
  END as documents_limit,
  max_storage_gb::text || ' GB' as storage_limit,
  CASE
    WHEN ai_tokens_monthly = -1 THEN 'Illimité'
    ELSE ai_tokens_monthly::text
  END as ai_tokens_limit,
  support_level,
  jsonb_array_length(included_modules) as modules_count,
  features,
  display_order
FROM public.pricing_plans
WHERE is_active = true
ORDER BY display_order;

-- Table pour tracking des migrations de pricing
CREATE TABLE IF NOT EXISTS public.pricing_migrations_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  migration_version text NOT NULL,
  migration_date timestamptz DEFAULT now(),
  user_id uuid,
  old_plan_code text,
  new_plan_code text,
  migration_type text, -- 'automatic', 'manual', 'grace_period'
  notes text,
  metadata jsonb DEFAULT '{}'
);

-- Politique RLS pour les nouvelles tables
ALTER TABLE public.pricing_addons_2026 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pricing_migrations_log ENABLE ROW LEVEL SECURITY;

-- Politiques d'accès
CREATE POLICY "Public can read active addons" ON public.pricing_addons_2026
  FOR SELECT USING (is_active = true);

CREATE POLICY "Users can read their migrations" ON public.pricing_migrations_log
  FOR SELECT USING (auth.uid() = user_id);

-- Fonction pour calculer le prix total avec add-ons
CREATE OR REPLACE FUNCTION public.calculate_total_price_2026(
  plan_code text,
  addon_codes text[] DEFAULT '{}',
  users_count integer DEFAULT 1,
  billing_cycle text DEFAULT 'monthly'
) RETURNS jsonb AS $$
DECLARE
  base_price numeric := 0;
  addons_price numeric := 0;
  total_price numeric := 0;
  plan_record record;
  addon_record record;
  result jsonb;
BEGIN
  -- Récupérer le prix de base du plan
  SELECT * INTO plan_record 
  FROM public.pricing_plans 
  WHERE pricing_plans.plan_code = calculate_total_price_2026.plan_code 
  AND is_active = true;
  
  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', 'Plan non trouvé');
  END IF;
  
  -- Prix de base selon le cycle
  IF billing_cycle = 'yearly' THEN
    base_price := plan_record.price_yearly;
  ELSE 
    base_price := plan_record.price_monthly;
  END IF;
  
  -- Calculer le prix des add-ons
  FOR addon_record IN 
    SELECT * FROM public.pricing_addons_2026 
    WHERE addon_code = ANY(addon_codes) AND is_active = true
  LOOP
    IF billing_cycle = 'yearly' THEN
      addons_price := addons_price + (addon_record.price_monthly_ttc * 12 * 0.92); -- 8% discount yearly
    ELSE
      addons_price := addons_price + addon_record.price_monthly_ttc;
    END IF;
  END LOOP;
  
  total_price := base_price + addons_price;
  
  -- Construire le résultat
  result := jsonb_build_object(
    'plan_code', plan_code,
    'billing_cycle', billing_cycle,
    'base_price_ttc', base_price,
    'addons_price_ttc', addons_price,
    'total_price_ttc', total_price,
    'currency', 'EUR',
    'vat_included', true,
    'users_count', users_count
  );
  
  RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Mise à jour des métadonnées
UPDATE public.pricing_plans SET metadata = jsonb_set(
  COALESCE(metadata, '{}'),
  '{migration_version}',
  '"2026.1.0"'
);

-- Commentaires
COMMENT ON TABLE public.pricing_plans IS 'Plans tarifaires Oasis 2026 TTC: Core (0€), Starter (18€), Business (47€), Pro (71€), Corporate (107€), Dedicated (155€)';
COMMENT ON TABLE public.pricing_addons_2026 IS 'Add-ons et suppléments pour plans Oasis 2026';
COMMENT ON FUNCTION public.calculate_total_price_2026 IS 'Calcul prix total avec plan de base + add-ons pour 2026';

COMMIT;