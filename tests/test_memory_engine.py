#!/usr/bin/env python3
"""
TESTS UNITAIRES OASIS 2026 - MEMORY ENGINE
==========================================
Tests complets pour Memory Engine avec pytest async
"""

import pytest
import asyncio
import tempfile
import os
from pathlib import Path
import sys

# Ajouter services au path
sys.path.append(str(Path(__file__).parent.parent / "services"))

from memory_engine_2026 import OasisMemoryEngine, MemoryType, ConfidenceLevel, MemoryEntry

@pytest.fixture
async def memory_engine():
    """Fixture Memory Engine pour tests"""
    with tempfile.TemporaryDirectory() as temp_dir:
        engine = OasisMemoryEngine(db_path=os.path.join(temp_dir, "test_memory.db"))
        await engine.initialize()
        yield engine
        await engine.close()

@pytest.fixture
def sample_memory_data():
    """Données test pour mémoire"""
    return {
        "user_id": "test_user_123",
        "memory_type": MemoryType.USER_PREFERENCE,
        "key": "theme_preference",
        "value": {"theme": "dark", "language": "fr"},
        "context": {"source": "ui_settings"},
        "confidence": 0.8
    }

class TestMemoryEngine:
    """Tests pour Memory Engine"""
    
    @pytest.mark.asyncio
    async def test_initialization(self, memory_engine):
        """Test initialisation"""
        assert memory_engine.db_path is not None
        assert memory_engine.is_initialized
    
    @pytest.mark.asyncio
    async def test_learn_basic(self, memory_engine, sample_memory_data):
        """Test apprentissage basique"""
        success = await memory_engine.learn(**sample_memory_data)
        assert success is True
    
    @pytest.mark.asyncio
    async def test_learn_and_retrieve(self, memory_engine, sample_memory_data):
        """Test apprentissage puis récupération"""
        # Apprendre
        await memory_engine.learn(**sample_memory_data)
        
        # Récupérer
        memories = await memory_engine.get_memory(
            user_id=sample_memory_data["user_id"],
            memory_type=sample_memory_data["memory_type"],
            key=sample_memory_data["key"]
        )
        
        assert len(memories) == 1
        assert memories[0].value == sample_memory_data["value"]
        assert memories[0].confidence == sample_memory_data["confidence"]
    
    @pytest.mark.asyncio 
    async def test_memory_types(self, memory_engine):
        """Test différents types de mémoire"""
        user_id = "test_user"
        
        # Test chaque type de mémoire
        test_cases = [
            (MemoryType.USER_PREFERENCE, "ui_theme", "dark"),
            (MemoryType.USER_CONTEXT, "current_project", "project_alpha"),
            (MemoryType.USER_HABIT, "login_frequency", "daily"),
            (MemoryType.SYSTEM_ADAPTATION, "interface_mode", "compact"),
            (MemoryType.AI_LEARNING, "recommendation_weights", {"finance": 0.8}),
            (MemoryType.INTERFACE_STATE, "dashboard_layout", {"widgets": ["sales"]}),
            (MemoryType.WORKFLOW_PATTERN, "task_sequence", ["analyze", "report"])
        ]
        
        for memory_type, key, value in test_cases:
            success = await memory_engine.learn(
                user_id=user_id,
                memory_type=memory_type,
                key=key,
                value=value,
                confidence=0.7
            )
            assert success is True
        
        # Vérifier récupération de chaque type
        for memory_type, key, expected_value in test_cases:
            memories = await memory_engine.get_memory(
                user_id=user_id,
                memory_type=memory_type,
                key=key
            )
            assert len(memories) >= 1
            assert memories[0].value == expected_value
    
    @pytest.mark.asyncio
    async def test_confidence_levels(self, memory_engine):
        """Test niveaux de confiance"""
        user_id = "confidence_test_user"
        
        # Ajouter mémoires avec différents niveaux
        confidences = [0.1, 0.3, 0.5, 0.7, 0.9]
        
        for i, conf in enumerate(confidences):
            await memory_engine.learn(
                user_id=user_id,
                memory_type=MemoryType.USER_PREFERENCE,
                key=f"pref_{i}",
                value=f"value_{i}",
                confidence=conf
            )
        
        # Récupérer toutes les mémoires
        all_memories = await memory_engine.get_memory(
            user_id=user_id,
            memory_type=MemoryType.USER_PREFERENCE
        )
        
        assert len(all_memories) == len(confidences)
        
        # Vérifier tri par confiance (plus haute en premier)
        memory_confidences = [m.confidence for m in all_memories]
        assert memory_confidences == sorted(memory_confidences, reverse=True)
    
    @pytest.mark.asyncio
    async def test_memory_update(self, memory_engine):
        """Test mise à jour mémoire existante"""
        user_id = "update_test_user"
        key = "updateable_pref"
        
        # Première valeur
        await memory_engine.learn(
            user_id=user_id,
            memory_type=MemoryType.USER_PREFERENCE,
            key=key,
            value="initial_value",
            confidence=0.5
        )
        
        # Mise à jour avec confiance plus élevée
        await memory_engine.learn(
            user_id=user_id,
            memory_type=MemoryType.USER_PREFERENCE,
            key=key,
            value="updated_value",
            confidence=0.8
        )
        
        # Vérifier mise à jour
        memories = await memory_engine.get_memory(
            user_id=user_id,
            memory_type=MemoryType.USER_PREFERENCE,
            key=key
        )
        
        # Doit avoir la valeur mise à jour en premier
        assert memories[0].value == "updated_value"
        assert memories[0].confidence == 0.8
    
    @pytest.mark.asyncio
    async def test_adapt_interface(self, memory_engine):
        """Test adaptation interface"""
        user_id = "interface_test_user"
        
        # Ajouter préférences interface
        await memory_engine.learn(
            user_id=user_id,
            memory_type=MemoryType.INTERFACE_STATE,
            key="dashboard_preferences",
            value={"layout": "grid", "theme": "dark", "widgets": ["sales", "finance"]},
            confidence=0.9
        )
        
        # Test adaptation
        adaptations = await memory_engine.adapt_interface(
            user_id=user_id,
            interface_type="dashboard"
        )
        
        assert "adaptations" in adaptations
        assert len(adaptations["adaptations"]) > 0
        assert adaptations["confidence"] > 0
    
    @pytest.mark.asyncio
    async def test_ai_suggestions(self, memory_engine):
        """Test suggestions IA"""
        user_id = "suggestions_test_user"
        
        # Ajouter données d'apprentissage IA
        await memory_engine.learn(
            user_id=user_id,
            memory_type=MemoryType.AI_LEARNING,
            key="productivity_patterns",
            value={"best_time": "morning", "preferred_tools": ["analytics", "reports"]},
            confidence=0.8
        )
        
        # Test suggestions
        suggestions = await memory_engine.get_ai_suggestions(
            user_id=user_id,
            context="productivity"
        )
        
        assert "suggestions" in suggestions
        assert len(suggestions["suggestions"]) > 0
        assert "confidence" in suggestions
    
    @pytest.mark.asyncio
    async def test_learn_user_pattern(self, memory_engine):
        """Test apprentissage patterns utilisateur"""
        user_id = "pattern_test_user"
        
        # Apprendre pattern
        success = await memory_engine.learn_user_pattern(
            user_id=user_id,
            action="module_usage",
            context={"module": "finance", "duration": 1800},
            frequency=5
        )
        
        assert success is True
        
        # Vérifier pattern appris
        patterns = await memory_engine.get_memory(
            user_id=user_id,
            memory_type=MemoryType.WORKFLOW_PATTERN
        )
        
        assert len(patterns) >= 1
    
    @pytest.mark.asyncio
    async def test_multiple_users(self, memory_engine):
        """Test isolation entre utilisateurs"""
        user1 = "user_1"
        user2 = "user_2"
        
        # Ajouter mémoires pour chaque utilisateur
        await memory_engine.learn(
            user_id=user1,
            memory_type=MemoryType.USER_PREFERENCE,
            key="theme",
            value="dark",
            confidence=0.8
        )
        
        await memory_engine.learn(
            user_id=user2,
            memory_type=MemoryType.USER_PREFERENCE,
            key="theme", 
            value="light",
            confidence=0.8
        )
        
        # Vérifier isolation
        user1_memories = await memory_engine.get_memory(
            user_id=user1,
            memory_type=MemoryType.USER_PREFERENCE,
            key="theme"
        )
        
        user2_memories = await memory_engine.get_memory(
            user_id=user2,
            memory_type=MemoryType.USER_PREFERENCE,
            key="theme"
        )
        
        assert user1_memories[0].value == "dark"
        assert user2_memories[0].value == "light"
    
    @pytest.mark.asyncio
    async def test_memory_cleanup(self, memory_engine):
        """Test nettoyage mémoires anciennes"""
        user_id = "cleanup_test_user"
        
        # Ajouter plusieurs mémoires
        for i in range(10):
            await memory_engine.learn(
                user_id=user_id,
                memory_type=MemoryType.USER_CONTEXT,
                key=f"temp_context_{i}",
                value=f"value_{i}",
                confidence=0.5
            )
        
        # Tester cleanup
        cleaned = await memory_engine.cleanup_old_memories(days_threshold=0)
        assert cleaned >= 0  # Nombre de mémoires nettoyées
    
    @pytest.mark.asyncio
    async def test_error_handling(self, memory_engine):
        """Test gestion d'erreurs"""
        # Test avec données invalides
        with pytest.raises(Exception):
            await memory_engine.learn(
                user_id="",  # user_id vide
                memory_type=MemoryType.USER_PREFERENCE,
                key="test",
                value="test",
                confidence=0.5
            )
        
        # Test récupération avec user inexistant
        memories = await memory_engine.get_memory(
            user_id="nonexistent_user",
            memory_type=MemoryType.USER_PREFERENCE
        )
        assert len(memories) == 0

if __name__ == "__main__":
    # Lancer tests en mode développement
    pytest.main([__file__, "-v", "--asyncio-mode=auto"])