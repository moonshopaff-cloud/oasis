-- ================================================
-- OASIS 2026 - Activation de TOUS les modules
-- Pour l'organisation Demo OASIS 2026
-- ================================================

-- ID de l'organisation
DO $$
DECLARE
    v_org_id uuid := '7aee2d84-0000-0000-0000-000000000001'::uuid;
BEGIN

-- ================================================
-- 1. INSERTION DES MODULES DANS LA TABLE modules
-- ================================================

-- COLLABORATION (8 modules)
INSERT INTO modules (code, name, kind, price_cents, description) VALUES
('chat_hub', 'Chat Hub', 'standard', 0, 'Chat équipe temps réel avec IA'),
('video_conf', 'Video Conference', 'standard', 0, 'Visioconférence intégrée'),
('shared_workspace', 'Shared Workspace', 'standard', 0, 'Espace de travail partagé'),
('team_calendar', 'Team Calendar', 'standard', 0, 'Calendrier équipe synchronisé'),
('task_sync', 'Task Sync', 'standard', 0, 'Synchronisation de tâches'),
('knowledge_base', 'Knowledge Base', 'standard', 0, 'Base de connaissances'),
('feedback_loop', 'Feedback Loop', 'standard', 0, 'Système de feedback'),
('collaboration_analytics', 'Collaboration Analytics', 'standard', 0, 'Analytics collaboration')
ON CONFLICT (code) DO NOTHING;

-- PROJETS (4 modules)
INSERT INTO modules (code, name, kind, price_cents, description) VALUES
('project_hub', 'Project Hub', 'standard', 0, 'Gestion de projets'),
('time_tracker', 'Time Tracker', 'standard', 0, 'Suivi du temps'),
('milestone_manager', 'Milestone Manager', 'standard', 0, 'Gestion des jalons'),
('resource_planner', 'Resource Planner', 'standard', 0, 'Planification ressources')
ON CONFLICT (code) DO NOTHING;

-- MARKETING (4 modules)
INSERT INTO modules (code, name, kind, price_cents, description) VALUES
('campaign_manager', 'Campaign Manager', 'standard', 0, 'Gestion de campagnes'),
('content_studio', 'Content Studio', 'standard', 0, 'Studio de création avec IA'),
('social_scheduler', 'Social Scheduler', 'standard', 0, 'Planification réseaux sociaux'),
('lead_tracker', 'Lead Tracker', 'standard', 0, 'Suivi des prospects')
ON CONFLICT (code) DO NOTHING;

-- RH (4 modules)
INSERT INTO modules (code, name, kind, price_cents, description) VALUES
('employee_hub', 'Employee Hub', 'standard', 0, 'Portail employé'),
('payroll_manager', 'Payroll Manager', 'standard', 0, 'Gestion de paie'),
('talent_acquisition', 'Talent Acquisition', 'standard', 0, 'Recrutement'),
('performance_tracker', 'Performance Tracker', 'standard', 0, 'Évaluations performance')
ON CONFLICT (code) DO NOTHING;

-- LEGAL (4 modules)
INSERT INTO modules (code, name, kind, price_cents, description) VALUES
('contract_manager', 'Contract Manager', 'standard', 0, 'Gestion de contrats'),
('compliance_tracker', 'Compliance Tracker', 'standard', 0, 'Conformité réglementaire'),
('legal_docs', 'Legal Documents', 'standard', 0, 'Documents juridiques'),
('audit_trail', 'Audit Trail', 'standard', 0, 'Piste audit complète')
ON CONFLICT (code) DO NOTHING;

-- BI (4 modules)
INSERT INTO modules (code, name, kind, price_cents, description) VALUES
('analytics_engine', 'Analytics Engine', 'standard', 0, 'Moteur analytics'),
('reporting_suite', 'Reporting Suite', 'standard', 0, 'Suite de reporting'),
('data_warehouse', 'Data Warehouse', 'standard', 0, 'Entrepôt de données'),
('predictive_analytics', 'Predictive Analytics', 'standard', 0, 'Analytics prédictive')
ON CONFLICT (code) DO NOTHING;

-- COMMERCE (4 modules)
INSERT INTO modules (code, name, kind, price_cents, description) VALUES
('order_manager', 'Order Manager', 'standard', 0, 'Gestion des commandes'),
('inventory_control', 'Inventory Control', 'standard', 0, 'Contrôle des stocks'),
('payment_gateway', 'Payment Gateway', 'standard', 0, 'Passerelle de paiement'),
('customer_portal', 'Customer Portal', 'standard', 0, 'Portail client')
ON CONFLICT (code) DO NOTHING;

-- IA AVANCÉE (4 modules)
INSERT INTO modules (code, name, kind, price_cents, description) VALUES
('ai_autopilot', 'AI Autopilot', 'standard', 0, 'Pilote automatique IA avec 13 agents'),
('memory_engine', 'Memory Engine', 'standard', 0, 'Moteur de mémoire IA'),
('predictive_ai', 'Predictive AI', 'standard', 0, 'IA prédictive avancée'),
('ai_orchestrator', 'AI Orchestrator', 'standard', 0, 'Orchestrateur multi-agents')
ON CONFLICT (code) DO NOTHING;

RAISE NOTICE 'Modules insérés dans la table modules';

-- ================================================
-- 2. ACTIVATION DES MODULES POUR L''ORGANISATION
-- ================================================

INSERT INTO organisation_modules (org_id, module_id, status, activated_at)
SELECT
    v_org_id,
    m.id,
    'active',
    NOW()
FROM modules m
ON CONFLICT (org_id, module_id) DO UPDATE SET
    status = 'active',
    activated_at = NOW();

RAISE NOTICE 'Modules activés pour organisation: %', v_org_id;

END $$;

-- ================================================
-- 3. VÉRIFICATION
-- ================================================

SELECT 
    'Total modules dans DB' as type,
    COUNT(*) as count
FROM modules;

SELECT 
    'Modules activés pour org' as type,
    COUNT(*) as count
FROM organisation_modules
WHERE org_id = '7aee2d84-0000-0000-0000-000000000001'::uuid
AND status = 'active';

-- Liste des modules activés
SELECT 
    m.code,
    m.name,
    m.kind,
    om.status,
    om.activated_at
FROM organisation_modules om
JOIN modules m ON om.module_id = m.id
WHERE om.org_id = '7aee2d84-0000-0000-0000-000000000001'::uuid
AND om.status = 'active'
ORDER BY m.kind, m.name;
