#!/usr/bin/env python3
"""
TESTS COMPLETS SERVICE AI STABLE 2026
====================================
Validation de tous les 15 endpoints avec tests asynchrones
"""

import asyncio
import aiohttp
import time
import json
from typing import Dict, List, Any
from datetime import datetime

class OasisAITester2026:
    """Testeur complet pour Service AI Stable 2026"""
    
    def __init__(self, base_url: str = "http://127.0.0.1:8085"):
        self.base_url = base_url
        self.results = {}
        self.session = None
        
    async def __aenter__(self):
        """Context manager - entrée"""
        self.session = aiohttp.ClientSession(
            timeout=aiohttp.ClientTimeout(total=30)
        )
        return self
        
    async def __aexit__(self, exc_type, exc_val, exc_tb):
        """Context manager - sortie"""
        if self.session:
            await self.session.close()
    
    async def test_endpoint(self, method: str, path: str, data: Dict = None, 
                          expected_status: int = 200) -> Dict[str, Any]:
        """Test d'un endpoint spécifique"""
        start_time = time.time()
        test_result = {
            "method": method,
            "path": path,
            "status": "FAILED",
            "response_time": 0,
            "status_code": None,
            "response_data": None,
            "error": None
        }
        
        try:
            url = f"{self.base_url}{path}"
            
            if method.upper() == "GET":
                async with self.session.get(url) as response:
                    test_result["status_code"] = response.status
                    test_result["response_data"] = await response.json()
            
            elif method.upper() == "POST":
                headers = {"Content-Type": "application/json"}
                async with self.session.post(url, json=data, headers=headers) as response:
                    test_result["status_code"] = response.status
                    test_result["response_data"] = await response.json()
            
            test_result["response_time"] = time.time() - start_time
            
            if test_result["status_code"] == expected_status:
                test_result["status"] = "SUCCESS"
            else:
                test_result["error"] = f"Status attendu: {expected_status}, reçu: {test_result['status_code']}"
                
        except Exception as e:
            test_result["response_time"] = time.time() - start_time
            test_result["error"] = str(e)
            
        return test_result
    
    async def run_all_tests(self) -> Dict[str, Any]:
        """Exécution de tous les tests"""
        print("🧪 TESTS COMPLETS SERVICE AI STABLE 2026")
        print("=" * 60)
        
        # Test 1: Health Check
        print("\n1. Test Health Check...")
        result = await self.test_endpoint("GET", "/api/health")
        self.results["health"] = result
        self._print_result(result)
        
        # Test 2: Racine
        print("\n2. Test Endpoint Racine...")
        result = await self.test_endpoint("GET", "/")
        self.results["root"] = result  
        self._print_result(result)
        
        # Test 3: Génération de texte
        print("\n3. Test Génération de texte...")
        payload = {
            "prompt": "Écris un résumé d'Oasis 2026 en 50 mots",
            "max_tokens": 100,
            "temperature": 0.7
        }
        result = await self.test_endpoint("POST", "/api/generate", payload)
        self.results["generate"] = result
        self._print_result(result)
        
        # Test 4: Résumé
        print("\n4. Test Résumé de texte...")
        payload = {
            "text": "Oasis 2026 est une plateforme révolutionnaire qui centralise tous les besoins business dans une solution locale autonome. Elle offre plus de 70 modules intégrés incluant gestion, ventes, IA locale, RH, e-commerce, finance, collaboration et BI. L'expérience utilisateur est fluide avec une IA multi-agents locale.",
            "length": "short"
        }
        result = await self.test_endpoint("POST", "/api/summarize", payload)
        self.results["summarize"] = result
        self._print_result(result)
        
        # Test 5: Classification
        print("\n5. Test Classification...")
        payload = {
            "text": "Cette facture concerne un achat de matériel informatique pour 1250€",
            "categories": ["facture", "devis", "commande", "livraison", "autre"]
        }
        result = await self.test_endpoint("POST", "/api/classify", payload)
        self.results["classify"] = result
        self._print_result(result)
        
        # Test 6: Extraction
        print("\n6. Test Extraction...")
        payload = {
            "text": "Facture N°2024-001 du 24/10/2024 pour Société ABC, montant 1250.50€ HT",
            "extract_type": "invoice_data"
        }
        result = await self.test_endpoint("POST", "/api/extract", payload)
        self.results["extract"] = result
        self._print_result(result)
        
        # Test 7: RAG Query
        print("\n7. Test RAG Query...")
        payload = {
            "query": "Comment fonctionne Oasis 2026?",
            "context": "knowledge_base"
        }
        result = await self.test_endpoint("POST", "/api/rag/query", payload)
        self.results["rag_query"] = result
        self._print_result(result)
        
        # Test 8: RAG Add Document
        print("\n8. Test RAG Add Document...")
        payload = {
            "content": "Oasis 2026 est le premier SaaS-OS local avec IA multi-agents",
            "metadata": {"source": "documentation", "type": "feature"}
        }
        result = await self.test_endpoint("POST", "/api/rag/add", payload)
        self.results["rag_add"] = result
        self._print_result(result)
        
        # Test 9: License Check
        print("\n9. Test License Check...")
        payload = {"license_key": "oasis-2026-test-key"}\n        result = await self.test_endpoint("POST", "/api/license/check", payload)
        self.results["license_check"] = result
        self._print_result(result)
        
        # Test 10: License Validate
        print("\n10. Test License Validate...")
        payload = {"features": ["ai_generation", "rag_system", "unlimited_users"]}
        result = await self.test_endpoint("POST", "/api/license/validate", payload)
        self.results["license_validate"] = result
        self._print_result(result)
        
        # Test 11: Watchdog Status
        print("\n11. Test Watchdog Status...")
        result = await self.test_endpoint("GET", "/api/watchdog/status")
        self.results["watchdog_status"] = result
        self._print_result(result)
        
        # Test 12: Watchdog Diagnose
        print("\n12. Test Watchdog Diagnose...")
        payload = {"check_all": True}
        result = await self.test_endpoint("POST", "/api/watchdog/diagnose", payload)
        self.results["watchdog_diagnose"] = result
        self._print_result(result)
        
        # Test 13: Agent Chat
        print("\n13. Test Agent Chat...")
        payload = {
            "agent_type": "business",
            "message": "Analyse mes ventes du mois",
            "context": {}
        }
        result = await self.test_endpoint("POST", "/api/agents/chat", payload)
        self.results["agent_chat"] = result
        self._print_result(result)
        
        # Test 14: Agent Task
        print("\n14. Test Agent Task...")
        payload = {
            "agent_type": "finance", 
            "task": "generate_report",
            "parameters": {"period": "monthly", "format": "summary"}
        }
        result = await self.test_endpoint("POST", "/api/agents/task", payload)
        self.results["agent_task"] = result
        self._print_result(result)
        
        # Test 15: Agent List
        print("\n15. Test Agent List...")
        result = await self.test_endpoint("GET", "/api/agents/list")
        self.results["agent_list"] = result
        self._print_result(result)
        
        # Génération du rapport final
        await self._generate_report()
        
        return self.results
    
    def _print_result(self, result: Dict[str, Any]):
        """Affichage formaté d'un résultat de test"""
        status_icon = "✅" if result["status"] == "SUCCESS" else "❌"
        print(f"   {status_icon} {result['method']} {result['path']}")
        print(f"      Status: {result['status_code']} - {result['response_time']:.3f}s")
        
        if result["status"] == "SUCCESS" and result["response_data"]:
            # Affichage partiel de la réponse
            if isinstance(result["response_data"], dict):
                if "response" in result["response_data"]:
                    response_text = str(result["response_data"]["response"])[:100]
                    print(f"      Réponse: {response_text}...")
                elif "status" in result["response_data"]:
                    print(f"      Status: {result['response_data']['status']}")
                else:
                    keys = list(result["response_data"].keys())[:3]
                    print(f"      Clés: {keys}")
        
        if result["error"]:
            print(f"      Erreur: {result['error']}")
    
    async def _generate_report(self):
        """Génération du rapport de test complet"""
        print("\n" + "=" * 60)
        print("📊 RAPPORT DE TEST COMPLET")
        print("=" * 60)
        
        total_tests = len(self.results)
        successful_tests = sum(1 for r in self.results.values() if r["status"] == "SUCCESS")
        failed_tests = total_tests - successful_tests
        
        print(f"\n📈 Statistiques globales:")
        print(f"   • Total tests: {total_tests}")
        print(f"   • Succès: {successful_tests} ({successful_tests/total_tests*100:.1f}%)")
        print(f"   • Échecs: {failed_tests} ({failed_tests/total_tests*100:.1f}%)")
        
        # Temps de réponse moyen
        response_times = [r["response_time"] for r in self.results.values()]
        avg_time = sum(response_times) / len(response_times)
        max_time = max(response_times)
        min_time = min(response_times)
        
        print(f"\n⚡ Performance:")
        print(f"   • Temps moyen: {avg_time:.3f}s")
        print(f"   • Temps max: {max_time:.3f}s")
        print(f"   • Temps min: {min_time:.3f}s")
        
        # Tests échoués
        if failed_tests > 0:
            print(f"\n❌ Tests échoués:")
            for name, result in self.results.items():
                if result["status"] == "FAILED":
                    print(f"   • {name}: {result['error']}")
        
        # Sauvegarde du rapport
        report = {
            "timestamp": datetime.now().isoformat(),
            "summary": {
                "total_tests": total_tests,
                "successful_tests": successful_tests,
                "failed_tests": failed_tests,
                "success_rate": successful_tests/total_tests*100,
                "avg_response_time": avg_time,
                "max_response_time": max_time,
                "min_response_time": min_time
            },
            "detailed_results": self.results
        }
        
        with open("test_report_ai_stable_2026.json", "w", encoding="utf-8") as f:
            json.dump(report, f, indent=2, ensure_ascii=False)
        
        print(f"\n💾 Rapport sauvegardé: test_report_ai_stable_2026.json")
        
        # Verdict final
        if successful_tests == total_tests:
            print(f"\n🎉 TOUS LES TESTS SONT PASSÉS!")
            print("   Service AI Stable 2026 OPÉRATIONNEL")
        elif successful_tests >= total_tests * 0.8:
            print(f"\n⚠️  Service AI partiellement fonctionnel ({successful_tests}/{total_tests})")
            print("   Quelques endpoints nécessitent des corrections")
        else:
            print(f"\n🚨 Service AI nécessite des corrections majeures")
            print(f"   Seulement {successful_tests}/{total_tests} endpoints fonctionnels")

async def main():
    """Fonction principale de test"""
    print("🚀 Démarrage des tests Service AI Stable 2026...")
    print("Assurez-vous que le service tourne sur http://127.0.0.1:8085")
    print("")
    
    # Attente courte pour s'assurer que le service est prêt
    await asyncio.sleep(2)
    
    async with OasisAITester2026() as tester:
        results = await tester.run_all_tests()
    
    print("\n🎯 Tests terminés!")

if __name__ == "__main__":
    asyncio.run(main())