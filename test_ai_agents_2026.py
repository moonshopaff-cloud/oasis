#!/usr/bin/env python3
"""
OASIS 2026 - TEST COMPLET DES 13 AGENTS IA
Validation approfondie du service IA et de tous les agents
"""

import asyncio
import aiohttp
import json
import time
from datetime import datetime
from typing import Dict, List, Any
import logging

# Configuration
AI_SERVICE_URL = "http://localhost:8085"

logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

class AIAgentTester:
    """Testeur spécialisé pour les 13 agents IA OASIS 2026"""
    
    def __init__(self):
        self.session = None
        self.ai_test_results = {
            "start_time": datetime.now().isoformat(),
            "agents_tested": 0,
            "agents_operational": 0,
            "agents_failed": 0,
            "detailed_results": {},
            "performance_metrics": {}
        }
        
        # Configuration des 13 agents IA
        self.ai_agents_config = {
            "core_agents": {
                "local_llm": {
                    "endpoint": "/api/llm/completion",
                    "test_payload": {"prompt": "Hello, test query", "max_tokens": 50},
                    "critical": True
                },
                "rag_agent": {
                    "endpoint": "/api/rag/search",
                    "test_payload": {"query": "OASIS modules", "limit": 5},
                    "critical": True
                },
                "watchdog": {
                    "endpoint": "/api/watchdog/status",
                    "test_payload": {},
                    "critical": True
                }
            },
            "business_agents": {
                "content_agent": {
                    "endpoint": "/api/agents/content/generate",
                    "test_payload": {"type": "marketing", "topic": "product launch"},
                    "critical": False
                },
                "analytics_agent": {
                    "endpoint": "/api/agents/analytics/analyze",
                    "test_payload": {"data_type": "sales", "period": "month"},
                    "critical": False
                },
                "legal_agent": {
                    "endpoint": "/api/agents/legal/review",
                    "test_payload": {"document_type": "contract", "content": "test contract"},
                    "critical": False
                },
                "hr_agent": {
                    "endpoint": "/api/agents/hr/assist",
                    "test_payload": {"task": "recruitment", "query": "candidate evaluation"},
                    "critical": False
                },
                "marketing_agent": {
                    "endpoint": "/api/agents/marketing/campaign",
                    "test_payload": {"goal": "lead_generation", "budget": 1000},
                    "critical": False
                },
                "project_agent": {
                    "endpoint": "/api/agents/project/plan",
                    "test_payload": {"project_type": "software", "duration": "3_months"},
                    "critical": False
                },
                "commerce_agent": {
                    "endpoint": "/api/agents/commerce/optimize",
                    "test_payload": {"metric": "conversion_rate", "channel": "web"},
                    "critical": False
                }
            },
            "advanced_agents": {
                "bi_agent": {
                    "endpoint": "/api/agents/bi/insights",
                    "test_payload": {"dataset": "sales_data", "analysis_type": "trends"},
                    "critical": False
                },
                "collaboration_agent": {
                    "endpoint": "/api/agents/collaboration/suggest",
                    "test_payload": {"team_size": 5, "project_type": "development"},
                    "critical": False
                },
                "autopilot_v2": {
                    "endpoint": "/api/autopilot/orchestrate",
                    "test_payload": {"task": "daily_optimization", "scope": "full"},
                    "critical": True
                }
            }
        }

    async def setup_session(self):
        """Initialiser la session HTTP pour tests IA"""
        connector = aiohttp.TCPConnector(limit=50, limit_per_host=20)
        timeout = aiohttp.ClientTimeout(total=60)  # Plus long pour IA
        self.session = aiohttp.ClientSession(connector=connector, timeout=timeout)

    async def cleanup_session(self):
        """Nettoyer la session HTTP"""
        if self.session:
            await self.session.close()

    async def test_ai_service_health(self) -> Dict[str, Any]:
        """Tester la santé générale du service IA"""
        health_endpoints = [
            "/api/health",
            "/api/status", 
            "/api/agents/status",
            "/api/system/info"
        ]
        
        health_results = {}
        
        for endpoint in health_endpoints:
            url = f"{AI_SERVICE_URL}{endpoint}"
            try:
                start_time = time.time()
                async with self.session.get(url) as response:
                    response_time = (time.time() - start_time) * 1000
                    
                    result = {
                        "status_code": response.status,
                        "response_time_ms": round(response_time, 2),
                        "operational": response.status == 200
                    }
                    
                    if response.status == 200:
                        try:
                            content = await response.json()
                            result["content"] = content
                        except:
                            result["content"] = await response.text()
                    
                    health_results[endpoint] = result
                    
            except Exception as e:
                health_results[endpoint] = {
                    "status": "error",
                    "error": str(e),
                    "operational": False
                }
        
        return health_results

    async def test_individual_agent(self, category: str, agent_name: str, config: Dict[str, Any]) -> Dict[str, Any]:
        """Tester un agent IA individuellement"""
        url = f"{AI_SERVICE_URL}{config['endpoint']}"
        
        try:
            start_time = time.time()
            
            # Test avec payload si fourni
            if config.get("test_payload"):
                async with self.session.post(url, json=config["test_payload"]) as response:
                    response_time = (time.time() - start_time) * 1000
                    
                    result = {
                        "agent": f"{category}_{agent_name}",
                        "endpoint": config["endpoint"],
                        "method": "POST",
                        "status_code": response.status,
                        "response_time_ms": round(response_time, 2),
                        "critical": config.get("critical", False),
                        "operational": response.status in [200, 201, 202],
                        "timestamp": datetime.now().isoformat()
                    }
                    
                    # Analyser la réponse
                    if response.status in [200, 201, 202]:
                        try:
                            content = await response.json()
                            result["response_type"] = "json"
                            result["has_content"] = bool(content)
                            result["response_keys"] = list(content.keys()) if isinstance(content, dict) else []
                        except:
                            content = await response.text()
                            result["response_type"] = "text"
                            result["has_content"] = len(content) > 0
                            result["content_length"] = len(content)
                    
            else:
                # Test GET simple
                async with self.session.get(url) as response:
                    response_time = (time.time() - start_time) * 1000
                    
                    result = {
                        "agent": f"{category}_{agent_name}",
                        "endpoint": config["endpoint"],
                        "method": "GET",
                        "status_code": response.status,
                        "response_time_ms": round(response_time, 2),
                        "critical": config.get("critical", False),
                        "operational": response.status == 200,
                        "timestamp": datetime.now().isoformat()
                    }
            
            return result
            
        except Exception as e:
            return {
                "agent": f"{category}_{agent_name}",
                "endpoint": config["endpoint"],
                "status": "connection_error",
                "error": str(e),
                "critical": config.get("critical", False),
                "operational": False,
                "timestamp": datetime.now().isoformat()
            }

    async def test_ai_performance(self) -> Dict[str, Any]:
        """Tester les performances du service IA"""
        performance_tests = []
        
        # Test de charge basique
        test_endpoint = f"{AI_SERVICE_URL}/api/health"
        concurrent_requests = 10
        
        start_time = time.time()
        tasks = [self.session.get(test_endpoint) for _ in range(concurrent_requests)]
        
        try:
            responses = await asyncio.gather(*tasks, return_exceptions=True)
            total_time = time.time() - start_time
            
            successful_responses = [r for r in responses if not isinstance(r, Exception)]
            failed_responses = [r for r in responses if isinstance(r, Exception)]
            
            return {
                "concurrent_requests": concurrent_requests,
                "total_time_seconds": round(total_time, 2),
                "successful_requests": len(successful_responses),
                "failed_requests": len(failed_responses),
                "average_response_time": round(total_time / concurrent_requests, 3),
                "requests_per_second": round(concurrent_requests / total_time, 2)
            }
            
        except Exception as e:
            return {
                "performance_test": "failed",
                "error": str(e)
            }

    async def run_comprehensive_ai_test(self) -> Dict[str, Any]:
        """Lancer les tests complets des agents IA"""
        logger.info("🤖 Démarrage des tests complets des agents IA OASIS 2026")
        
        await self.setup_session()
        
        try:
            # 1. Test de santé générale du service IA
            logger.info("🏥 Test de santé du service IA...")
            health_results = await self.test_ai_service_health()
            self.ai_test_results["service_health"] = health_results
            
            # 2. Test de tous les agents individuellement
            logger.info("🔬 Test des 13 agents IA...")
            agent_tasks = []
            
            for category, agents in self.ai_agents_config.items():
                for agent_name, config in agents.items():
                    task = self.test_individual_agent(category, agent_name, config)
                    agent_tasks.append(task)
            
            agent_results = await asyncio.gather(*agent_tasks, return_exceptions=True)
            
            # Traitement des résultats agents
            agents_by_category = {}
            for result in agent_results:
                if isinstance(result, dict):
                    category = result["agent"].split("_")[0]
                    if category not in agents_by_category:
                        agents_by_category[category] = {}
                    agents_by_category[category][result["agent"]] = result
                    
                    self.ai_test_results["agents_tested"] += 1
                    if result.get("operational", False):
                        self.ai_test_results["agents_operational"] += 1
                    else:
                        self.ai_test_results["agents_failed"] += 1
            
            self.ai_test_results["detailed_results"] = agents_by_category
            
            # 3. Test de performance
            logger.info("⚡ Test de performance du service IA...")
            performance_results = await self.ai_performance()
            self.ai_test_results["performance_metrics"] = performance_results
            
            # 4. Génération du résumé
            self.ai_test_results["end_time"] = datetime.now().isoformat()
            self.ai_test_results["duration_seconds"] = (
                datetime.fromisoformat(self.ai_test_results["end_time"]) - 
                datetime.fromisoformat(self.ai_test_results["start_time"])
            ).total_seconds()
            
            # Calcul des statistiques IA
            total_agents = self.ai_test_results["agents_tested"]
            operational_agents = self.ai_test_results["agents_operational"]
            ai_success_rate = (operational_agents / total_agents * 100) if total_agents > 0 else 0
            
            self.ai_test_results["ai_summary"] = {
                "success_rate": round(ai_success_rate, 1),
                "critical_agents_status": self._check_critical_agents(),
                "recommendation": self._generate_ai_recommendation(ai_success_rate)
            }
            
            return self.ai_test_results
            
        finally:
            await self.cleanup_session()

    def _check_critical_agents(self) -> Dict[str, Any]:
        """Vérifier l'état des agents critiques"""
        critical_status = {"total": 0, "operational": 0, "failed": []}
        
        for category_results in self.ai_test_results["detailed_results"].values():
            for agent_name, result in category_results.items():
                if result.get("critical", False):
                    critical_status["total"] += 1
                    if result.get("operational", False):
                        critical_status["operational"] += 1
                    else:
                        critical_status["failed"].append(agent_name)
        
        return critical_status

    def _generate_ai_recommendation(self, success_rate: float) -> str:
        """Générer une recommandation pour les agents IA"""
        if success_rate >= 90:
            return "🟢 EXCELLENT - Tous les agents IA sont opérationnels"
        elif success_rate >= 75:
            return "🟡 BON - Agents IA majoritairement fonctionnels"
        elif success_rate >= 50:
            return "🟠 MOYEN - Agents IA partiellement opérationnels"
        else:
            return "🔴 CRITIQUE - Service IA nécessite intervention"

    def save_ai_report(self, filename: str = None):
        """Sauvegarder le rapport de test IA"""
        if filename is None:
            timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            filename = f"oasis_2026_ai_test_report_{timestamp}.json"
        
        with open(filename, 'w', encoding='utf-8') as f:
            json.dump(self.ai_test_results, f, indent=2, ensure_ascii=False)
        
        logger.info(f"🤖 Rapport IA sauvegardé : {filename}")
        return filename

async def main():
    """Fonction principale pour tests IA"""
    print("=" * 80)
    print("🤖 OASIS 2026 - TEST COMPLET DES 13 AGENTS IA")
    print("=" * 80)
    
    ai_tester = AIAgentTester()
    
    try:
        # Lancer les tests IA complets
        results = await ai_tester.run_comprehensive_ai_test()
        
        # Afficher le résumé IA
        print("\n" + "=" * 80)
        print("🤖 RÉSUMÉ DES TESTS IA")
        print("=" * 80)
        
        summary = results["ai_summary"]
        print(f"🔬 Agents testés: {results['agents_tested']}")
        print(f"✅ Agents opérationnels: {results['agents_operational']}")
        print(f"❌ Agents échoués: {results['agents_failed']}")
        print(f"📈 Taux de réussite IA: {summary['success_rate']}%")
        print(f"🎯 Recommandation: {summary['recommendation']}")
        
        # Agents critiques
        critical = summary['critical_agents_status']
        print(f"\n🔥 AGENTS CRITIQUES:")
        print(f"   ✅ Opérationnels: {critical['operational']}/{critical['total']}")
        if critical['failed']:
            print(f"   ❌ Échoués: {', '.join(critical['failed'])}")
        
        # Performance
        perf = results.get("performance_metrics", {})
        if perf:
            print(f"\n⚡ PERFORMANCE:")
            print(f"   🚀 Requêtes/seconde: {perf.get('requests_per_second', 'N/A')}")
            print(f"   ⏱️ Temps moyen: {perf.get('average_response_time', 'N/A')}s")
        
        # Sauvegarder le rapport IA
        report_file = ai_tester.save_ai_report()
        
        print(f"\n📄 Rapport IA détaillé: {report_file}")
        print("=" * 80)
        
        return results
        
    except Exception as e:
        logger.error(f"Erreur lors des tests IA: {e}")
        return None

if __name__ == "__main__":
    asyncio.run(main())