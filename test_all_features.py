#!/usr/bin/env python3
"""
Script de test complet pour Oasis
Teste tous les modules, fonctionnalités et Edge Functions
"""

import requests
import json
from datetime import datetime

# Configuration
SUPABASE_URL = "http://127.0.0.1:8000"
ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"

# Couleurs pour les logs
GREEN = '\033[92m'
RED = '\033[91m'
YELLOW = '\033[93m'
BLUE = '\033[94m'
RESET = '\033[0m'

class OasisTester:
    def __init__(self):
        self.session = requests.Session()
        self.session.headers.update({
            'apikey': ANON_KEY,
            'Content-Type': 'application/json'
        })
        self.access_token = None
        self.user_id = None
        self.org_id = None
        self.test_results = []

    def log(self, message, status="INFO"):
        color = BLUE
        if status == "SUCCESS":
            color = GREEN
        elif status == "ERROR":
            color = RED
        elif status == "WARNING":
            color = YELLOW

        print(f"{color}[{status}]{RESET} {message}")

    def test(self, name, func):
        """Execute un test et enregistre le résultat"""
        self.log(f"\n{'='*60}", "INFO")
        self.log(f"TEST: {name}", "INFO")
        self.log(f"{'='*60}", "INFO")

        try:
            result = func()
            if result:
                self.log(f"[OK] {name}", "SUCCESS")
                self.test_results.append((name, True, None))
            else:
                self.log(f"[FAIL] {name}", "ERROR")
                self.test_results.append((name, False, "Test returned False"))
        except Exception as e:
            self.log(f"[FAIL] {name}: {str(e)}", "ERROR")
            self.test_results.append((name, False, str(e)))

    # ========================================
    # TESTS D'AUTHENTIFICATION
    # ========================================

    def test_login_demo1(self):
        """Test connexion avec demo1@oasis.app"""
        self.log("Connexion avec demo1@oasis.app...", "INFO")

        response = self.session.post(
            f"{SUPABASE_URL}/auth/v1/token?grant_type=password",
            json={
                "email": "demo1@oasis.app",
                "password": "demo123456"
            }
        )

        self.log(f"Status: {response.status_code}", "INFO")

        if response.status_code == 200:
            data = response.json()
            self.access_token = data.get('access_token')
            self.user_id = data.get('user', {}).get('id')

            # Mettre à jour le header avec le token
            self.session.headers.update({
                'Authorization': f'Bearer {self.access_token}'
            })

            self.log(f"User ID: {self.user_id}", "SUCCESS")
            self.log(f"Token: {self.access_token[:20]}...", "SUCCESS")
            return True
        else:
            self.log(f"Erreur: {response.text}", "ERROR")
            return False

    def test_get_user_org(self):
        """Test Edge Function get_user_org"""
        self.log("Appel de get_user_org...", "INFO")

        response = self.session.post(
            f"{SUPABASE_URL}/functions/v1/get_user_org",
            json={"userId": self.user_id}
        )

        self.log(f"Status: {response.status_code}", "INFO")
        self.log(f"Response: {response.text}", "INFO")

        if response.status_code == 200:
            data = response.json()
            if data.get('status') == 'ok':
                org_data = data.get('data', {})
                self.org_id = org_data.get('orgId')
                role = org_data.get('role')

                self.log(f"Organisation ID: {self.org_id}", "SUCCESS")
                self.log(f"Role: {role}", "SUCCESS")
                return True

        self.log(f"Erreur: {response.text}", "ERROR")
        return False

    # ========================================
    # TESTS DE MODULES
    # ========================================

    def test_list_modules(self):
        """Test récupération de la liste des modules"""
        self.log("Récupération de tous les modules...", "INFO")

        response = self.session.get(
            f"{SUPABASE_URL}/rest/v1/modules",
            params={"select": "code,name,kind,price_cents"}
        )

        self.log(f"Status: {response.status_code}", "INFO")

        if response.status_code == 200:
            modules = response.json()
            self.log(f"Nombre de modules: {len(modules)}", "SUCCESS")

            # Afficher quelques modules
            for module in modules[:5]:
                self.log(f"  - {module.get('code')}: {module.get('name')} ({module.get('price_cents')/100}€)", "INFO")

            return len(modules) > 0

        return False

    def test_get_org_modules(self):
        """Test récupération des modules de l'organisation"""
        self.log(f"Récupération des modules pour l'org {self.org_id}...", "INFO")

        response = self.session.get(
            f"{SUPABASE_URL}/rest/v1/organisation_modules",
            params={
                "select": "module_id,status,modules(code,name)",
                "org_id": f"eq.{self.org_id}"
            }
        )

        self.log(f"Status: {response.status_code}", "INFO")

        if response.status_code == 200:
            org_modules = response.json()
            self.log(f"Modules activés: {len(org_modules)}", "SUCCESS")

            # Afficher les 10 premiers modules
            for mod in org_modules[:10]:
                module_info = mod.get('modules', {})
                self.log(f"  - {module_info.get('code')}: {module_info.get('name')} [{mod.get('status')}]", "INFO")

            return len(org_modules) > 0

        return False

    # ========================================
    # TESTS DE PANIER ET CHECKOUT
    # ========================================

    def test_cart_pricing_single(self):
        """Test cart_pricing avec 1 module"""
        self.log("Test pricing pour 1 module...", "INFO")

        response = self.session.post(
            f"{SUPABASE_URL}/functions/v1/cart_pricing",
            json={"items": ["pos"]}
        )

        self.log(f"Status: {response.status_code}", "INFO")
        self.log(f"Response: {response.text}", "INFO")

        if response.status_code == 200:
            data = response.json()
            self.log(f"Prix pour 1 module: {data.get('total_eur')} EUR", "SUCCESS")
            return data.get('total_eur') == 10

        return False

    def test_cart_pricing_pack(self):
        """Test cart_pricing avec un pack de 6 modules"""
        self.log("Test pricing pour 6 modules (1 pack)...", "INFO")

        modules = ["pos", "invoicing", "quotations", "catalog", "payments", "subscriptions"]

        response = self.session.post(
            f"{SUPABASE_URL}/functions/v1/cart_pricing",
            json={"items": modules}
        )

        self.log(f"Status: {response.status_code}", "INFO")
        self.log(f"Response: {response.text}", "INFO")

        if response.status_code == 200:
            data = response.json()
            self.log(f"Prix pour 6 modules: {data.get('total_eur')} EUR", "SUCCESS")
            return data.get('total_eur') == 50

        return False

    def test_cart_pricing_mixed(self):
        """Test cart_pricing avec 8 modules (1 pack + 2 modules)"""
        self.log("Test pricing pour 8 modules...", "INFO")

        modules = ["pos", "invoicing", "quotations", "catalog", "payments", "subscriptions", "inventory", "warehouses"]

        response = self.session.post(
            f"{SUPABASE_URL}/functions/v1/cart_pricing",
            json={"items": modules}
        )

        self.log(f"Status: {response.status_code}", "INFO")
        self.log(f"Response: {response.text}", "INFO")

        if response.status_code == 200:
            data = response.json()
            expected = 50 + 2*10  # 1 pack (50) + 2 modules (20)
            self.log(f"Prix pour 8 modules: {data.get('total_eur')} EUR (attendu: {expected} EUR)", "SUCCESS")
            return data.get('total_eur') == expected

        return False

    def test_checkout_modules(self):
        """Test checkout_modules avec plusieurs modules"""
        self.log("Test checkout avec 3 modules...", "INFO")

        modules = ["accounting", "expenses", "banking"]

        response = self.session.post(
            f"{SUPABASE_URL}/functions/v1/checkout_modules",
            json={
                "items": modules,
                "orgId": self.org_id
            }
        )

        self.log(f"Status: {response.status_code}", "INFO")
        self.log(f"Response: {response.text}", "INFO")

        if response.status_code == 200:
            data = response.json()
            if data.get('status') == 'ok':
                checkout_data = data.get('data', {})
                self.log(f"Total: {checkout_data.get('total_eur')} EUR", "SUCCESS")
                self.log(f"Items: {len(checkout_data.get('items', []))}", "SUCCESS")
                return True

        return False

    # ========================================
    # TESTS DE CLIENTS
    # ========================================

    def test_list_clients(self):
        """Test récupération des clients"""
        self.log(f"Récupération des clients de l'org {self.org_id}...", "INFO")

        response = self.session.get(
            f"{SUPABASE_URL}/rest/v1/clients",
            params={
                "select": "id,company,first_name,last_name,email,type",
                "org_id": f"eq.{self.org_id}"
            }
        )

        self.log(f"Status: {response.status_code}", "INFO")

        if response.status_code == 200:
            clients = response.json()
            self.log(f"Nombre de clients: {len(clients)}", "SUCCESS")

            for client in clients:
                name = client.get('company') or f"{client.get('first_name')} {client.get('last_name')}"
                self.log(f"  - {name} ({client.get('type')}): {client.get('email')}", "INFO")

            return len(clients) > 0

        return False

    # ========================================
    # TESTS DE CONSENTEMENTS
    # ========================================

    def test_get_consents(self):
        """Test récupération des consentements"""
        self.log(f"Récupération des consentements pour user {self.user_id}...", "INFO")

        response = self.session.get(
            f"{SUPABASE_URL}/rest/v1/user_consents",
            params={
                "select": "accepted_terms,accepted_privacy,consent_marketing,consent_ai,consent_rgpd",
                "user_id": f"eq.{self.user_id}",
                "org_id": f"eq.{self.org_id}"
            }
        )

        self.log(f"Status: {response.status_code}", "INFO")

        if response.status_code == 200:
            consents = response.json()
            if len(consents) > 0:
                consent = consents[0]
                self.log(f"Terms: {consent.get('accepted_terms')}", "INFO")
                self.log(f"Privacy: {consent.get('accepted_privacy')}", "INFO")
                self.log(f"Marketing: {consent.get('consent_marketing')}", "INFO")
                self.log(f"AI: {consent.get('consent_ai')}", "INFO")
                self.log(f"RGPD: {consent.get('consent_rgpd')}", "SUCCESS")
                return True

        return False

    # ========================================
    # RAPPORT FINAL
    # ========================================

    def print_summary(self):
        """Affiche le résumé des tests"""
        self.log("\n" + "="*60, "INFO")
        self.log("RÉSUMÉ DES TESTS", "INFO")
        self.log("="*60, "INFO")

        total = len(self.test_results)
        passed = sum(1 for _, success, _ in self.test_results if success)
        failed = total - passed

        for name, success, error in self.test_results:
            status = "[OK]" if success else "[FAIL]"
            color = GREEN if success else RED
            print(f"{color}{status}{RESET} {name}")
            if error and not success:
                print(f"  {RED}Erreur: {error}{RESET}")

        self.log(f"\nTotal: {total} tests", "INFO")
        self.log(f"Réussis: {passed}", "SUCCESS")
        self.log(f"Échoués: {failed}", "ERROR" if failed > 0 else "SUCCESS")

        percentage = (passed / total * 100) if total > 0 else 0
        self.log(f"Taux de réussite: {percentage:.1f}%", "SUCCESS" if percentage == 100 else "WARNING")

def main():
    tester = OasisTester()

    # Tests d'authentification
    tester.test("Connexion demo1@oasis.app", tester.test_login_demo1)
    tester.test("Récupération organisation (get_user_org)", tester.test_get_user_org)

    # Tests de modules
    tester.test("Liste de tous les modules", tester.test_list_modules)
    tester.test("Modules de l'organisation", tester.test_get_org_modules)

    # Tests de pricing
    tester.test("Pricing 1 module (10 EUR)", tester.test_cart_pricing_single)
    tester.test("Pricing 6 modules - Pack (50 EUR)", tester.test_cart_pricing_pack)
    tester.test("Pricing 8 modules - Pack + 2 (70 EUR)", tester.test_cart_pricing_mixed)

    # Tests de checkout
    tester.test("Checkout avec 3 modules", tester.test_checkout_modules)

    # Tests de clients
    tester.test("Liste des clients", tester.test_list_clients)

    # Tests de consentements
    tester.test("Récupération consentements RGPD", tester.test_get_consents)

    # Afficher le résumé
    tester.print_summary()

if __name__ == "__main__":
    main()
