#!/usr/bin/env python3
"""
TESTS UNITAIRES OASIS 2026 - AUTOPILOT V2
==========================================
Tests complets pour Autopilot V2 avec pytest async
"""

import pytest
import asyncio
from pathlib import Path
import sys

# Ajouter services au path
sys.path.append(str(Path(__file__).parent.parent / "services"))

from autopilot_v2_2026 import OasisAutopilotV2, AgentType, TaskPriority, AutopilotTask, OasisAgent

@pytest.fixture
async def autopilot():
    """Fixture Autopilot pour tests"""
    pilot = OasisAutopilotV2()
    await pilot.start()
    yield pilot
    await pilot.stop()

@pytest.fixture
def sample_task_data():
    """Données test pour tâche"""
    return {
        "title": "Test Business Analysis",
        "description": "Analyse test des métriques business",
        "agent_type": AgentType.BUSINESS_ANALYZER,
        "input_data": {"period": "weekly", "metrics": ["revenue", "growth"]},
        "priority": TaskPriority.NORMAL
    }

class TestOasisAgent:
    """Tests pour agents individuels"""
    
    def test_agent_initialization(self):
        """Test initialisation agent"""
        agent = OasisAgent(
            agent_type=AgentType.BUSINESS_ANALYZER,
            name="Test Analyzer",
            description="Agent test"
        )
        
        assert agent.agent_type == AgentType.BUSINESS_ANALYZER
        assert agent.name == "Test Analyzer"
        assert agent.is_available is True
        assert agent.current_task is None
        assert agent.completed_tasks == 0
    
    @pytest.mark.asyncio
    async def test_agent_execute_task(self, sample_task_data):
        """Test exécution tâche par agent"""
        agent = OasisAgent(
            agent_type=AgentType.BUSINESS_ANALYZER,
            name="Test Agent",
            description="Test"
        )
        
        task = AutopilotTask(
            id="test_task_123",
            **sample_task_data,
            created_at=asyncio.get_event_loop().time(),
            status="pending"
        )
        
        # Exécuter tâche
        result = await agent.execute_task(task)
        
        assert result is not None
        assert isinstance(result, dict)
        assert agent.completed_tasks == 1
        assert agent.is_available is True
    
    @pytest.mark.asyncio
    async def test_agent_specializations(self):
        """Test spécialisations des agents"""
        # Test différents types d'agents
        agent_types = [
            AgentType.BUSINESS_ANALYZER,
            AgentType.FINANCE_MANAGER,
            AgentType.SALES_OPTIMIZER,
            AgentType.SECURITY_GUARDIAN,
            AgentType.MARKETING_STRATEGIST
        ]
        
        for agent_type in agent_types:
            agent = OasisAgent(
                agent_type=agent_type,
                name=f"Test {agent_type.value}",
                description="Test agent"
            )
            
            task = AutopilotTask(
                id=f"task_{agent_type.value}",
                title=f"Test {agent_type.value}",
                description="Test task",
                agent_type=agent_type,
                input_data={"test": True},
                priority=TaskPriority.NORMAL,
                created_at=asyncio.get_event_loop().time(),
                status="pending"
            )
            
            result = await agent.execute_task(task)
            assert result is not None
            assert "status" in result or "analysis" in result or "opportunities" in result

class TestAutopilotV2:
    """Tests pour Autopilot V2"""
    
    @pytest.mark.asyncio
    async def test_autopilot_initialization(self, autopilot):
        """Test initialisation Autopilot"""
        assert autopilot.is_running is True
        assert len(autopilot.agents) == 13  # 13 agents
        assert all(isinstance(agent, OasisAgent) for agent in autopilot.agents.values())
    
    @pytest.mark.asyncio
    async def test_create_task(self, autopilot, sample_task_data):
        """Test création tâche"""
        task_id = await autopilot.create_task(**sample_task_data)
        
        assert task_id is not None
        assert isinstance(task_id, str)
        assert len(autopilot.task_queue) >= 1
    
    @pytest.mark.asyncio
    async def test_task_execution(self, autopilot, sample_task_data):
        """Test exécution tâche"""
        # Créer tâche
        task_id = await autopilot.create_task(**sample_task_data)
        
        # Attendre exécution
        await asyncio.sleep(3)
        
        # Vérifier statistiques
        stats = autopilot.get_autopilot_stats()
        assert stats["stats"]["tasks_created"] >= 1
    
    @pytest.mark.asyncio
    async def test_task_priorities(self, autopilot):
        """Test priorités des tâches"""
        # Créer tâches avec différentes priorités
        priorities = [TaskPriority.LOW, TaskPriority.HIGH, TaskPriority.NORMAL, TaskPriority.URGENT]
        task_ids = []
        
        for priority in priorities:
            task_id = await autopilot.create_task(
                title=f"Task {priority.name}",
                description=f"Test task with {priority.name} priority",
                agent_type=AgentType.BUSINESS_ANALYZER,
                input_data={"priority_test": True},
                priority=priority
            )
            task_ids.append(task_id)
        
        # Attendre ordonnancement
        await asyncio.sleep(0.5)
        
        # Vérifier ordre dans la queue (plus haute priorité en premier)
        if autopilot.task_queue:
            priorities_in_queue = [task.priority.value for task in autopilot.task_queue]
            # Vérifier tri décroissant par priorité
            assert priorities_in_queue == sorted(priorities_in_queue, reverse=True)
    
    @pytest.mark.asyncio
    async def test_multiple_agents_execution(self, autopilot):
        """Test exécution simultanée par plusieurs agents"""
        # Créer tâches pour différents agents
        agent_types = [
            AgentType.BUSINESS_ANALYZER,
            AgentType.FINANCE_MANAGER,
            AgentType.SALES_OPTIMIZER,
            AgentType.SECURITY_GUARDIAN
        ]
        
        tasks = []
        for agent_type in agent_types:
            task_id = await autopilot.create_task(
                title=f"Multi-agent test {agent_type.value}",
                description="Test exécution simultanée",
                agent_type=agent_type,
                input_data={"multi_agent": True},
                priority=TaskPriority.NORMAL
            )
            tasks.append(task_id)
        
        # Attendre exécution
        await asyncio.sleep(5)
        
        # Vérifier que plusieurs tâches ont été complétées
        stats = autopilot.get_autopilot_stats()
        assert stats["stats"]["tasks_completed"] >= 2
    
    @pytest.mark.asyncio
    async def test_agent_availability(self, autopilot):
        """Test disponibilité des agents"""
        # Créer tâche longue
        task_id = await autopilot.create_task(
            title="Long running task",
            description="Tâche de test longue",
            agent_type=AgentType.PREDICTIVE_ANALYST,
            input_data={"long_task": True},
            priority=TaskPriority.HIGH
        )
        
        # Vérifier qu'au moins un agent devient non disponible
        await asyncio.sleep(1)
        
        stats = autopilot.get_autopilot_stats()
        # Au moins un agent devrait être actif
        available_agents = sum(1 for agent_data in stats["agents"].values() 
                             if agent_data["is_available"])
        assert available_agents < stats["total_agents"]
    
    @pytest.mark.asyncio
    async def test_task_scheduling(self, autopilot):
        """Test planification tâches"""
        from datetime import datetime, timedelta
        
        # Créer tâche planifiée dans le futur
        future_time = datetime.now() + timedelta(seconds=2)
        
        task_id = await autopilot.create_task(
            title="Scheduled task",
            description="Tâche planifiée",
            agent_type=AgentType.WORKFLOW_ORCHESTRATOR,
            input_data={"scheduled": True},
            priority=TaskPriority.NORMAL,
            scheduled_at=future_time
        )
        
        # Vérifier que la tâche n'est pas exécutée immédiatement
        initial_stats = autopilot.get_autopilot_stats()
        initial_completed = initial_stats["stats"]["tasks_completed"]
        
        # Attendre un peu (moins que le délai de planification)
        await asyncio.sleep(1)
        
        mid_stats = autopilot.get_autopilot_stats()
        assert mid_stats["stats"]["tasks_completed"] == initial_completed
        
        # Attendre que la tâche soit exécutée
        await asyncio.sleep(3)
        
        final_stats = autopilot.get_autopilot_stats()
        assert final_stats["stats"]["tasks_completed"] > initial_completed
    
    @pytest.mark.asyncio
    async def test_daily_tasks_scheduling(self, autopilot):
        """Test planification tâches quotidiennes"""
        await autopilot.schedule_daily_tasks()
        
        # Vérifier que des tâches ont été créées
        stats = autopilot.get_autopilot_stats()
        assert stats["stats"]["tasks_created"] >= 4  # Au moins 4 tâches quotidiennes
    
    @pytest.mark.asyncio
    async def test_error_handling(self, autopilot):
        """Test gestion d'erreurs"""
        # Créer tâche avec données invalides
        task_id = await autopilot.create_task(
            title="Error test task",
            description="Tâche pour tester gestion erreurs",
            agent_type=AgentType.QUALITY_CONTROLLER,
            input_data={"error_test": True, "invalid_data": None},
            priority=TaskPriority.NORMAL
        )
        
        # Attendre exécution
        await asyncio.sleep(3)
        
        # Vérifier que le système continue de fonctionner
        assert autopilot.is_running is True
        
        stats = autopilot.get_autopilot_stats()
        # Le système devrait gérer l'erreur sans crash
        assert stats["total_agents"] == 13
    
    @pytest.mark.asyncio
    async def test_agent_statistics(self, autopilot):
        """Test statistiques des agents"""
        # Créer quelques tâches
        for i in range(3):
            await autopilot.create_task(
                title=f"Stats test task {i}",
                description="Test pour statistiques",
                agent_type=AgentType.CUSTOMER_SUCCESS,
                input_data={"test_index": i},
                priority=TaskPriority.NORMAL
            )
        
        # Attendre exécution
        await asyncio.sleep(4)
        
        # Vérifier statistiques
        stats = autopilot.get_autopilot_stats()
        
        # Vérifier structure des statistiques
        assert "total_agents" in stats
        assert "active_agents" in stats
        assert "queue_size" in stats
        assert "completed_tasks" in stats
        assert "agents" in stats
        
        # Vérifier statistiques par agent
        for agent_name, agent_stats in stats["agents"].items():
            assert "completed_tasks" in agent_stats
            assert "failed_tasks" in agent_stats
            assert "success_rate" in agent_stats
            assert "is_available" in agent_stats

class TestAutopilotIntegration:
    """Tests d'intégration Autopilot"""
    
    @pytest.mark.asyncio
    async def test_full_workflow(self, autopilot):
        """Test workflow complet"""
        # Créer suite de tâches représentant un workflow business
        workflow_tasks = [
            {
                "agent_type": AgentType.BUSINESS_ANALYZER,
                "title": "Analyse métrique hebdomadaire",
                "priority": TaskPriority.HIGH
            },
            {
                "agent_type": AgentType.FINANCE_MANAGER,
                "title": "Révision budget mensuel",
                "priority": TaskPriority.NORMAL
            },
            {
                "agent_type": AgentType.SALES_OPTIMIZER,
                "title": "Optimisation pipeline vente",
                "priority": TaskPriority.NORMAL
            },
            {
                "agent_type": AgentType.SECURITY_GUARDIAN,
                "title": "Audit sécurité quotidien",
                "priority": TaskPriority.HIGH
            }
        ]
        
        # Créer toutes les tâches
        for task_config in workflow_tasks:
            await autopilot.create_task(
                title=task_config["title"],
                description=f"Workflow test: {task_config['title']}",
                agent_type=task_config["agent_type"],
                input_data={"workflow": "integration_test"},
                priority=task_config["priority"]
            )
        
        # Attendre exécution complète
        await asyncio.sleep(8)
        
        # Vérifier résultats
        stats = autopilot.get_autopilot_stats()
        assert stats["stats"]["tasks_completed"] >= len(workflow_tasks)
        assert stats["queue_size"] == 0  # Toutes tâches traitées

if __name__ == "__main__":
    # Lancer tests en mode développement
    pytest.main([__file__, "-v", "--asyncio-mode=auto"])