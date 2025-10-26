#!/usr/bin/env python3
"""
OASIS EVENT BUS 2026 - SYSTÈME D'ÉVÉNEMENTS INTER-MODULES
========================================================
Event Bus local pour synchronisation temps réel entre modules
Patterns Publisher/Subscriber avec cache Redis léger
"""

import asyncio
import json
import uuid
import time
from datetime import datetime, timedelta
from typing import Dict, List, Any, Optional, Callable, Set
from dataclasses import dataclass, asdict
from enum import Enum
import logging
from pathlib import Path

# Configuration logging
logger = logging.getLogger("oasis_event_bus")

class EventType(Enum):
    """Types d'événements Oasis 2026"""
    # Ventes & Commerce
    SALE_CREATED = "sale.created"
    SALE_UPDATED = "sale.updated"
    SALE_CANCELLED = "sale.cancelled"
    PAYMENT_RECEIVED = "payment.received"
    
    # Stock & Inventaire  
    STOCK_UPDATED = "stock.updated"
    STOCK_LOW = "stock.low"
    PRODUCT_CREATED = "product.created"
    PRODUCT_UPDATED = "product.updated"
    
    # Comptabilité & Finance
    INVOICE_GENERATED = "invoice.generated"
    EXPENSE_RECORDED = "expense.recorded"
    BUDGET_EXCEEDED = "budget.exceeded"
    
    # IA & Automatisation
    AI_TASK_COMPLETED = "ai.task.completed"
    AI_INSIGHT_GENERATED = "ai.insight.generated"
    AI_ALERT_TRIGGERED = "ai.alert.triggered"
    
    # RH & Collaboration
    USER_CREATED = "user.created"
    USER_UPDATED = "user.updated"
    TASK_ASSIGNED = "task.assigned"
    TASK_COMPLETED = "task.completed"
    
    # Système
    MODULE_ACTIVATED = "module.activated"
    MODULE_DEACTIVATED = "module.deactivated"
    SYSTEM_ALERT = "system.alert"
    BACKUP_COMPLETED = "backup.completed"

@dataclass
class OasisEvent:
    """Événement Oasis standardisé"""
    id: str
    type: EventType
    source_module: str
    target_modules: List[str]
    data: Dict[str, Any]
    timestamp: datetime
    priority: int = 1  # 1=Low, 5=High, 10=Critical
    retry_count: int = 0
    max_retries: int = 3
    expires_at: Optional[datetime] = None
    
    def to_dict(self) -> Dict[str, Any]:
        """Conversion en dictionnaire"""
        return {
            "id": self.id,
            "type": self.type.value,
            "source_module": self.source_module,
            "target_modules": self.target_modules,
            "data": self.data,
            "timestamp": self.timestamp.isoformat(),
            "priority": self.priority,
            "retry_count": self.retry_count,
            "max_retries": self.max_retries,
            "expires_at": self.expires_at.isoformat() if self.expires_at else None
        }
    
    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> 'OasisEvent':
        """Création depuis dictionnaire"""
        return cls(
            id=data["id"],
            type=EventType(data["type"]),
            source_module=data["source_module"],
            target_modules=data["target_modules"],
            data=data["data"],
            timestamp=datetime.fromisoformat(data["timestamp"]),
            priority=data.get("priority", 1),
            retry_count=data.get("retry_count", 0),
            max_retries=data.get("max_retries", 3),
            expires_at=datetime.fromisoformat(data["expires_at"]) if data.get("expires_at") else None
        )

class LocalCache:
    """Cache local léger - Alternative à Redis pour mode autonome"""
    
    def __init__(self, max_size: int = 10000, ttl_seconds: int = 3600):
        self.data: Dict[str, Dict[str, Any]] = {}
        self.max_size = max_size
        self.ttl_seconds = ttl_seconds
        self.access_times: Dict[str, float] = {}
        
    def set(self, key: str, value: Any, ttl: Optional[int] = None) -> bool:
        """Stocker une valeur avec TTL optionnel"""
        try:
            # Nettoyage automatique si cache plein
            if len(self.data) >= self.max_size:
                self._cleanup_old_entries()
            
            expiry = time.time() + (ttl or self.ttl_seconds)
            self.data[key] = {
                "value": value,
                "expires_at": expiry,
                "created_at": time.time()
            }
            self.access_times[key] = time.time()
            return True
            
        except Exception as e:
            logger.error(f"Erreur cache set {key}: {e}")
            return False
    
    def get(self, key: str) -> Optional[Any]:
        """Récupérer une valeur"""
        try:
            if key not in self.data:
                return None
                
            entry = self.data[key]
            
            # Vérifier expiration
            if time.time() > entry["expires_at"]:
                del self.data[key]
                if key in self.access_times:
                    del self.access_times[key]
                return None
            
            self.access_times[key] = time.time()
            return entry["value"]
            
        except Exception as e:
            logger.error(f"Erreur cache get {key}: {e}")
            return None
    
    def delete(self, key: str) -> bool:
        """Supprimer une clé"""
        try:
            if key in self.data:
                del self.data[key]
            if key in self.access_times:
                del self.access_times[key]
            return True
        except Exception as e:
            logger.error(f"Erreur cache delete {key}: {e}")
            return False
    
    def exists(self, key: str) -> bool:
        """Vérifier l'existence d'une clé"""
        return self.get(key) is not None
    
    def _cleanup_old_entries(self, cleanup_ratio: float = 0.2):
        """Nettoyer les entrées anciennes"""
        try:
            num_to_remove = int(len(self.data) * cleanup_ratio)
            if num_to_remove == 0:
                return
                
            # Supprimer les plus anciennes en accès
            sorted_keys = sorted(self.access_times.keys(), 
                               key=lambda k: self.access_times[k])
            
            for key in sorted_keys[:num_to_remove]:
                self.delete(key)
                
        except Exception as e:
            logger.error(f"Erreur cleanup cache: {e}")
    
    def get_stats(self) -> Dict[str, Any]:
        """Statistiques du cache"""
        current_time = time.time()
        expired_count = sum(
            1 for entry in self.data.values() 
            if current_time > entry["expires_at"]
        )
        
        return {
            "total_keys": len(self.data),
            "expired_keys": expired_count,
            "active_keys": len(self.data) - expired_count,
            "max_size": self.max_size,
            "usage_ratio": len(self.data) / self.max_size,
            "oldest_entry": min(
                (entry["created_at"] for entry in self.data.values()),
                default=current_time
            )
        }

class OasisEventBus:
    """Event Bus principal Oasis 2026"""
    
    def __init__(self, cache_size: int = 10000):
        self.cache = LocalCache(max_size=cache_size)
        self.subscribers: Dict[EventType, List[Callable]] = {}
        self.event_queue: asyncio.Queue = asyncio.Queue()
        self.dead_letter_queue: List[OasisEvent] = []
        self.stats = {
            "events_published": 0,
            "events_processed": 0,
            "events_failed": 0,
            "subscribers_count": 0
        }
        self.is_running = False
        self._worker_task: Optional[asyncio.Task] = None
        
    async def start(self):
        """Démarrer l'Event Bus"""
        if self.is_running:
            return
            
        self.is_running = True
        self._worker_task = asyncio.create_task(self._process_events())
        logger.info("Event Bus Oasis 2026 démarré")
        
    async def stop(self):
        """Arrêter l'Event Bus"""
        self.is_running = False
        if self._worker_task:
            self._worker_task.cancel()
            try:
                await self._worker_task
            except asyncio.CancelledError:
                pass
        logger.info("Event Bus Oasis 2026 arrêté")
    
    def subscribe(self, event_type: EventType, handler: Callable) -> str:
        """S'abonner à un type d'événement"""
        if event_type not in self.subscribers:
            self.subscribers[event_type] = []
        
        self.subscribers[event_type].append(handler)
        self.stats["subscribers_count"] += 1
        
        subscription_id = f"sub_{uuid.uuid4().hex[:8]}"
        logger.info(f"Nouvel abonnement {subscription_id} pour {event_type.value}")
        return subscription_id
    
    def unsubscribe(self, event_type: EventType, handler: Callable) -> bool:
        """Se désabonner d'un type d'événement"""
        if event_type in self.subscribers and handler in self.subscribers[event_type]:
            self.subscribers[event_type].remove(handler)
            self.stats["subscribers_count"] -= 1
            return True
        return False
    
    async def publish(self, event: OasisEvent) -> bool:
        """Publier un événement"""
        try:
            # Stockage cache pour replay/audit
            cache_key = f"event:{event.id}"
            self.cache.set(cache_key, event.to_dict(), ttl=3600)
            
            # Ajout à la queue de traitement
            await self.event_queue.put(event)
            self.stats["events_published"] += 1
            
            logger.info(f"Événement publié: {event.type.value} de {event.source_module}")
            return True
            
        except Exception as e:
            logger.error(f"Erreur publication événement: {e}")
            self.stats["events_failed"] += 1
            return False
    
    async def publish_quick(self, event_type: EventType, source_module: str, 
                          data: Dict[str, Any], target_modules: List[str] = None, 
                          priority: int = 1) -> bool:
        """Publication rapide d'événement"""
        event = OasisEvent(
            id=str(uuid.uuid4()),
            type=event_type,
            source_module=source_module,
            target_modules=target_modules or ["*"],
            data=data,
            timestamp=datetime.now(),
            priority=priority
        )
        return await self.publish(event)
    
    async def _process_events(self):
        """Worker de traitement des événements"""
        while self.is_running:
            try:
                # Récupération événement avec timeout
                event = await asyncio.wait_for(
                    self.event_queue.get(), 
                    timeout=1.0
                )
                
                await self._handle_event(event)
                self.stats["events_processed"] += 1
                
            except asyncio.TimeoutError:
                continue
            except Exception as e:
                logger.error(f"Erreur traitement événement: {e}")
                self.stats["events_failed"] += 1
    
    async def _handle_event(self, event: OasisEvent):
        """Traiter un événement"""
        try:
            # Vérifier expiration
            if event.expires_at and datetime.now() > event.expires_at:
                logger.warning(f"Événement expiré: {event.id}")
                return
            
            # Trouver les handlers
            handlers = self.subscribers.get(event.type, [])
            
            if not handlers:
                logger.debug(f"Aucun handler pour {event.type.value}")
                return
            
            # Exécuter tous les handlers
            for handler in handlers:
                try:
                    if asyncio.iscoroutinefunction(handler):
                        await handler(event)
                    else:
                        handler(event)
                        
                except Exception as e:
                    logger.error(f"Erreur handler {handler.__name__}: {e}")
                    
                    # Retry logic
                    if event.retry_count < event.max_retries:
                        event.retry_count += 1
                        await asyncio.sleep(2 ** event.retry_count)  # Backoff exponentiel
                        await self.event_queue.put(event)
                    else:
                        # Dead letter queue
                        self.dead_letter_queue.append(event)
                        logger.error(f"Événement {event.id} envoyé en DLQ après {event.max_retries} tentatives")
        
        except Exception as e:
            logger.error(f"Erreur critique traitement événement {event.id}: {e}")
    
    def get_stats(self) -> Dict[str, Any]:
        """Statistiques de l'Event Bus"""
        return {
            **self.stats,
            "cache_stats": self.cache.get_stats(),
            "queue_size": self.event_queue.qsize(),
            "dead_letter_queue_size": len(self.dead_letter_queue),
            "active_subscriptions": sum(len(handlers) for handlers in self.subscribers.values()),
            "is_running": self.is_running
        }
    
    def get_recent_events(self, limit: int = 100) -> List[Dict[str, Any]]:
        """Récupérer les événements récents du cache"""
        events = []
        try:
            # Pattern basique - dans un vrai Redis on utiliserait SCAN
            for i in range(limit):
                cache_key = f"event:recent:{i}"
                event_data = self.cache.get(cache_key)
                if event_data:
                    events.append(event_data)
        except Exception as e:
            logger.error(f"Erreur récupération événements récents: {e}")
        
        return events

# Exemples de handlers pour modules Oasis
class OasisEventHandlers:
    """Handlers d'événements pour modules Oasis 2026"""
    
    @staticmethod
    async def handle_sale_created(event: OasisEvent):
        """Handler vente créée - mise à jour stock et compta"""
        sale_data = event.data
        logger.info(f"Nouvelle vente: {sale_data.get('amount', 0)}€ - Client: {sale_data.get('client_name', 'N/A')}")
        
        # TODO: Déclencher mise à jour stock
        # TODO: Générer écriture comptable  
        # TODO: Alerter IA si seuil atteint
    
    @staticmethod 
    async def handle_stock_low(event: OasisEvent):
        """Handler stock faible - alertes et commandes auto"""
        stock_data = event.data
        product_name = stock_data.get('product_name', 'Produit inconnu')
        current_stock = stock_data.get('current_stock', 0)
        
        logger.warning(f"Stock faible: {product_name} - Reste: {current_stock}")
        
        # TODO: Générer alerte IA
        # TODO: Proposition commande fournisseur
        # TODO: Notification équipe achat
    
    @staticmethod
    async def handle_ai_insight_generated(event: OasisEvent):
        """Handler insight IA généré - diffusion aux utilisateurs"""
        insight_data = event.data
        insight_type = insight_data.get('type', 'general')
        insight_text = insight_data.get('insight', '')
        
        logger.info(f"Nouvel insight IA [{insight_type}]: {insight_text[:100]}...")
        
        # TODO: Sauvegarder en base
        # TODO: Notifier utilisateurs concernés
        # TODO: Intégrer au dashboard BI

# Instance globale Event Bus
event_bus = OasisEventBus()

# Fonctions utilitaires
async def setup_oasis_event_system():
    """Configuration initiale du système d'événements"""
    await event_bus.start()
    
    # Abonnements par défaut
    event_bus.subscribe(EventType.SALE_CREATED, OasisEventHandlers.handle_sale_created)
    event_bus.subscribe(EventType.STOCK_LOW, OasisEventHandlers.handle_stock_low) 
    event_bus.subscribe(EventType.AI_INSIGHT_GENERATED, OasisEventHandlers.handle_ai_insight_generated)
    
    logger.info("Système d'événements Oasis 2026 configuré")

async def publish_sale_event(sale_id: str, amount: float, client_name: str):
    """Publier événement vente - exemple d'usage"""
    await event_bus.publish_quick(
        event_type=EventType.SALE_CREATED,
        source_module="pos",
        data={
            "sale_id": sale_id,
            "amount": amount,
            "client_name": client_name,
            "timestamp": datetime.now().isoformat()
        },
        target_modules=["stock", "accounting", "ai_analytics"],
        priority=5
    )

if __name__ == "__main__":
    # Test du système
    async def test_event_system():
        print("🚀 Test Event Bus Oasis 2026")
        
        await setup_oasis_event_system()
        
        # Test publication événements
        await publish_sale_event("SALE-001", 1250.50, "Société ABC")
        
        await event_bus.publish_quick(
            event_type=EventType.STOCK_LOW,
            source_module="inventory",
            data={
                "product_name": "MacBook Pro M3",
                "product_id": "PROD-001",
                "current_stock": 2,
                "min_stock": 5
            },
            priority=8
        )
        
        # Attendre traitement
        await asyncio.sleep(2)
        
        # Afficher stats
        stats = event_bus.get_stats()
        print(f"📊 Stats Event Bus: {stats}")
        
        await event_bus.stop()
        print("✅ Test terminé")
    
    asyncio.run(test_event_system())