#!/usr/bin/env python3
"""
TEST PRODUCTION OASIS 2026
==========================
Validation complète système avant déploiement
Tests d'intégration, performance, sécurité
"""

import asyncio
import aiohttp
import aiofiles
import json
import time
import psutil
import sys
import subprocess
from pathlib import Path
from typing import Dict, List, Any, Optional
from dataclasses import dataclass
from datetime import datetime
import logging

# Configuration logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('test_production_2026.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger("test_production")

@dataclass
class TestResult:
    """Résultat d'un test"""
    name: str
    passed: bool
    duration: float
    details: Dict[str, Any]
    error: Optional[str] = None

@dataclass
class SystemMetrics:
    """Métriques système pendant tests"""
    cpu_percent: float
    memory_percent: float
    memory_used_mb: float
    disk_percent: float
    load_avg: Optional[List[float]] = None

class ProductionTester:
    """Testeur de validation production"""
    
    def __init__(self, base_url: str = "http://localhost:8085"):
        self.base_url = base_url
        self.results: List[TestResult] = []
        self.start_time = datetime.now()
        
        # Configuration tests
        self.config = {
            "timeout": 30,
            "max_response_time": 2.0,
            "stress_duration": 60,
            "concurrent_requests": 10,
            "memory_limit_mb": 512,
            "cpu_limit_percent": 80
        }
        
        logger.info("🧪 Production Tester Oasis 2026 initialisé")
    
    async def test_health_endpoints(self) -> TestResult:
        """Test endpoints de santé"""
        test_name = "Health Endpoints"
        start_time = time.time()
        
        try:
            async with aiohttp.ClientSession() as session:
                endpoints = [
                    "/health",
                    "/health/detailed", 
                    "/api/memory/status",
                    "/api/autopilot/status",
                    "/api/event_bus/status"
                ]
                
                results = {}
                all_passed = True
                
                for endpoint in endpoints:
                    try:
                        async with session.get(
                            f"{self.base_url}{endpoint}",
                            timeout=self.config["timeout"]
                        ) as response:
                            
                            status_ok = response.status == 200
                            response_time = time.time() - start_time
                            fast_response = response_time < self.config["max_response_time"]
                            
                            results[endpoint] = {
                                "status": response.status,
                                "response_time": response_time,
                                "passed": status_ok and fast_response
                            }
                            
                            if not (status_ok and fast_response):
                                all_passed = False
                                
                    except Exception as e:
                        results[endpoint] = {
                            "error": str(e),
                            "passed": False
                        }
                        all_passed = False
                
                duration = time.time() - start_time
                
                return TestResult(
                    name=test_name,
                    passed=all_passed,
                    duration=duration,
                    details=results
                )
                
        except Exception as e:
            return TestResult(
                name=test_name,
                passed=False,
                duration=time.time() - start_time,
                details={},
                error=str(e)
            )
    
    async def test_memory_engine(self) -> TestResult:
        """Test Memory Engine"""
        test_name = "Memory Engine"
        start_time = time.time()
        
        try:
            async with aiohttp.ClientSession() as session:
                # Test apprentissage
                learn_data = {
                    "user_id": "test_user_production",
                    "action": "test_action",
                    "context": {"test": "production_validation"},
                    "success": True
                }
                
                async with session.post(
                    f"{self.base_url}/api/memory/learn",
                    json=learn_data,
                    timeout=self.config["timeout"]
                ) as response:
                    learn_ok = response.status == 200
                    learn_result = await response.json() if learn_ok else None
                
                # Test récupération
                async with session.get(
                    f"{self.base_url}/api/memory/user/test_user_production",
                    timeout=self.config["timeout"]
                ) as response:
                    get_ok = response.status == 200
                    memory_data = await response.json() if get_ok else None
                
                # Test suggestions
                suggest_data = {
                    "user_id": "test_user_production",
                    "context": {"action": "test_action"}
                }
                
                async with session.post(
                    f"{self.base_url}/api/memory/suggest",
                    json=suggest_data,
                    timeout=self.config["timeout"]
                ) as response:
                    suggest_ok = response.status == 200
                    suggestions = await response.json() if suggest_ok else None
                
                all_passed = learn_ok and get_ok and suggest_ok
                
                return TestResult(
                    name=test_name,
                    passed=all_passed,
                    duration=time.time() - start_time,
                    details={
                        "learn": {"passed": learn_ok, "result": learn_result},
                        "get": {"passed": get_ok, "data": memory_data},
                        "suggest": {"passed": suggest_ok, "suggestions": suggestions}
                    }
                )
                
        except Exception as e:
            return TestResult(
                name=test_name,
                passed=False,
                duration=time.time() - start_time,
                details={},
                error=str(e)
            )
    
    async def test_autopilot_agents(self) -> TestResult:
        """Test Autopilot V2 et agents"""
        test_name = "Autopilot V2 Agents"
        start_time = time.time()
        
        try:
            async with aiohttp.ClientSession() as session:
                # Test statut autopilot
                async with session.get(
                    f"{self.base_url}/api/autopilot/status",
                    timeout=self.config["timeout"]
                ) as response:
                    status_ok = response.status == 200
                    status_data = await response.json() if status_ok else None
                
                # Test liste agents
                async with session.get(
                    f"{self.base_url}/api/autopilot/agents",
                    timeout=self.config["timeout"]
                ) as response:
                    agents_ok = response.status == 200
                    agents_data = await response.json() if agents_ok else None
                
                # Test création tâche
                task_data = {
                    "type": "analysis",
                    "description": "Test production validation",
                    "data": {"test": True},
                    "priority": "normal"
                }
                
                async with session.post(
                    f"{self.base_url}/api/autopilot/task",
                    json=task_data,
                    timeout=self.config["timeout"]
                ) as response:
                    task_ok = response.status == 200
                    task_result = await response.json() if task_ok else None
                
                # Vérifier agents actifs
                agents_count = 0
                if agents_data and isinstance(agents_data, dict):
                    agents_count = len(agents_data.get("agents", []))
                
                agents_active = agents_count >= 13  # 13 agents minimum
                
                all_passed = status_ok and agents_ok and task_ok and agents_active
                
                return TestResult(
                    name=test_name,
                    passed=all_passed,
                    duration=time.time() - start_time,
                    details={
                        "status": {"passed": status_ok, "data": status_data},
                        "agents": {"passed": agents_ok, "count": agents_count},
                        "task": {"passed": task_ok, "result": task_result},
                        "agents_active": agents_active
                    }
                )
                
        except Exception as e:
            return TestResult(
                name=test_name,
                passed=False,
                duration=time.time() - start_time,
                details={},
                error=str(e)
            )
    
    async def test_event_bus(self) -> TestResult:
        """Test Event Bus"""
        test_name = "Event Bus"
        start_time = time.time()
        
        try:
            async with aiohttp.ClientSession() as session:
                # Test statut event bus
                async with session.get(
                    f"{self.base_url}/api/event_bus/status",
                    timeout=self.config["timeout"]
                ) as response:
                    status_ok = response.status == 200
                    status_data = await response.json() if status_ok else None
                
                # Test émission événement
                event_data = {
                    "type": "test_production",
                    "source": "production_tester",
                    "data": {"test": True, "timestamp": time.time()}
                }
                
                async with session.post(
                    f"{self.base_url}/api/event_bus/emit",
                    json=event_data,
                    timeout=self.config["timeout"]
                ) as response:
                    emit_ok = response.status == 200
                    emit_result = await response.json() if emit_ok else None
                
                # Test récupération événements récents
                async with session.get(
                    f"{self.base_url}/api/event_bus/recent",
                    timeout=self.config["timeout"]
                ) as response:
                    recent_ok = response.status == 200
                    recent_events = await response.json() if recent_ok else None
                
                all_passed = status_ok and emit_ok and recent_ok
                
                return TestResult(
                    name=test_name,
                    passed=all_passed,
                    duration=time.time() - start_time,
                    details={
                        "status": {"passed": status_ok, "data": status_data},
                        "emit": {"passed": emit_ok, "result": emit_result},
                        "recent": {"passed": recent_ok, "events": recent_events}
                    }
                )
                
        except Exception as e:
            return TestResult(
                name=test_name,
                passed=False,
                duration=time.time() - start_time,
                details={},
                error=str(e)
            )
    
    async def test_stress_load(self) -> TestResult:
        """Test de charge/stress"""
        test_name = "Stress Load Test"
        start_time = time.time()
        
        try:
            # Métriques avant test
            initial_metrics = self.get_system_metrics()
            
            async with aiohttp.ClientSession() as session:
                # Requêtes concurrentes
                tasks = []
                
                for i in range(self.config["concurrent_requests"]):
                    # Différents endpoints pour stress varié
                    endpoints = [
                        "/health",
                        "/api/memory/status",
                        "/api/autopilot/status",
                        "/api/event_bus/status"
                    ]
                    
                    for endpoint in endpoints:
                        task = self.stress_request(session, endpoint, i)
                        tasks.append(task)
                
                # Exécuter tests de stress
                stress_results = await asyncio.gather(*tasks, return_exceptions=True)
                
                # Analyser résultats
                successful_requests = 0
                failed_requests = 0
                total_response_time = 0
                
                for result in stress_results:
                    if isinstance(result, Exception):
                        failed_requests += 1
                    elif result:
                        successful_requests += 1
                        total_response_time += result.get("response_time", 0)
                
                # Métriques après test
                final_metrics = self.get_system_metrics()
                
                # Calculs performance
                success_rate = successful_requests / len(tasks) if tasks else 0
                avg_response_time = total_response_time / successful_requests if successful_requests else 0
                
                # Critères de réussite
                performance_ok = success_rate >= 0.95  # 95% succès minimum
                response_time_ok = avg_response_time < self.config["max_response_time"]
                memory_ok = final_metrics.memory_used_mb < self.config["memory_limit_mb"]
                cpu_ok = final_metrics.cpu_percent < self.config["cpu_limit_percent"]
                
                all_passed = performance_ok and response_time_ok and memory_ok and cpu_ok
                
                return TestResult(
                    name=test_name,
                    passed=all_passed,
                    duration=time.time() - start_time,
                    details={
                        "requests": {
                            "total": len(tasks),
                            "successful": successful_requests,
                            "failed": failed_requests,
                            "success_rate": success_rate
                        },
                        "performance": {
                            "avg_response_time": avg_response_time,
                            "performance_ok": performance_ok,
                            "response_time_ok": response_time_ok
                        },
                        "system": {
                            "initial": initial_metrics.__dict__,
                            "final": final_metrics.__dict__,
                            "memory_ok": memory_ok,
                            "cpu_ok": cpu_ok
                        }
                    }
                )
                
        except Exception as e:
            return TestResult(
                name=test_name,
                passed=False,
                duration=time.time() - start_time,
                details={},
                error=str(e)
            )
    
    async def stress_request(self, session: aiohttp.ClientSession, endpoint: str, request_id: int) -> Optional[Dict[str, Any]]:
        """Requête de stress individuelle"""
        try:
            start_time = time.time()
            
            async with session.get(
                f"{self.base_url}{endpoint}",
                timeout=self.config["timeout"]
            ) as response:
                
                response_time = time.time() - start_time
                
                return {
                    "request_id": request_id,
                    "endpoint": endpoint,
                    "status": response.status,
                    "response_time": response_time,
                    "success": response.status == 200
                }
                
        except Exception:
            return None
    
    def get_system_metrics(self) -> SystemMetrics:
        """Récupérer métriques système"""
        memory = psutil.virtual_memory()
        
        metrics = SystemMetrics(
            cpu_percent=psutil.cpu_percent(interval=1),
            memory_percent=memory.percent,
            memory_used_mb=memory.used / 1024 / 1024,
            disk_percent=psutil.disk_usage('/').percent
        )
        
        # Load average sur Linux/Mac
        try:
            metrics.load_avg = list(psutil.getloadavg())
        except AttributeError:
            metrics.load_avg = None
        
        return metrics
    
    async def test_security_basics(self) -> TestResult:
        """Tests sécurité de base"""
        test_name = "Security Basics"
        start_time = time.time()
        
        try:
            async with aiohttp.ClientSession() as session:
                security_tests = {}
                
                # Test CORS headers
                async with session.options(
                    f"{self.base_url}/health",
                    timeout=self.config["timeout"]
                ) as response:
                    cors_headers = {
                        "access-control-allow-origin": "Access-Control-Allow-Origin" in response.headers,
                        "access-control-allow-methods": "Access-Control-Allow-Methods" in response.headers
                    }
                    security_tests["cors"] = cors_headers
                
                # Test injection SQL basique (safe test)
                malicious_payload = "'; DROP TABLE users; --"
                
                async with session.get(
                    f"{self.base_url}/api/memory/user/{malicious_payload}",
                    timeout=self.config["timeout"]
                ) as response:
                    # Doit retourner erreur propre, pas 500
                    sql_injection_safe = response.status in [400, 404, 422]
                    security_tests["sql_injection_protection"] = sql_injection_safe
                
                # Test headers sécurité
                async with session.get(
                    f"{self.base_url}/health",
                    timeout=self.config["timeout"]
                ) as response:
                    security_headers = {
                        "x-content-type-options": "X-Content-Type-Options" in response.headers,
                        "x-frame-options": "X-Frame-Options" in response.headers
                    }
                    security_tests["security_headers"] = security_headers
                
                # Test rate limiting (si configuré)
                rate_limit_test = True
                try:
                    # 50 requêtes rapides
                    for _ in range(50):
                        async with session.get(f"{self.base_url}/health") as resp:
                            if resp.status == 429:  # Too Many Requests
                                rate_limit_test = True
                                break
                except Exception:
                    rate_limit_test = False
                
                security_tests["rate_limiting"] = rate_limit_test
                
                # Évaluation globale sécurité
                security_score = sum([
                    any(cors_headers.values()),
                    sql_injection_safe,
                    any(security_headers.values()),
                    # rate_limit_test  # Optionnel pour ce test
                ])
                
                security_passed = security_score >= 2  # Au moins 2/3 critères
                
                return TestResult(
                    name=test_name,
                    passed=security_passed,
                    duration=time.time() - start_time,
                    details={
                        "tests": security_tests,
                        "score": f"{security_score}/3",
                        "passed": security_passed
                    }
                )
                
        except Exception as e:
            return TestResult(
                name=test_name,
                passed=False,
                duration=time.time() - start_time,
                details={},
                error=str(e)
            )
    
    async def test_data_persistence(self) -> TestResult:
        """Test persistance des données"""
        test_name = "Data Persistence"
        start_time = time.time()
        
        try:
            async with aiohttp.ClientSession() as session:
                # Créer données test
                test_data = {
                    "user_id": f"persist_test_{int(time.time())}",
                    "action": "persistence_test",
                    "context": {"test": "data_persistence"},
                    "success": True
                }
                
                # Sauvegarder
                async with session.post(
                    f"{self.base_url}/api/memory/learn",
                    json=test_data,
                    timeout=self.config["timeout"]
                ) as response:
                    save_ok = response.status == 200
                    save_result = await response.json() if save_ok else None
                
                # Attendre un peu
                await asyncio.sleep(2)
                
                # Récupérer
                async with session.get(
                    f"{self.base_url}/api/memory/user/{test_data['user_id']}",
                    timeout=self.config["timeout"]
                ) as response:
                    load_ok = response.status == 200
                    loaded_data = await response.json() if load_ok else None
                
                # Vérifier consistance
                data_consistent = False
                if loaded_data and isinstance(loaded_data, dict):
                    # Vérifier que les données sauvegardées sont présentes
                    data_consistent = any(
                        entry.get("action") == "persistence_test" 
                        for entry in loaded_data.get("memories", [])
                        if isinstance(entry, dict)
                    )
                
                all_passed = save_ok and load_ok and data_consistent
                
                return TestResult(
                    name=test_name,
                    passed=all_passed,
                    duration=time.time() - start_time,
                    details={
                        "save": {"passed": save_ok, "result": save_result},
                        "load": {"passed": load_ok, "data": loaded_data},
                        "consistency": data_consistent
                    }
                )
                
        except Exception as e:
            return TestResult(
                name=test_name,
                passed=False,
                duration=time.time() - start_time,
                details={},
                error=str(e)
            )
    
    async def run_all_tests(self) -> Dict[str, Any]:
        """Exécuter tous les tests"""
        logger.info("🚀 DÉBUT TESTS PRODUCTION OASIS 2026")
        print("=" * 60)
        
        # Tests à exécuter
        tests = [
            ("Health Endpoints", self.test_health_endpoints),
            ("Memory Engine", self.test_memory_engine),
            ("Autopilot V2 Agents", self.test_autopilot_agents),
            ("Event Bus", self.test_event_bus),
            ("Data Persistence", self.test_data_persistence),
            ("Security Basics", self.test_security_basics),
            ("Stress Load Test", self.test_stress_load),
        ]
        
        # Exécuter tests
        for test_name, test_func in tests:
            logger.info(f"🧪 Test: {test_name}")
            result = await test_func()
            self.results.append(result)
            
            status = "✅ PASS" if result.passed else "❌ FAIL"
            logger.info(f"{status} {test_name} ({result.duration:.2f}s)")
            
            if result.error:
                logger.error(f"   Erreur: {result.error}")
        
        # Statistiques finales
        total_tests = len(self.results)
        passed_tests = sum(1 for r in self.results if r.passed)
        failed_tests = total_tests - passed_tests
        success_rate = (passed_tests / total_tests) * 100 if total_tests > 0 else 0
        
        total_duration = (datetime.now() - self.start_time).total_seconds()
        
        # Métriques système finales
        final_metrics = self.get_system_metrics()
        
        # Rapport final
        report = {
            "summary": {
                "total_tests": total_tests,
                "passed": passed_tests,
                "failed": failed_tests,
                "success_rate": success_rate,
                "duration": total_duration,
                "production_ready": passed_tests >= 6  # Au moins 6/7 tests passent
            },
            "system_metrics": final_metrics.__dict__,
            "test_results": [
                {
                    "name": r.name,
                    "passed": r.passed,
                    "duration": r.duration,
                    "error": r.error
                }
                for r in self.results
            ],
            "detailed_results": [r.__dict__ for r in self.results]
        }
        
        # Affichage résultats
        print("=" * 60)
        print("📊 RAPPORT TESTS PRODUCTION OASIS 2026")
        print("=" * 60)
        print(f"✅ Tests passés: {passed_tests}/{total_tests}")
        print(f"❌ Tests échoués: {failed_tests}")
        print(f"📈 Taux de réussite: {success_rate:.1f}%")
        print(f"⏱️ Durée totale: {total_duration:.1f}s")
        print(f"🖥️ CPU: {final_metrics.cpu_percent:.1f}%")
        print(f"💾 RAM: {final_metrics.memory_percent:.1f}% ({final_metrics.memory_used_mb:.0f}MB)")
        print("=" * 60)
        
        if report["summary"]["production_ready"]:
            print("🎉 OASIS 2026 PRÊT POUR PRODUCTION!")
        else:
            print("⚠️ CORRECTIONS REQUISES AVANT PRODUCTION")
        
        print("=" * 60)
        
        return report
    
    async def save_report(self, report: Dict[str, Any]):
        """Sauvegarder rapport de tests"""
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        report_file = Path(f"production_test_report_{timestamp}.json")
        
        async with aiofiles.open(report_file, 'w', encoding='utf-8') as f:
            await f.write(json.dumps(report, indent=2, ensure_ascii=False, default=str))
        
        logger.info(f"📄 Rapport sauvegardé: {report_file}")

async def main():
    """Fonction principale"""
    print("🧪 TESTS PRODUCTION OASIS 2026")
    print("=" * 40)
    
    # Vérifier que le service tourne
    try:
        import aiohttp
        async with aiohttp.ClientSession() as session:
            async with session.get("http://localhost:8085/health", timeout=5) as response:
                if response.status != 200:
                    print("❌ Service Oasis non accessible sur localhost:8085")
                    print("   Lancez d'abord: python ai_service/app_stable_2026.py")
                    return False
    except Exception as e:
        print(f"❌ Erreur connexion service: {e}")
        print("   Lancez d'abord: python ai_service/app_stable_2026.py")
        return False
    
    # Exécuter tests
    tester = ProductionTester()
    report = await tester.run_all_tests()
    await tester.save_report(report)
    
    return report["summary"]["production_ready"]

if __name__ == "__main__":
    success = asyncio.run(main())
    exit_code = 0 if success else 1
    sys.exit(exit_code)