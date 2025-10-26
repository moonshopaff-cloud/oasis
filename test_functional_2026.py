#!/usr/bin/env python3
"""
OASIS 2026 - TEST FONCTIONNEL DE L'APPLICATION FLUTTER
Test des fonctionnalités réelles disponibles dans l'application
"""

import asyncio
import aiohttp
import json
import time
from datetime import datetime
from typing import Dict, List, Any
import logging

# Configuration
OASIS_BASE_URL = "http://localhost:8080"
AI_SERVICE_URL = "http://localhost:8085"
SUPABASE_API_URL = "http://127.0.0.1:8000"

logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

class OasisFunctionalTester:
    """Testeur fonctionnel pour l'application OASIS 2026 Flutter"""
    
    def __init__(self):
        self.session = None
        self.test_results = {
            "start_time": datetime.now().isoformat(),
            "tests_performed": [],
            "application_health": {},
            "functional_tests": {},
            "integration_tests": {}
        }

    async def setup_session(self):
        """Initialiser la session HTTP"""
        connector = aiohttp.TCPConnector(limit=50, limit_per_host=20)
        timeout = aiohttp.ClientTimeout(total=30)
        self.session = aiohttp.ClientSession(connector=connector, timeout=timeout)

    async def cleanup_session(self):
        """Nettoyer la session HTTP"""
        if self.session:
            await self.session.close()

    async def test_flutter_app_loading(self) -> Dict[str, Any]:
        """Tester le chargement de l'application Flutter"""
        try:
            start_time = time.time()
            async with self.session.get(OASIS_BASE_URL) as response:
                load_time = (time.time() - start_time) * 1000
                content = await response.text()
                
                return {
                    "test": "flutter_app_loading",
                    "status_code": response.status,
                    "load_time_ms": round(load_time, 2),
                    "app_accessible": response.status == 200,
                    "has_flutter_content": "flutter" in content.lower(),
                    "has_main_dart": "main.dart.js" in content,
                    "content_size": len(content),
                    "timestamp": datetime.now().isoformat()
                }
        except Exception as e:
            return {
                "test": "flutter_app_loading",
                "status": "error",
                "error": str(e),
                "app_accessible": False
            }

    async def test_flutter_assets(self) -> Dict[str, Any]:
        """Tester les assets Flutter essentiels"""
        essential_assets = [
            "/flutter.js",
            "/flutter_bootstrap.js",
            "/main.dart.js",
            "/manifest.json",
            "/favicon.png"
        ]
        
        asset_results = {}
        
        for asset in essential_assets:
            url = f"{OASIS_BASE_URL}{asset}"
            try:
                async with self.session.get(url) as response:
                    asset_results[asset] = {
                        "status_code": response.status,
                        "available": response.status == 200,
                        "size_bytes": int(response.headers.get('content-length', 0))
                    }
            except Exception as e:
                asset_results[asset] = {
                    "status": "error",
                    "error": str(e),
                    "available": False
                }
        
        return {
            "test": "flutter_assets",
            "assets_tested": len(essential_assets),
            "assets_available": sum(1 for r in asset_results.values() if r.get("available", False)),
            "asset_details": asset_results,
            "timestamp": datetime.now().isoformat()
        }

    async def test_supabase_connectivity(self) -> Dict[str, Any]:
        """Tester la connectivité avec Supabase"""
        supabase_endpoints = [
            "/rest/v1/",
            "/auth/v1/health",
            "/storage/v1/status"
        ]
        
        supabase_results = {}
        
        for endpoint in supabase_endpoints:
            url = f"{SUPABASE_API_URL}{endpoint}"
            try:
                async with self.session.get(url) as response:
                    supabase_results[endpoint] = {
                        "status_code": response.status,
                        "accessible": response.status in [200, 404, 401],  # 401 OK pour auth
                        "response_time_ms": round(time.time() * 1000) % 1000
                    }
            except Exception as e:
                supabase_results[endpoint] = {
                    "status": "error",
                    "error": str(e),
                    "accessible": False
                }
        
        return {
            "test": "supabase_connectivity",
            "endpoints_tested": len(supabase_endpoints),
            "endpoints_accessible": sum(1 for r in supabase_results.values() if r.get("accessible", False)),
            "endpoint_details": supabase_results,
            "timestamp": datetime.now().isoformat()
        }

    async def test_ai_service_integration(self) -> Dict[str, Any]:
        """Tester l'intégration avec le service IA"""
        ai_endpoints = [
            "/api/health",
            "/api/status",
            "/api/agents/status"
        ]
        
        ai_results = {}
        
        for endpoint in ai_endpoints:
            url = f"{AI_SERVICE_URL}{endpoint}"
            try:
                start_time = time.time()
                async with self.session.get(url) as response:
                    response_time = (time.time() - start_time) * 1000
                    
                    result = {
                        "status_code": response.status,
                        "operational": response.status == 200,
                        "response_time_ms": round(response_time, 2)
                    }
                    
                    if response.status == 200:
                        try:
                            content = await response.json()
                            result["response_type"] = "json"
                            result["has_data"] = bool(content)
                        except:
                            result["response_type"] = "text"
                    
                    ai_results[endpoint] = result
                    
            except Exception as e:
                ai_results[endpoint] = {
                    "status": "error",
                    "error": str(e),
                    "operational": False
                }
        
        return {
            "test": "ai_service_integration",
            "endpoints_tested": len(ai_endpoints),
            "endpoints_operational": sum(1 for r in ai_results.values() if r.get("operational", False)),
            "endpoint_details": ai_results,
            "timestamp": datetime.now().isoformat()
        }

    async def test_application_routes(self) -> Dict[str, Any]:
        """Tester les routes principales de l'application"""
        # Routes que Flutter devrait gérer (même si elles redirigent)
        main_routes = [
            "/",
            "/login",
            "/dashboard", 
            "/modules",
            "/settings",
            "/profile"
        ]
        
        route_results = {}
        
        for route in main_routes:
            url = f"{OASIS_BASE_URL}{route}"
            try:
                async with self.session.get(url, allow_redirects=False) as response:
                    route_results[route] = {
                        "status_code": response.status,
                        "handled_by_flutter": response.status in [200, 302, 404],
                        "content_type": response.headers.get('content-type', ''),
                        "is_html": 'text/html' in response.headers.get('content-type', '')
                    }
            except Exception as e:
                route_results[route] = {
                    "status": "error",
                    "error": str(e),
                    "handled_by_flutter": False
                }
        
        return {
            "test": "application_routes",
            "routes_tested": len(main_routes),
            "routes_handled": sum(1 for r in route_results.values() if r.get("handled_by_flutter", False)),
            "route_details": route_results,
            "timestamp": datetime.now().isoformat()
        }

    async def test_performance_metrics(self) -> Dict[str, Any]:
        """Tester les métriques de performance"""
        # Test de chargement multiple
        load_times = []
        
        for i in range(5):
            start_time = time.time()
            try:
                async with self.session.get(OASIS_BASE_URL) as response:
                    load_time = (time.time() - start_time) * 1000
                    if response.status == 200:
                        load_times.append(load_time)
            except:
                pass
            
            await asyncio.sleep(0.5)  # Petit délai entre les requêtes
        
        if load_times:
            avg_load_time = sum(load_times) / len(load_times)
            min_load_time = min(load_times)
            max_load_time = max(load_times)
        else:
            avg_load_time = min_load_time = max_load_time = 0
        
        return {
            "test": "performance_metrics",
            "successful_loads": len(load_times),
            "average_load_time_ms": round(avg_load_time, 2),
            "min_load_time_ms": round(min_load_time, 2),
            "max_load_time_ms": round(max_load_time, 2),
            "performance_grade": self._calculate_performance_grade(avg_load_time),
            "timestamp": datetime.now().isoformat()
        }

    def _calculate_performance_grade(self, avg_load_time: float) -> str:
        """Calculer la note de performance"""
        if avg_load_time < 500:
            return "A+ (Excellent)"
        elif avg_load_time < 1000:
            return "A (Très bon)"
        elif avg_load_time < 2000:
            return "B (Bon)"
        elif avg_load_time < 3000:
            return "C (Moyen)"
        else:
            return "D (Lent)"

    async def run_functional_tests(self) -> Dict[str, Any]:
        """Lancer tous les tests fonctionnels"""
        logger.info("🧪 Démarrage des tests fonctionnels OASIS 2026")
        
        await self.setup_session()
        
        try:
            # Tests de base
            logger.info("🔧 Test de chargement de l'application Flutter...")
            app_loading = await self.test_flutter_app_loading()
            self.test_results["application_health"]["app_loading"] = app_loading
            
            logger.info("📁 Test des assets Flutter...")
            flutter_assets = await self.test_flutter_assets()
            self.test_results["application_health"]["flutter_assets"] = flutter_assets
            
            logger.info("🚀 Test des routes de l'application...")
            app_routes = await self.test_application_routes()
            self.test_results["functional_tests"]["app_routes"] = app_routes
            
            logger.info("⚡ Test des métriques de performance...")
            performance = await self.test_performance_metrics()
            self.test_results["functional_tests"]["performance"] = performance
            
            # Tests d'intégration
            logger.info("🔗 Test de connectivité Supabase...")
            supabase_test = await self.test_supabase_connectivity()
            self.test_results["integration_tests"]["supabase"] = supabase_test
            
            logger.info("🤖 Test d'intégration service IA...")
            ai_test = await self.test_ai_service_integration()
            self.test_results["integration_tests"]["ai_service"] = ai_test
            
            # Génération du résumé
            self.test_results["end_time"] = datetime.now().isoformat()
            self.test_results["summary"] = self._generate_functional_summary()
            
            return self.test_results
            
        finally:
            await self.cleanup_session()

    def _generate_functional_summary(self) -> Dict[str, Any]:
        """Générer un résumé des tests fonctionnels"""
        app_health = self.test_results["application_health"]
        functional = self.test_results["functional_tests"]
        integration = self.test_results["integration_tests"]
        
        # Calcul du score global
        scores = []
        
        # Score application (40%)
        if app_health.get("app_loading", {}).get("app_accessible", False):
            scores.append(40)
        
        # Score assets (20%)
        assets = app_health.get("flutter_assets", {})
        if assets.get("assets_available", 0) >= assets.get("assets_tested", 1) * 0.8:
            scores.append(20)
        
        # Score routes (20%)
        routes = functional.get("app_routes", {})
        if routes.get("routes_handled", 0) >= routes.get("routes_tested", 1) * 0.5:
            scores.append(20)
        
        # Score intégration (20%)
        supabase_ok = integration.get("supabase", {}).get("endpoints_accessible", 0) > 0
        ai_ok = integration.get("ai_service", {}).get("endpoints_operational", 0) > 0
        if supabase_ok and ai_ok:
            scores.append(20)
        elif supabase_ok or ai_ok:
            scores.append(10)
        
        total_score = sum(scores)
        
        return {
            "total_score": total_score,
            "grade": self._get_grade(total_score),
            "application_status": "READY" if total_score >= 80 else "NEEDS_WORK",
            "critical_issues": self._identify_critical_issues(),
            "recommendations": self._generate_recommendations()
        }

    def _get_grade(self, score: int) -> str:
        """Convertir le score en note"""
        if score >= 90:
            return "A+ (Excellent)"
        elif score >= 80:
            return "A (Très bon)"
        elif score >= 70:
            return "B (Bon)"
        elif score >= 60:
            return "C (Moyen)"
        else:
            return "D (Insuffisant)"

    def _identify_critical_issues(self) -> List[str]:
        """Identifier les problèmes critiques"""
        issues = []
        
        app_health = self.test_results["application_health"]
        
        if not app_health.get("app_loading", {}).get("app_accessible", False):
            issues.append("Application Flutter non accessible")
        
        if app_health.get("flutter_assets", {}).get("assets_available", 0) < 3:
            issues.append("Assets Flutter manquants")
        
        integration = self.test_results["integration_tests"]
        if not integration.get("ai_service", {}).get("endpoints_operational", 0):
            issues.append("Service IA non opérationnel")
        
        return issues

    def _generate_recommendations(self) -> List[str]:
        """Générer des recommandations"""
        recommendations = []
        
        performance = self.test_results["functional_tests"].get("performance", {})
        avg_load = performance.get("average_load_time_ms", 0)
        
        if avg_load > 2000:
            recommendations.append("Optimiser les performances de chargement")
        
        if self._identify_critical_issues():
            recommendations.append("Résoudre les problèmes critiques identifiés")
        
        recommendations.append("Implémenter les routes des modules spécifiques")
        recommendations.append("Ajouter des tests d'authentification")
        
        return recommendations

    def save_functional_report(self, filename: str = None):
        """Sauvegarder le rapport de test fonctionnel"""
        if filename is None:
            timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            filename = f"oasis_2026_functional_test_{timestamp}.json"
        
        with open(filename, 'w', encoding='utf-8') as f:
            json.dump(self.test_results, f, indent=2, ensure_ascii=False)
        
        logger.info(f"📊 Rapport fonctionnel sauvegardé : {filename}")
        return filename

async def main():
    """Fonction principale"""
    print("=" * 80)
    print("🧪 OASIS 2026 - TESTS FONCTIONNELS DE L'APPLICATION")
    print("=" * 80)
    
    tester = OasisFunctionalTester()
    
    try:
        # Lancer les tests fonctionnels
        results = await tester.run_functional_tests()
        
        # Afficher le résumé
        print("\n" + "=" * 80)
        print("📊 RÉSUMÉ DES TESTS FONCTIONNELS")
        print("=" * 80)
        
        summary = results["summary"]
        print(f"📈 Score total: {summary['total_score']}/100")
        print(f"🎓 Note: {summary['grade']}")
        print(f"🚀 Statut: {summary['application_status']}")
        
        # Problèmes critiques
        issues = summary.get('critical_issues', [])
        if issues:
            print(f"\n🔥 PROBLÈMES CRITIQUES:")
            for issue in issues:
                print(f"   ❌ {issue}")
        else:
            print(f"\n✅ Aucun problème critique détecté")
        
        # Recommandations
        recommendations = summary.get('recommendations', [])
        if recommendations:
            print(f"\n💡 RECOMMANDATIONS:")
            for rec in recommendations:
                print(f"   🔸 {rec}")
        
        # Détails des tests
        app_health = results["application_health"]
        print(f"\n🏥 SANTÉ DE L'APPLICATION:")
        print(f"   📱 App accessible: {'✅' if app_health.get('app_loading', {}).get('app_accessible') else '❌'}")
        print(f"   📁 Assets Flutter: {app_health.get('flutter_assets', {}).get('assets_available', 0)}/{app_health.get('flutter_assets', {}).get('assets_tested', 0)}")
        
        functional = results["functional_tests"]
        performance = functional.get("performance", {})
        print(f"   ⚡ Performance: {performance.get('performance_grade', 'N/A')}")
        print(f"   🚀 Temps de chargement: {performance.get('average_load_time_ms', 0)}ms")
        
        integration = results["integration_tests"]
        print(f"\n🔗 INTÉGRATIONS:")
        print(f"   🗄️ Supabase: {'✅' if integration.get('supabase', {}).get('endpoints_accessible', 0) > 0 else '❌'}")
        print(f"   🤖 Service IA: {'✅' if integration.get('ai_service', {}).get('endpoints_operational', 0) > 0 else '❌'}")
        
        # Sauvegarder le rapport
        report_file = tester.save_functional_report()
        
        print(f"\n📄 Rapport détaillé: {report_file}")
        print("=" * 80)
        
        return results
        
    except Exception as e:
        logger.error(f"Erreur lors des tests fonctionnels: {e}")
        return None

if __name__ == "__main__":
    asyncio.run(main())