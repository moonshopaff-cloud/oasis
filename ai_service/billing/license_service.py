"""
License Manager for Oasis AI Service
Manages module licensing and access control
"""
from typing import List, Dict, Any


class LicenseManager:
    """
    Simple license manager for demo purposes.
    In production, this would connect to Supabase to validate licenses.
    """

    def __init__(self, secret: str):
        """
        Initialize the license manager.

        Args:
            secret: License verification secret
        """
        self.secret = secret
        # Demo modules - all available by default in development
        self._available_modules = [
            {"key": "billing_advanced", "label": "Facturation Avancée", "category": "Finance"},
            {"key": "accounting_full", "label": "Comptabilité Complète", "category": "Finance"},
            {"key": "subscriptions_mgmt", "label": "Gestion Abonnements", "category": "Finance"},
            {"key": "invoicing_pro", "label": "Facturation Pro", "category": "Finance"},
            {"key": "financial_reports", "label": "Rapports Financiers", "category": "Finance"},
            {"key": "ecommerce_basic", "label": "E-commerce Basic", "category": "Commerce"},
            {"key": "pos_retail", "label": "Point de Vente", "category": "Commerce"},
            {"key": "catalog_advanced", "label": "Catalogue Avancé", "category": "Commerce"},
            {"key": "pricing_dynamic", "label": "Tarification Dynamique", "category": "Commerce"},
            {"key": "discounts_coupons", "label": "Remises & Coupons", "category": "Commerce"},
            {"key": "inventory_advanced", "label": "Inventaire Avancé", "category": "Logistique"},
            {"key": "warehouse_mgmt", "label": "Gestion Entrepôt", "category": "Logistique"},
            {"key": "logistics_delivery", "label": "Logistique Livraison", "category": "Logistique"},
            {"key": "suppliers_mgmt", "label": "Gestion Fournisseurs", "category": "Logistique"},
            {"key": "barcode_scanner", "label": "Scanner Code-Barres", "category": "Logistique"},
            {"key": "rh_planning", "label": "Planification RH", "category": "RH"},
            {"key": "rh_payroll", "label": "Paie", "category": "RH"},
            {"key": "rh_recruitment", "label": "Recrutement", "category": "RH"},
            {"key": "rh_performance", "label": "Performance", "category": "RH"},
            {"key": "crm_full", "label": "CRM Complet", "category": "Marketing"},
            {"key": "email_marketing", "label": "Email Marketing", "category": "Marketing"},
            {"key": "loyalty_program", "label": "Programme Fidélité", "category": "Marketing"},
            {"key": "campaigns_mgmt", "label": "Gestion Campagnes", "category": "Marketing"},
            {"key": "ai_copilot", "label": "IA Copilot", "category": "IA"},
            {"key": "ai_forecasting", "label": "IA Prévisions", "category": "IA"},
            {"key": "ai_recommendations", "label": "IA Recommandations", "category": "IA"},
            {"key": "automation_studio", "label": "Studio Automatisation", "category": "IA"},
            {"key": "analytics_advanced", "label": "Analytics Avancé", "category": "Analyse"},
            {"key": "custom_reports", "label": "Rapports Personnalisés", "category": "Analyse"},
            {"key": "bi_dashboard", "label": "Tableau de Bord BI", "category": "Analyse"},
            {"key": "gdpr_compliance", "label": "Conformité RGPD", "category": "Conformité"},
            {"key": "legal_contracts", "label": "Contrats Légaux", "category": "Conformité"},
            {"key": "security_advanced", "label": "Sécurité Avancée", "category": "Conformité"},
            {"key": "api_unlimited", "label": "API Illimitée", "category": "Développeurs"},
            {"key": "webhooks_advanced", "label": "Webhooks Avancés", "category": "Développeurs"},
        ]

    def available_modules(self) -> List[Dict[str, Any]]:
        """
        Return list of all available modules.

        Returns:
            List of module dictionaries with key, label, and category
        """
        return self._available_modules

    def status_for_company(self, company_id: str) -> Dict[str, Any]:
        """
        Check license status for a company.

        Args:
            company_id: The company UUID

        Returns:
            License status information
        """
        # In development/demo mode, all modules are available
        if self.secret == "dev_secret":
            return {
                "company_id": company_id,
                "plan": "demo",
                "active": True,
                "modules_count": len(self._available_modules),
                "modules": [m["key"] for m in self._available_modules]
            }

        # In production, this would query Supabase to check actual licenses
        # For now, return a default response
        return {
            "company_id": company_id,
            "plan": "enterprise",
            "active": True,
            "modules_count": len(self._available_modules),
            "modules": [m["key"] for m in self._available_modules]
        }

    def verify_module_access(self, company_id: str, module_key: str) -> bool:
        """
        Verify if a company has access to a specific module.

        Args:
            company_id: The company UUID
            module_key: The module key to check

        Returns:
            True if access is granted, False otherwise
        """
        # In development/demo mode, all modules are accessible
        if self.secret == "dev_secret":
            return True

        # In production, check against Supabase modules_installed table
        # For now, return True for all demo modules
        module_keys = [m["key"] for m in self._available_modules]
        return module_key in module_keys
