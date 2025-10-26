-- Update remaining modules with categories
-- OASIS 2026

-- AI modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Intelligence Artificielle"')
WHERE code IN ('ai_autopilot', 'ai_orchestrator', 'predictive_ai', 'memory_engine');

-- BI/Analytics modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Reporting & BI"')
WHERE code IN ('analytics_engine', 'collaboration_analytics', 'predictive_analytics', 'reporting_suite');

-- RH modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Ressources Humaines"')
WHERE code IN ('employee_hub', 'payroll_manager', 'performance_tracker', 'talent_acquisition');

-- Collaboration/Admin modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Administration & Autogestion"')
WHERE code IN ('shared_workspace', 'task_sync', 'team_calendar', 'time_tracker', 'milestone_manager', 'resource_planner', 'feedback_loop');

-- Commerce modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Commerce & Vente"')
WHERE code IN ('lead_tracker', 'order_manager', 'social_scheduler');

-- Stock & Logistique
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Stock & Logistique"')
WHERE code IN ('inventory_control');

-- Legal modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Juridique & Securite"')
WHERE code IN ('compliance_tracker', 'contract_manager');

-- Final verification - count by category
SELECT
  COALESCE(metadata->>'category', 'Sans catégorie') as category,
  COUNT(*) as count
FROM modules
GROUP BY metadata->>'category'
ORDER BY count DESC, category;
