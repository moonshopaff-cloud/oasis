-- Update module metadata with proper categories for marketplace filtering
-- OASIS 2026

-- Collaboration modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Administration & Autogestion"')
WHERE code IN ('chat_hub', 'video_conf', 'knowledge_base', 'team_drive', 'social_feed', 'task_board', 'calendar_sync', 'whiteboard');

-- Projets modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Administration & Autogestion"')
WHERE code IN ('project_hub', 'gantt_pro', 'resource_plan', 'time_track', 'budget_control', 'milestone_track', 'risk_manager', 'doc_version');

-- Marketing modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Commerce & Vente"')
WHERE code IN ('campaign_manager', 'email_auto', 'social_media', 'seo_tools', 'analytics_pro', 'lead_scoring', 'ab_testing', 'content_studio');

-- RH modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Ressources Humaines"')
WHERE code IN ('recruit_hub', 'onboarding', 'payroll_auto', 'performance_rev', 'training_lms', 'leave_manager', 'talent_pool', 'org_chart');

-- Legal modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Juridique & Securite"')
WHERE code IN ('contract_mgmt', 'compliance_track', 'gdpr_suite', 'audit_trail', 'signature_e', 'legal_docs', 'ip_manager', 'dispute_res');

-- BI modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Reporting & BI"')
WHERE code IN ('dashboard_builder', 'data_warehouse', 'report_gen', 'kpi_monitor', 'forecast_ai', 'data_viz', 'etl_pipeline', 'self_service_bi');

-- Commerce modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Commerce & Vente"')
WHERE code IN ('pos_advanced', 'invoicing_pro', 'quote_builder', 'pricing_engine', 'sales_pipeline', 'customer_portal', 'loyalty_program', 'payment_gateway');

-- IA Avancée modules
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Intelligence Artificielle"')
WHERE code IN ('ai_copilot', 'nlp_analyzer', 'vision_ocr', 'predictive_model', 'chatbot_builder', 'sentiment_analysis', 'recommendation_ai', 'voice_assistant');

-- Core modules - Administration
UPDATE modules SET metadata = jsonb_set(COALESCE(metadata, '{}'::jsonb), '{category}', '"Administration & Autogestion"')
WHERE code IN ('org_identity', 'catalog_basic', 'crm_basic', 'doc_lite', 'notif_core');

-- Verify the update
SELECT code, name, metadata->>'category' as category
FROM modules
ORDER BY metadata->>'category', name;
