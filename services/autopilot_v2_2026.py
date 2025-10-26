#!/usr/bin/env python3
"""
OASIS AUTOPILOT V2 - ORCHESTRATEUR IA MULTI-AGENTS
==================================================
Orchestration intelligente de 13 agents IA métier
Gestion de priorités, planification automatique, monitoring continu
"""

import asyncio
import json
import uuid
from datetime import datetime, timedelta
from typing import Dict, List, Any, Optional, Callable
from dataclasses import dataclass, asdict
from enum import Enum
import logging
from pathlib import Path

logger = logging.getLogger("oasis_autopilot_v2")

class AgentType(Enum):
    """Types d'agents IA Oasis 2026"""
    BUSINESS_ANALYZER = "business_analyzer"     # Analyse business
    FINANCE_MANAGER = "finance_manager"         # Gestion financière
    SALES_OPTIMIZER = "sales_optimizer"        # Optimisation ventes
    INVENTORY_CONTROLLER = "inventory_controller" # Contrôle stock
    HR_ASSISTANT = "hr_assistant"              # Assistant RH
    MARKETING_STRATEGIST = "marketing_strategist" # Stratégie marketing
    CUSTOMER_SUCCESS = "customer_success"      # Succès client
    SECURITY_GUARDIAN = "security_guardian"    # Sécurité & compliance
    WORKFLOW_ORCHESTRATOR = "workflow_orchestrator" # Orchestration workflow
    KNOWLEDGE_CURATOR = "knowledge_curator"    # Curation connaissance
    PREDICTIVE_ANALYST = "predictive_analyst"  # Analyse prédictive
    QUALITY_CONTROLLER = "quality_controller"  # Contrôle qualité
    INNOVATION_SCOUT = "innovation_scout"      # Veille innovation

class TaskPriority(Enum):
    """Priorités des tâches"""
    LOW = 1
    NORMAL = 3
    HIGH = 5
    URGENT = 8
    CRITICAL = 10

class TaskStatus(Enum):
    """États des tâches"""
    PENDING = "pending"
    ASSIGNED = "assigned"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    FAILED = "failed"
    CANCELLED = "cancelled"

@dataclass
class AutopilotTask:
    """Tâche pour Autopilot"""
    id: str
    title: str
    description: str
    agent_type: AgentType
    priority: TaskPriority
    status: TaskStatus
    input_data: Dict[str, Any]
    output_data: Optional[Dict[str, Any]]
    created_at: datetime
    scheduled_at: Optional[datetime]
    started_at: Optional[datetime]
    completed_at: Optional[datetime]
    estimated_duration: Optional[int]  # en secondes
    actual_duration: Optional[int]
    retry_count: int = 0
    max_retries: int = 3
    dependencies: List[str] = None  # IDs des tâches dépendantes
    metadata: Dict[str, Any] = None
    
    def __post_init__(self):
        if self.dependencies is None:
            self.dependencies = []
        if self.metadata is None:
            self.metadata = {}

class OasisAgent:
    """Agent IA spécialisé Oasis"""
    
    def __init__(self, agent_type: AgentType, name: str, description: str):
        self.agent_type = agent_type
        self.name = name
        self.description = description
        self.is_available = True
        self.current_task: Optional[AutopilotTask] = None
        self.completed_tasks = 0
        self.failed_tasks = 0
        self.avg_duration = 0.0
        self.specializations = []
        self.capabilities = {}
        
    async def execute_task(self, task: AutopilotTask) -> Dict[str, Any]:
        """Exécuter une tâche"""
        self.is_available = False
        self.current_task = task
        task.status = TaskStatus.IN_PROGRESS
        task.started_at = datetime.now()
        
        try:
            logger.info(f"Agent {self.name} démarre tâche: {task.title}")
            
            # Simulation d'exécution basée sur le type d'agent
            result = await self._process_task(task)
            
            task.status = TaskStatus.COMPLETED
            task.completed_at = datetime.now()
            task.actual_duration = int((task.completed_at - task.started_at).total_seconds())
            task.output_data = result
            
            self.completed_tasks += 1
            self._update_avg_duration(task.actual_duration)
            
            logger.info(f"Agent {self.name} a terminé: {task.title}")
            return result
            
        except Exception as e:
            task.status = TaskStatus.FAILED
            task.output_data = {"error": str(e)}
            self.failed_tasks += 1
            logger.error(f"Agent {self.name} échec tâche {task.title}: {e}")
            raise
        finally:
            self.is_available = True
            self.current_task = None
    
    async def _process_task(self, task: AutopilotTask) -> Dict[str, Any]:
        """Traitement spécialisé selon le type d'agent"""
        
        if self.agent_type == AgentType.BUSINESS_ANALYZER:
            return await self._analyze_business_metrics(task.input_data)
        elif self.agent_type == AgentType.FINANCE_MANAGER:
            return await self._manage_finances(task.input_data)
        elif self.agent_type == AgentType.SALES_OPTIMIZER:
            return await self._optimize_sales(task.input_data)
        elif self.agent_type == AgentType.INVENTORY_CONTROLLER:
            return await self._control_inventory(task.input_data)
        elif self.agent_type == AgentType.HR_ASSISTANT:
            return await self._assist_hr(task.input_data)
        elif self.agent_type == AgentType.MARKETING_STRATEGIST:
            return await self._strategize_marketing(task.input_data)
        elif self.agent_type == AgentType.CUSTOMER_SUCCESS:
            return await self._ensure_customer_success(task.input_data)
        elif self.agent_type == AgentType.SECURITY_GUARDIAN:
            return await self._guard_security(task.input_data)
        elif self.agent_type == AgentType.WORKFLOW_ORCHESTRATOR:
            return await self._orchestrate_workflow(task.input_data)
        elif self.agent_type == AgentType.KNOWLEDGE_CURATOR:
            return await self._curate_knowledge(task.input_data)
        elif self.agent_type == AgentType.PREDICTIVE_ANALYST:
            return await self._analyze_predictions(task.input_data)
        elif self.agent_type == AgentType.QUALITY_CONTROLLER:
            return await self._control_quality(task.input_data)
        elif self.agent_type == AgentType.INNOVATION_SCOUT:
            return await self._scout_innovation(task.input_data)
        else:
            # Traitement générique
            await asyncio.sleep(2)  # Simulation traitement
            return {"status": "completed", "agent": self.name, "data": task.input_data}
    
    # Implémentations spécialisées des agents
    async def _analyze_business_metrics(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Business Analyzer - Analyse métriques business"""
        await asyncio.sleep(3)  # Simulation analyse
        return {
            "analysis": "Croissance CA +15% ce mois, marge stable",
            "kpis": {
                "revenue_growth": 0.15,
                "profit_margin": 0.22,
                "customer_satisfaction": 0.87
            },
            "recommendations": [
                "Optimiser campagne marketing segment B2B",
                "Réduire coûts logistique -5%"
            ],
            "alerts": []
        }
    
    async def _manage_finances(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Finance Manager - Gestion financière"""
        await asyncio.sleep(2.5)
        return {
            "cash_flow": {"current": 125000, "projected": 135000},
            "budget_status": "Dans les objectifs",
            "payment_alerts": ["Facture CLIENT-001 échue dans 3 jours"],
            "recommendations": [
                "Négocier délais paiement fournisseur A",
                "Optimiser trésorerie avec placement court terme"
            ]
        }
    
    async def _optimize_sales(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Sales Optimizer - Optimisation ventes"""
        await asyncio.sleep(4)
        return {
            "opportunities": [
                {"client": "Prospect ABC", "value": 15000, "probability": 0.75},
                {"client": "Prospect XYZ", "value": 8500, "probability": 0.60}
            ],
            "pipeline_health": "Excellente",
            "cross_sell_suggestions": [
                {"product": "Service Premium", "target_clients": ["CLIENT-001", "CLIENT-002"]}
            ],
            "pricing_optimization": "Augmenter prix produit A de 8%"
        }
    
    async def _control_inventory(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Inventory Controller - Contrôle stock"""
        await asyncio.sleep(2)
        return {
            "stock_alerts": [
                {"product": "MacBook Pro M3", "current": 2, "min": 5, "action": "Réapprovisionner"},
                {"product": "iPhone 15", "current": 15, "trend": "Baisse rapide"}
            ],
            "purchase_suggestions": [
                {"supplier": "Apple", "products": ["MacBook Pro M3"], "quantity": 10}
            ],
            "waste_prevention": "Produit B expire dans 30 jours - Promotion suggérée"
        }
    
    async def _assist_hr(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """HR Assistant - Assistant RH"""
        await asyncio.sleep(3)
        return {
            "recruitment_status": "3 postes ouverts, 12 candidatures",
            "employee_alerts": [
                {"employee": "Jean Dupont", "issue": "Congés non pris depuis 6 mois"},
                {"employee": "Marie Martin", "achievement": "Objectifs dépassés +20%"}
            ],
            "training_suggestions": [
                {"department": "Ventes", "training": "Négociation avancée"}
            ],
            "compliance_check": "RH conforme RGPD"
        }
    
    async def _strategize_marketing(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Marketing Strategist - Stratégie marketing"""
        await asyncio.sleep(3.5)
        return {
            "campaign_performance": {
                "email": {"open_rate": 0.24, "click_rate": 0.045},
                "social": {"engagement": 0.067, "reach": 15000}
            },
            "content_suggestions": [
                "Article blog: 'Tendances SaaS 2026'",
                "Webinar: 'IA dans les PME'"
            ],
            "budget_optimization": "Réallouer 20% budget print vers digital",
            "target_segments": ["PME tech", "Startups fintech"]
        }
    
    async def _ensure_customer_success(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Customer Success - Succès client"""
        await asyncio.sleep(2)
        return {
            "client_health": [
                {"client": "CLIENT-001", "score": 8.5, "status": "Healthy"},
                {"client": "CLIENT-002", "score": 6.2, "status": "At Risk", "action": "Appel commercial"}
            ],
            "churn_prediction": "Risque churn CLIENT-003 dans 30 jours",
            "upsell_opportunities": [
                {"client": "CLIENT-001", "product": "Module IA", "probability": 0.8}
            ],
            "satisfaction_trends": "Moyenne: 8.7/10 (+0.3 vs mois dernier)"
        }
    
    async def _guard_security(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Security Guardian - Sécurité & compliance"""
        await asyncio.sleep(1.5)
        return {
            "security_score": 9.2,
            "vulnerabilities": [],
            "compliance_status": "100% conforme RGPD",
            "access_audit": "3 comptes inactifs à désactiver",
            "backup_status": "Dernière sauvegarde: OK - 2h ago",
            "recommendations": [
                "Mise à jour SSL certificats dans 45 jours",
                "Formation sécurité équipe marketing"
            ]
        }
    
    async def _orchestrate_workflow(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Workflow Orchestrator - Orchestration workflow"""
        await asyncio.sleep(2.5)
        return {
            "active_workflows": 12,
            "completion_rate": 0.94,
            "bottlenecks": ["Validation manager étape 3"],
            "optimization_suggestions": [
                "Automatiser étape validation simple",
                "Paralléliser tâches indépendantes"
            ],
            "performance": "Temps moyen traitement: -15% vs mois dernier"
        }
    
    async def _curate_knowledge(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Knowledge Curator - Curation connaissance"""
        await asyncio.sleep(3)
        return {
            "knowledge_base_health": "95% articles à jour",
            "content_gaps": [
                "Procédure nouvelle fonctionnalité IA",
                "Guide intégration API 2026"
            ],
            "popular_searches": ["API documentation", "Billing setup", "User permissions"],
            "update_suggestions": [
                "Mettre à jour guide installation",
                "Créer FAQ troubleshooting"
            ]
        }
    
    async def _analyze_predictions(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Predictive Analyst - Analyse prédictive"""
        await asyncio.sleep(4)
        return {
            "revenue_forecast": {
                "next_month": 145000,
                "next_quarter": 420000,
                "confidence": 0.87
            },
            "market_trends": [
                {"trend": "IA générative", "impact": "Positif", "horizon": "6 mois"},
                {"trend": "Réglementation data", "impact": "Neutre", "horizon": "12 mois"}
            ],
            "risk_factors": ["Inflation matières premières +3%"],
            "opportunities": ["Marché PME industrielle non exploité"]
        }
    
    async def _control_quality(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Quality Controller - Contrôle qualité"""
        await asyncio.sleep(2)
        return {
            "quality_score": 9.1,
            "issues_detected": ["Interface mobile - bouton login décalé"],
            "test_coverage": 0.92,
            "performance_metrics": {
                "api_response_time": "145ms",
                "uptime": 0.9985,
                "error_rate": 0.002
            },
            "improvements": [
                "Optimiser requêtes DB module facturation",
                "Ajouter tests edge cases module IA"
            ]
        }
    
    async def _scout_innovation(self, data: Dict[str, Any]) -> Dict[str, Any]:
        """Innovation Scout - Veille innovation"""
        await asyncio.sleep(3)
        return {
            "tech_trends": [
                {"tech": "IA multimodale", "maturity": "Émergente", "relevance": "Haute"},
                {"tech": "Edge computing", "maturity": "Croissance", "relevance": "Moyenne"}
            ],
            "competitor_analysis": [
                {"competitor": "Concurrent A", "new_feature": "Module comptabilité IA"}
            ],
            "patent_watch": "3 nouveaux brevets pertinents déposés ce mois",
            "innovation_opportunities": [
                "Intégration blockchain pour traçabilité",
                "Assistant vocal métier spécialisé"
            ]
        }
    
    def _update_avg_duration(self, duration: int):
        """Mettre à jour durée moyenne"""
        if self.completed_tasks == 1:
            self.avg_duration = duration
        else:
            self.avg_duration = (self.avg_duration * (self.completed_tasks - 1) + duration) / self.completed_tasks
    
    def get_agent_stats(self) -> Dict[str, Any]:
        """Statistiques de l'agent"""
        total_tasks = self.completed_tasks + self.failed_tasks
        success_rate = self.completed_tasks / total_tasks if total_tasks > 0 else 0
        
        return {
            "agent_type": self.agent_type.value,
            "name": self.name,
            "is_available": self.is_available,
            "current_task": self.current_task.title if self.current_task else None,
            "completed_tasks": self.completed_tasks,
            "failed_tasks": self.failed_tasks,
            "success_rate": round(success_rate, 3),
            "avg_duration": round(self.avg_duration, 2)
        }

class OasisAutopilotV2:
    """Orchestrateur principal Autopilot V2"""
    
    def __init__(self):
        self.agents: Dict[AgentType, OasisAgent] = {}
        self.task_queue: List[AutopilotTask] = []
        self.completed_tasks: List[AutopilotTask] = []
        self.is_running = False
        self._orchestrator_task: Optional[asyncio.Task] = None
        self.stats = {
            "tasks_created": 0,
            "tasks_completed": 0,
            "tasks_failed": 0,
            "avg_completion_time": 0.0
        }
        
        # Initialiser les 13 agents
        self._initialize_agents()
    
    def _initialize_agents(self):
        """Initialiser les 13 agents IA spécialisés"""
        agents_config = [
            (AgentType.BUSINESS_ANALYZER, "Alex Business", "Analyse métriques et KPIs business"),
            (AgentType.FINANCE_MANAGER, "Fiona Finance", "Gestion financière et trésorerie"),
            (AgentType.SALES_OPTIMIZER, "Sam Sales", "Optimisation processus de vente"),
            (AgentType.INVENTORY_CONTROLLER, "Ivy Inventory", "Contrôle stocks et approvisionnements"),
            (AgentType.HR_ASSISTANT, "Holly HR", "Assistant ressources humaines"),
            (AgentType.MARKETING_STRATEGIST, "Max Marketing", "Stratégie et campagnes marketing"),
            (AgentType.CUSTOMER_SUCCESS, "Casey Customer", "Succès et satisfaction client"),
            (AgentType.SECURITY_GUARDIAN, "Seth Security", "Sécurité et conformité"),
            (AgentType.WORKFLOW_ORCHESTRATOR, "Wanda Workflow", "Orchestration workflows"),
            (AgentType.KNOWLEDGE_CURATOR, "Kent Knowledge", "Curation base de connaissances"),
            (AgentType.PREDICTIVE_ANALYST, "Paula Predict", "Analyses prédictives"),
            (AgentType.QUALITY_CONTROLLER, "Quinn Quality", "Contrôle qualité"),
            (AgentType.INNOVATION_SCOUT, "Ira Innovation", "Veille innovation et tendances")
        ]
        
        for agent_type, name, description in agents_config:
            self.agents[agent_type] = OasisAgent(agent_type, name, description)
        
        logger.info(f"Autopilot V2 initialisé avec {len(self.agents)} agents")
    
    async def start(self):
        """Démarrer l'orchestrateur"""
        if self.is_running:
            return
        
        self.is_running = True
        self._orchestrator_task = asyncio.create_task(self._orchestrate())
        logger.info("Autopilot V2 démarré")
    
    async def stop(self):
        """Arrêter l'orchestrateur"""
        self.is_running = False
        if self._orchestrator_task:
            self._orchestrator_task.cancel()
            try:
                await self._orchestrator_task
            except asyncio.CancelledError:
                pass
        logger.info("Autopilot V2 arrêté")
    
    async def create_task(self, title: str, description: str, agent_type: AgentType,
                         input_data: Dict[str, Any], priority: TaskPriority = TaskPriority.NORMAL,
                         scheduled_at: Optional[datetime] = None,
                         estimated_duration: Optional[int] = None,
                         dependencies: List[str] = None) -> str:
        """Créer une nouvelle tâche"""
        task = AutopilotTask(
            id=str(uuid.uuid4()),
            title=title,
            description=description,
            agent_type=agent_type,
            priority=priority,
            status=TaskStatus.PENDING,
            input_data=input_data,
            output_data=None,
            created_at=datetime.now(),
            scheduled_at=scheduled_at,
            started_at=None,
            completed_at=None,
            estimated_duration=estimated_duration,
            actual_duration=None,
            dependencies=dependencies or []
        )
        
        self.task_queue.append(task)
        self.stats["tasks_created"] += 1
        
        logger.info(f"Tâche créée: {title} pour agent {agent_type.value}")
        return task.id
    
    async def _orchestrate(self):
        """Boucle principale d'orchestration"""
        while self.is_running:
            try:
                # Trier les tâches par priorité
                self.task_queue.sort(key=lambda t: (-t.priority.value, t.created_at))
                
                # Traiter les tâches prêtes
                ready_tasks = self._get_ready_tasks()
                
                for task in ready_tasks:
                    agent = self.agents.get(task.agent_type)
                    if agent and agent.is_available:
                        # Assigner et exécuter la tâche
                        self.task_queue.remove(task)
                        task.status = TaskStatus.ASSIGNED
                        
                        # Exécution asynchrone
                        asyncio.create_task(self._execute_task(agent, task))
                
                await asyncio.sleep(1)  # Pause entre cycles
                
            except Exception as e:
                logger.error(f"Erreur orchestration: {e}")
                await asyncio.sleep(5)
    
    def _get_ready_tasks(self) -> List[AutopilotTask]:
        """Obtenir les tâches prêtes à être exécutées"""
        ready = []
        now = datetime.now()
        
        for task in self.task_queue:
            if task.status != TaskStatus.PENDING:
                continue
            
            # Vérifier horaire de planification
            if task.scheduled_at and task.scheduled_at > now:
                continue
            
            # Vérifier dépendances
            if task.dependencies:
                dependencies_met = all(
                    any(ct.id == dep_id and ct.status == TaskStatus.COMPLETED 
                        for ct in self.completed_tasks)
                    for dep_id in task.dependencies
                )
                if not dependencies_met:
                    continue
            
            ready.append(task)
        
        return ready
    
    async def _execute_task(self, agent: OasisAgent, task: AutopilotTask):
        """Exécuter une tâche avec un agent"""
        try:
            result = await agent.execute_task(task)
            self.completed_tasks.append(task)
            self.stats["tasks_completed"] += 1
            
            # Mettre à jour statistiques
            if task.actual_duration:
                self._update_avg_completion_time(task.actual_duration)
            
            logger.info(f"Tâche terminée: {task.title} - {task.actual_duration}s")
            
        except Exception as e:
            task.status = TaskStatus.FAILED
            task.retry_count += 1
            
            # Retry si possible
            if task.retry_count <= task.max_retries:
                task.status = TaskStatus.PENDING
                self.task_queue.append(task)
                logger.warning(f"Retry tâche {task.title} ({task.retry_count}/{task.max_retries})")
            else:
                self.stats["tasks_failed"] += 1
                logger.error(f"Tâche échouée définitivement: {task.title}")
    
    def _update_avg_completion_time(self, duration: int):
        """Mettre à jour temps moyen de completion"""
        completed = self.stats["tasks_completed"]
        if completed == 1:
            self.stats["avg_completion_time"] = duration
        else:
            current_avg = self.stats["avg_completion_time"]
            self.stats["avg_completion_time"] = (current_avg * (completed - 1) + duration) / completed
    
    def get_autopilot_stats(self) -> Dict[str, Any]:
        """Statistiques de l'Autopilot"""
        active_agents = sum(1 for agent in self.agents.values() if not agent.is_available)
        
        return {
            "is_running": self.is_running,
            "total_agents": len(self.agents),
            "active_agents": active_agents,
            "queue_size": len(self.task_queue),
            "completed_tasks": len(self.completed_tasks),
            "stats": self.stats,
            "agents": {
                agent_type.value: agent.get_agent_stats() 
                for agent_type, agent in self.agents.items()
            }
        }
    
    async def schedule_daily_tasks(self):
        """Planifier les tâches quotidiennes automatiques"""
        now = datetime.now()
        tomorrow = now.replace(hour=8, minute=0, second=0, microsecond=0) + timedelta(days=1)
        
        # Tâches récurrentes quotidiennes
        daily_tasks = [
            {
                "title": "Analyse métriques quotidiennes",
                "agent_type": AgentType.BUSINESS_ANALYZER,
                "input_data": {"period": "daily", "include_forecasts": True}
            },
            {
                "title": "Contrôle stocks quotidien",
                "agent_type": AgentType.INVENTORY_CONTROLLER,
                "input_data": {"check_type": "daily", "alert_threshold": 5}
            },
            {
                "title": "Audit sécurité quotidien",
                "agent_type": AgentType.SECURITY_GUARDIAN,
                "input_data": {"audit_type": "daily", "include_compliance": True}
            },
            {
                "title": "Suivi satisfaction client",
                "agent_type": AgentType.CUSTOMER_SUCCESS,
                "input_data": {"period": "daily", "include_churn_analysis": True}
            }
        ]
        
        for task_config in daily_tasks:
            await self.create_task(
                title=task_config["title"],
                description=f"Tâche quotidienne automatique: {task_config['title']}",
                agent_type=task_config["agent_type"],
                input_data=task_config["input_data"],
                priority=TaskPriority.NORMAL,
                scheduled_at=tomorrow
            )
        
        logger.info(f"Planifié {len(daily_tasks)} tâches quotidiennes pour {tomorrow}")

# Instance globale Autopilot V2
autopilot_v2 = OasisAutopilotV2()

# Fonctions utilitaires
async def quick_business_analysis():
    """Analyse business rapide"""
    return await autopilot_v2.create_task(
        title="Analyse business express",
        description="Analyse rapide des métriques business actuelles",
        agent_type=AgentType.BUSINESS_ANALYZER,
        input_data={"period": "current", "metrics": ["revenue", "growth", "margin"]},
        priority=TaskPriority.HIGH
    )

async def emergency_security_check():
    """Vérification sécurité d'urgence"""
    return await autopilot_v2.create_task(
        title="Audit sécurité d'urgence",
        description="Vérification sécurité suite à alerte",
        agent_type=AgentType.SECURITY_GUARDIAN,
        input_data={"audit_type": "emergency", "full_scan": True},
        priority=TaskPriority.CRITICAL
    )

if __name__ == "__main__":
    # Test Autopilot V2
    async def test_autopilot():
        print("🤖 Test Autopilot V2 - Orchestrateur IA")
        
        await autopilot_v2.start()
        
        # Créer des tâches test
        await quick_business_analysis()
        await emergency_security_check()
        
        await autopilot_v2.create_task(
            title="Optimisation marketing",
            description="Analyse et optimisation campagnes marketing",
            agent_type=AgentType.MARKETING_STRATEGIST,
            input_data={"campaigns": ["email", "social"], "period": "monthly"},
            priority=TaskPriority.NORMAL
        )
        
        # Planifier tâches quotidiennes
        await autopilot_v2.schedule_daily_tasks()
        
        # Attendre exécution
        await asyncio.sleep(10)
        
        # Afficher statistiques
        stats = autopilot_v2.get_autopilot_stats()
        print(f"📊 Stats Autopilot: {json.dumps(stats, indent=2, default=str)}")
        
        await autopilot_v2.stop()
        print("✅ Test Autopilot terminé")
    
    asyncio.run(test_autopilot())