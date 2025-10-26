#!/usr/bin/env python3
"""
TESTS UNITAIRES OASIS 2026 - EVENT BUS
======================================
Tests complets pour Event Bus avec pytest async
"""

import pytest
import asyncio
import tempfile
import os
from pathlib import Path
import sys

# Ajouter services au path
sys.path.append(str(Path(__file__).parent.parent / "services"))

from event_bus_2026 import OasisEventBus, EventType, OasisEvent, LocalCache

@pytest.fixture
async def event_bus():
    """Fixture Event Bus pour tests"""
    bus = OasisEventBus()
    await bus.start()
    yield bus
    await bus.stop()

@pytest.fixture
async def local_cache():
    """Fixture cache local pour tests"""
    cache = LocalCache()
    yield cache
    await cache.clear()

@pytest.fixture
def sample_event():
    """Événement test"""
    return OasisEvent(
        id="test_event_123",
        type=EventType.SALE_CREATED,
        source_module="test_module",
        target_modules=["finance", "inventory"],
        data={"sale_id": "SALE-001", "amount": 1500.0, "client": "Test Client"},
        priority=1
    )

class TestEventBus:
    """Tests pour Event Bus"""
    
    @pytest.mark.asyncio
    async def test_event_bus_initialization(self, event_bus):
        """Test initialisation Event Bus"""
        assert event_bus.is_running is True
        assert event_bus.cache is not None
        assert len(event_bus.handlers) >= 0
    
    @pytest.mark.asyncio
    async def test_publish_event(self, event_bus, sample_event):
        """Test publication événement"""
        success = await event_bus.publish(sample_event)
        assert success is True
    
    @pytest.mark.asyncio
    async def test_publish_quick(self, event_bus):
        """Test publication rapide"""
        success = await event_bus.publish_quick(
            event_type=EventType.SALE_CREATED,
            source_module="test_system",
            data={"test": "data"},
            priority=1
        )
        assert success is True
    
    @pytest.mark.asyncio
    async def test_event_handler_registration(self, event_bus):
        """Test enregistrement handler"""
        handled_events = []
        
        async def test_handler(event: OasisEvent):
            handled_events.append(event)
            return True
        
        # Enregistrer handler
        await event_bus.register_handler(EventType.SALE_CREATED, test_handler)
        
        # Publier événement
        await event_bus.publish_quick(
            event_type=EventType.SALE_CREATED,
            source_module="test",
            data={"test": "handler"}
        )
        
        # Attendre traitement
        await asyncio.sleep(0.5)
        
        # Vérifier handler appelé
        assert len(handled_events) >= 1
    
    @pytest.mark.asyncio
    async def test_multiple_handlers(self, event_bus):
        """Test multiples handlers pour même événement"""
        results = []
        
        async def handler_1(event: OasisEvent):
            results.append("handler_1")
            return True
        
        async def handler_2(event: OasisEvent):
            results.append("handler_2")
            return True
        
        # Enregistrer handlers
        await event_bus.register_handler(EventType.PRODUCT_CREATED, handler_1)
        await event_bus.register_handler(EventType.PRODUCT_CREATED, handler_2)
        
        # Publier événement
        await event_bus.publish_quick(
            event_type=EventType.PRODUCT_CREATED,
            source_module="test",
            data={"product": "test_product"}
        )
        
        # Attendre traitement
        await asyncio.sleep(0.5)
        
        # Vérifier tous handlers appelés
        assert "handler_1" in results
        assert "handler_2" in results
    
    @pytest.mark.asyncio
    async def test_event_filtering(self, event_bus):
        """Test filtrage événements"""
        finance_events = []
        inventory_events = []
        
        async def finance_handler(event: OasisEvent):
            if "finance" in event.target_modules:
                finance_events.append(event)
            return True
        
        async def inventory_handler(event: OasisEvent):
            if "inventory" in event.target_modules:
                inventory_events.append(event)
            return True
        
        # Enregistrer handlers
        await event_bus.register_handler(EventType.SALE_CREATED, finance_handler)
        await event_bus.register_handler(EventType.SALE_CREATED, inventory_handler)
        
        # Publier événement ciblé finance
        await event_bus.publish_quick(
            event_type=EventType.SALE_CREATED,
            source_module="sales",
            data={"amount": 1000},
            target_modules=["finance"]
        )
        
        # Publier événement ciblé inventory
        await event_bus.publish_quick(
            event_type=EventType.SALE_CREATED,
            source_module="sales",
            data={"product_id": "PROD-001"},
            target_modules=["inventory"]
        )
        
        await asyncio.sleep(0.5)
        
        # Vérifier filtrage
        assert len(finance_events) >= 1
        assert len(inventory_events) >= 1
    
    @pytest.mark.asyncio
    async def test_event_priorities(self, event_bus):
        """Test priorités événements"""
        processed_order = []
        
        async def priority_handler(event: OasisEvent):
            processed_order.append(event.priority)
            return True
        
        await event_bus.register_handler(EventType.SALE_UPDATED, priority_handler)
        
        # Publier événements avec différentes priorités
        priorities = [1, 5, 3, 2, 4]
        for priority in priorities:
            await event_bus.publish_quick(
                event_type=EventType.SALE_UPDATED,
                source_module="test",
                data={"priority": priority},
                priority=priority
            )
        
        await asyncio.sleep(1)
        
        # Vérifier ordre de traitement (priorité haute = valeur plus élevée traitée en premier)
        assert len(processed_order) == len(priorities)
        # Les priorités plus élevées doivent être traitées en premier
        for i in range(1, len(processed_order)):
            assert processed_order[i-1] >= processed_order[i]
    
    @pytest.mark.asyncio
    async def test_event_stats(self, event_bus):
        """Test statistiques événements"""
        # Publier quelques événements
        for i in range(5):
            await event_bus.publish_quick(
                event_type=EventType.PAYMENT_RECEIVED,
                source_module="payment_system",
                data={"payment_id": f"PAY-{i:03d}"}
            )
        
        await asyncio.sleep(0.5)
        
        # Vérifier statistiques
        stats = await event_bus.get_stats()
        assert stats["events_published"] >= 5
        assert stats["is_running"] is True

class TestLocalCache:
    """Tests pour cache local"""
    
    @pytest.mark.asyncio
    async def test_cache_set_get(self, local_cache):
        """Test set/get cache"""
        key = "test_key"
        value = {"data": "test_value", "number": 42}
        
        # Set
        await local_cache.set(key, value, ttl=60)
        
        # Get
        retrieved = await local_cache.get(key)
        assert retrieved == value
    
    @pytest.mark.asyncio
    async def test_cache_expiration(self, local_cache):
        """Test expiration cache"""
        key = "expiring_key"
        value = "expiring_value"
        
        # Set avec TTL court
        await local_cache.set(key, value, ttl=1)
        
        # Vérifier immédiatement
        assert await local_cache.get(key) == value
        
        # Attendre expiration
        await asyncio.sleep(1.5)
        
        # Vérifier expiration
        assert await local_cache.get(key) is None
    
    @pytest.mark.asyncio
    async def test_cache_delete(self, local_cache):
        """Test suppression cache"""
        key = "deletable_key"
        value = "deletable_value"
        
        # Set puis delete
        await local_cache.set(key, value)
        assert await local_cache.get(key) == value
        
        await local_cache.delete(key)
        assert await local_cache.get(key) is None
    
    @pytest.mark.asyncio
    async def test_cache_exists(self, local_cache):
        """Test vérification existence"""
        key = "exists_key"
        
        # Vérifier n'existe pas
        assert not await local_cache.exists(key)
        
        # Ajouter puis vérifier existe
        await local_cache.set(key, "value")
        assert await local_cache.exists(key)
    
    @pytest.mark.asyncio
    async def test_cache_clear(self, local_cache):
        """Test nettoyage cache"""
        # Ajouter plusieurs entrées
        for i in range(5):
            await local_cache.set(f"key_{i}", f"value_{i}")
        
        # Vérifier ajoutées
        for i in range(5):
            assert await local_cache.exists(f"key_{i}")
        
        # Clear
        await local_cache.clear()
        
        # Vérifier supprimées
        for i in range(5):
            assert not await local_cache.exists(f"key_{i}")
    
    @pytest.mark.asyncio
    async def test_cache_stats(self, local_cache):
        """Test statistiques cache"""
        # Opérations cache
        await local_cache.set("key1", "value1")
        await local_cache.get("key1")
        await local_cache.get("nonexistent")
        
        stats = await local_cache.get_stats()
        assert "hits" in stats
        assert "misses" in stats
        assert "operations" in stats
        assert stats["operations"] >= 3

class TestEventBusIntegration:
    """Tests d'intégration Event Bus"""
    
    @pytest.mark.asyncio
    async def test_cache_event_storage(self, event_bus):
        """Test stockage événements dans cache"""
        # Publier événement
        await event_bus.publish_quick(
            event_type=EventType.INVOICE_GENERATED,
            source_module="billing",
            data={"invoice_id": "INV-001", "amount": 500.0}
        )
        
        await asyncio.sleep(0.1)
        
        # Vérifier stockage en cache
        cached_events = await event_bus.cache.get("recent_events")
        assert cached_events is not None
        assert len(cached_events) >= 1
    
    @pytest.mark.asyncio
    async def test_error_handling(self, event_bus):
        """Test gestion erreurs"""
        error_events = []
        
        async def failing_handler(event: OasisEvent):
            error_events.append(event)
            raise Exception("Test error in handler")
        
        # Enregistrer handler qui échoue
        await event_bus.register_handler(EventType.EXPENSE_RECORDED, failing_handler)
        
        # Publier événement
        await event_bus.publish_quick(
            event_type=EventType.EXPENSE_RECORDED,
            source_module="accounting",
            data={"expense_id": "EXP-001"}
        )
        
        await asyncio.sleep(0.5)
        
        # Vérifier que l'erreur n'arrête pas le système
        assert event_bus.is_running is True
        assert len(error_events) >= 1
    
    @pytest.mark.asyncio
    async def test_concurrent_events(self, event_bus):
        """Test événements concurrents"""
        results = []
        
        async def concurrent_handler(event: OasisEvent):
            results.append(event.id)
            await asyncio.sleep(0.1)  # Simulation traitement
            return True
        
        await event_bus.register_handler(EventType.STOCK_UPDATED, concurrent_handler)
        
        # Publier événements concurrents
        tasks = []
        for i in range(10):
            task = event_bus.publish_quick(
                event_type=EventType.STOCK_UPDATED,
                source_module="inventory",
                data={"product_id": f"PROD-{i:03d}", "quantity": i}
            )
            tasks.append(task)
        
        # Attendre toutes les publications
        await asyncio.gather(*tasks)
        await asyncio.sleep(2)  # Attendre traitement
        
        # Vérifier tous événements traités
        assert len(results) == 10

if __name__ == "__main__":
    # Lancer tests en mode développement
    pytest.main([__file__, "-v", "--asyncio-mode=auto"])