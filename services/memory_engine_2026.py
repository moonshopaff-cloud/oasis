#!/usr/bin/env python3
"""
OASIS MEMORY ENGINE 2026
========================
Moteur de mémoire et apprentissage pour personnalisation IA
Stockage préférences, contexte, habitudes utilisateur pour adaptation interface
"""

import asyncio
import json
import uuid
from datetime import datetime, timedelta
from typing import Dict, List, Any, Optional, Union
from dataclasses import dataclass, asdict
from enum import Enum
import logging
from pathlib import Path
import sqlite3
import aiosqlite

logger = logging.getLogger("oasis_memory_engine")

class MemoryType(Enum):
    """Types de mémoire Oasis"""
    USER_PREFERENCE = "user_preference"     # Préférences utilisateur
    USER_CONTEXT = "user_context"           # Contexte d'utilisation
    USER_HABIT = "user_habit"               # Habitudes comportementales
    SYSTEM_ADAPTATION = "system_adaptation" # Adaptations système
    AI_LEARNING = "ai_learning"             # Apprentissage IA
    INTERFACE_STATE = "interface_state"     # État interface
    WORKFLOW_PATTERN = "workflow_pattern"   # Patterns de workflow

class ConfidenceLevel(Enum):
    """Niveaux de confiance pour la mémoire"""
    LOW = 0.3
    MEDIUM = 0.6
    HIGH = 0.8
    VERY_HIGH = 0.95

@dataclass
class MemoryEntry:
    """Entrée de mémoire standardisée"""
    id: str
    user_id: str
    memory_type: MemoryType
    key: str
    value: Any
    context: Dict[str, Any]
    confidence: float
    frequency: int
    last_accessed: datetime
    created_at: datetime
    expires_at: Optional[datetime] = None
    metadata: Dict[str, Any] = None
    
    def to_dict(self) -> Dict[str, Any]:
        return {
            "id": self.id,
            "user_id": self.user_id,
            "memory_type": self.memory_type.value,
            "key": self.key,
            "value": json.dumps(self.value) if not isinstance(self.value, str) else self.value,
            "context": json.dumps(self.context),
            "confidence": self.confidence,
            "frequency": self.frequency,
            "last_accessed": self.last_accessed.isoformat(),
            "created_at": self.created_at.isoformat(),
            "expires_at": self.expires_at.isoformat() if self.expires_at else None,
            "metadata": json.dumps(self.metadata or {})
        }
    
    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> 'MemoryEntry':
        return cls(
            id=data["id"],
            user_id=data["user_id"],
            memory_type=MemoryType(data["memory_type"]),
            key=data["key"],
            value=json.loads(data["value"]) if data["value"].startswith(('[', '{')) else data["value"],
            context=json.loads(data["context"]),
            confidence=data["confidence"],
            frequency=data["frequency"],
            last_accessed=datetime.fromisoformat(data["last_accessed"]),
            created_at=datetime.fromisoformat(data["created_at"]),
            expires_at=datetime.fromisoformat(data["expires_at"]) if data["expires_at"] else None,
            metadata=json.loads(data["metadata"])
        )

class OasisMemoryEngine:
    """Moteur de mémoire principal Oasis 2026"""
    
    def __init__(self, db_path: str = "oasis_memory.db"):
        self.db_path = db_path
        self.learning_patterns = {}
        self.adaptation_rules = {}
        
    async def initialize(self):
        """Initialisation de la base de données mémoire"""
        async with aiosqlite.connect(self.db_path) as db:
            await db.execute("""
                CREATE TABLE IF NOT EXISTS memory_entries (
                    id TEXT PRIMARY KEY,
                    user_id TEXT NOT NULL,
                    memory_type TEXT NOT NULL,
                    key TEXT NOT NULL,
                    value TEXT NOT NULL,
                    context TEXT NOT NULL,
                    confidence REAL NOT NULL,
                    frequency INTEGER NOT NULL DEFAULT 1,
                    last_accessed TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    expires_at TEXT,
                    metadata TEXT,
                    UNIQUE(user_id, memory_type, key)
                )
            """)
            
            await db.execute("""
                CREATE INDEX IF NOT EXISTS idx_memory_user_type 
                ON memory_entries(user_id, memory_type)
            """)
            
            await db.execute("""
                CREATE INDEX IF NOT EXISTS idx_memory_confidence 
                ON memory_entries(confidence DESC)
            """)
            
            await db.commit()
            logger.info("Memory Engine initialisé")
    
    async def learn(self, user_id: str, memory_type: MemoryType, key: str, 
                   value: Any, context: Dict[str, Any] = None, 
                   confidence: float = 0.5) -> bool:
        """Apprendre une nouvelle information"""
        try:
            context = context or {}
            now = datetime.now()
            
            # Vérifier si existe déjà
            existing = await self.get_memory(user_id, memory_type, key)
            
            if existing:
                # Mise à jour avec renforcement
                new_confidence = min(0.95, existing.confidence + 0.1)
                new_frequency = existing.frequency + 1
                
                await self._update_memory(
                    existing.id, value, context, new_confidence, 
                    new_frequency, now
                )
            else:
                # Nouvelle entrée
                memory_entry = MemoryEntry(
                    id=str(uuid.uuid4()),
                    user_id=user_id,
                    memory_type=memory_type,
                    key=key,
                    value=value,
                    context=context,
                    confidence=confidence,
                    frequency=1,
                    last_accessed=now,
                    created_at=now
                )
                
                await self._store_memory(memory_entry)
            
            logger.debug(f"Apprentissage: {user_id} - {memory_type.value} - {key}")
            return True
            
        except Exception as e:
            logger.error(f"Erreur apprentissage: {e}")
            return False
    
    async def get_memory(self, user_id: str, memory_type: MemoryType, 
                        key: str) -> Optional[MemoryEntry]:
        """Récupérer une mémoire spécifique"""
        try:
            async with aiosqlite.connect(self.db_path) as db:
                cursor = await db.execute("""
                    SELECT * FROM memory_entries 
                    WHERE user_id = ? AND memory_type = ? AND key = ?
                    AND (expires_at IS NULL OR expires_at > ?)
                """, (user_id, memory_type.value, key, datetime.now().isoformat()))
                
                row = await cursor.fetchone()
                if row:
                    columns = [description[0] for description in cursor.description]
                    data = dict(zip(columns, row))
                    
                    # Mise à jour last_accessed
                    await db.execute("""
                        UPDATE memory_entries 
                        SET last_accessed = ?, frequency = frequency + 1
                        WHERE id = ?
                    """, (datetime.now().isoformat(), data["id"]))
                    await db.commit()
                    
                    return MemoryEntry.from_dict(data)
                
                return None
                
        except Exception as e:
            logger.error(f"Erreur récupération mémoire: {e}")
            return None
    
    async def get_user_memories(self, user_id: str, 
                               memory_type: Optional[MemoryType] = None,
                               limit: int = 100) -> List[MemoryEntry]:
        """Récupérer toutes les mémoires d'un utilisateur"""
        try:
            async with aiosqlite.connect(self.db_path) as db:
                if memory_type:
                    cursor = await db.execute("""
                        SELECT * FROM memory_entries 
                        WHERE user_id = ? AND memory_type = ?
                        AND (expires_at IS NULL OR expires_at > ?)
                        ORDER BY confidence DESC, frequency DESC
                        LIMIT ?
                    """, (user_id, memory_type.value, datetime.now().isoformat(), limit))
                else:
                    cursor = await db.execute("""
                        SELECT * FROM memory_entries 
                        WHERE user_id = ?
                        AND (expires_at IS NULL OR expires_at > ?)
                        ORDER BY confidence DESC, frequency DESC
                        LIMIT ?
                    """, (user_id, datetime.now().isoformat(), limit))
                
                rows = await cursor.fetchall()
                columns = [description[0] for description in cursor.description]
                
                memories = []
                for row in rows:
                    data = dict(zip(columns, row))
                    memories.append(MemoryEntry.from_dict(data))
                
                return memories
                
        except Exception as e:
            logger.error(f"Erreur récupération mémoires utilisateur: {e}")
            return []
    
    async def adapt_interface(self, user_id: str) -> Dict[str, Any]:
        """Adaptation de l'interface basée sur la mémoire utilisateur"""
        adaptations = {
            "theme": "auto",
            "layout": "default",
            "shortcuts": [],
            "hidden_modules": [],
            "preferred_modules": [],
            "dashboard_widgets": [],
            "ai_suggestions": True,
            "notifications": "moderate"
        }
        
        try:
            # Récupérer préférences interface
            preferences = await self.get_user_memories(
                user_id, MemoryType.USER_PREFERENCE
            )
            
            for pref in preferences:
                if pref.key == "theme" and pref.confidence > 0.7:
                    adaptations["theme"] = pref.value
                elif pref.key == "layout" and pref.confidence > 0.6:
                    adaptations["layout"] = pref.value
                elif pref.key == "notifications" and pref.confidence > 0.5:
                    adaptations["notifications"] = pref.value
            
            # Récupérer habitudes d'usage
            habits = await self.get_user_memories(
                user_id, MemoryType.USER_HABIT
            )
            
            module_usage = {}
            for habit in habits:
                if habit.key.startswith("module_usage_"):
                    module_name = habit.key.replace("module_usage_", "")
                    module_usage[module_name] = habit.frequency
            
            # Modules préférés (top 5)
            if module_usage:
                sorted_modules = sorted(module_usage.items(), 
                                      key=lambda x: x[1], reverse=True)
                adaptations["preferred_modules"] = [m[0] for m in sorted_modules[:5]]
            
            # Adaptation IA
            ai_preferences = await self.get_memory(
                user_id, MemoryType.AI_LEARNING, "assistance_level"
            )
            if ai_preferences and ai_preferences.confidence > 0.6:
                adaptations["ai_suggestions"] = ai_preferences.value
            
            logger.info(f"Interface adaptée pour {user_id}: {len(adaptations)} paramètres")
            return adaptations
            
        except Exception as e:
            logger.error(f"Erreur adaptation interface: {e}")
            return adaptations
    
    async def learn_user_pattern(self, user_id: str, action: str, 
                                context: Dict[str, Any]):
        """Apprendre un pattern d'utilisation"""
        try:
            # Analyse temporelle
            now = datetime.now()
            time_key = f"action_{action}_time"
            await self.learn(
                user_id, MemoryType.USER_HABIT, time_key,
                {"hour": now.hour, "day_of_week": now.weekday()},
                context, confidence=0.4
            )
            
            # Fréquence d'usage
            usage_key = f"module_usage_{context.get('module', 'unknown')}"
            await self.learn(
                user_id, MemoryType.USER_HABIT, usage_key,
                action, context, confidence=0.6
            )
            
            # Pattern de workflow
            if "previous_action" in context:
                workflow_key = f"workflow_{context['previous_action']}_to_{action}"
                await self.learn(
                    user_id, MemoryType.WORKFLOW_PATTERN, workflow_key,
                    {"sequence": [context["previous_action"], action]},
                    context, confidence=0.5
                )
            
        except Exception as e:
            logger.error(f"Erreur apprentissage pattern: {e}")
    
    async def get_ai_suggestions(self, user_id: str, current_context: Dict[str, Any]) -> List[Dict[str, Any]]:
        """Générer suggestions IA basées sur la mémoire"""
        suggestions = []
        
        try:
            # Suggestions basées sur les habitudes
            habits = await self.get_user_memories(user_id, MemoryType.USER_HABIT, limit=20)
            
            current_hour = datetime.now().hour
            current_day = datetime.now().weekday()
            
            for habit in habits:
                if habit.confidence > 0.6 and habit.frequency > 3:
                    if habit.key.startswith("action_") and "_time" in habit.key:
                        time_data = habit.value
                        if (abs(time_data.get("hour", 0) - current_hour) <= 1 and
                            time_data.get("day_of_week") == current_day):
                            
                            action_name = habit.key.replace("action_", "").replace("_time", "")
                            suggestions.append({
                                "type": "temporal_suggestion",
                                "action": action_name,
                                "reason": f"Vous utilisez souvent {action_name} à cette heure",
                                "confidence": habit.confidence,
                                "priority": habit.frequency
                            })
            
            # Suggestions de workflow
            workflows = await self.get_user_memories(user_id, MemoryType.WORKFLOW_PATTERN, limit=10)
            current_action = current_context.get("current_action")
            
            if current_action:
                for workflow in workflows:
                    if workflow.confidence > 0.5:
                        sequence = workflow.value.get("sequence", [])
                        if len(sequence) >= 2 and sequence[0] == current_action:
                            suggestions.append({
                                "type": "workflow_suggestion", 
                                "next_action": sequence[1],
                                "reason": f"Après {current_action}, vous utilisez souvent {sequence[1]}",
                                "confidence": workflow.confidence,
                                "priority": workflow.frequency
                            })
            
            # Tri par priorité et confiance
            suggestions.sort(key=lambda x: (x["priority"], x["confidence"]), reverse=True)
            return suggestions[:5]  # Top 5
            
        except Exception as e:
            logger.error(f"Erreur génération suggestions: {e}")
            return []
    
    async def _store_memory(self, memory: MemoryEntry):
        """Stocker une entrée mémoire"""
        async with aiosqlite.connect(self.db_path) as db:
            data = memory.to_dict()
            await db.execute("""
                INSERT OR REPLACE INTO memory_entries 
                (id, user_id, memory_type, key, value, context, confidence, 
                 frequency, last_accessed, created_at, expires_at, metadata)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """, tuple(data.values()))
            await db.commit()
    
    async def _update_memory(self, memory_id: str, value: Any, context: Dict[str, Any],
                           confidence: float, frequency: int, last_accessed: datetime):
        """Mettre à jour une entrée mémoire"""
        async with aiosqlite.connect(self.db_path) as db:
            await db.execute("""
                UPDATE memory_entries 
                SET value = ?, context = ?, confidence = ?, 
                    frequency = ?, last_accessed = ?
                WHERE id = ?
            """, (
                json.dumps(value) if not isinstance(value, str) else value,
                json.dumps(context),
                confidence,
                frequency,
                last_accessed.isoformat(),
                memory_id
            ))
            await db.commit()
    
    async def cleanup_expired_memories(self) -> int:
        """Nettoyer les mémoires expirées"""
        try:
            async with aiosqlite.connect(self.db_path) as db:
                cursor = await db.execute("""
                    DELETE FROM memory_entries 
                    WHERE expires_at IS NOT NULL AND expires_at < ?
                """, (datetime.now().isoformat(),))
                
                await db.commit()
                count = cursor.rowcount
                logger.info(f"Nettoyage: {count} mémoires expirées supprimées")
                return count
                
        except Exception as e:
            logger.error(f"Erreur nettoyage mémoires: {e}")
            return 0
    
    async def get_memory_stats(self, user_id: Optional[str] = None) -> Dict[str, Any]:
        """Statistiques de la mémoire"""
        try:
            async with aiosqlite.connect(self.db_path) as db:
                # Statistiques globales ou par utilisateur
                if user_id:
                    cursor = await db.execute("""
                        SELECT memory_type, COUNT(*) as count,
                               AVG(confidence) as avg_confidence,
                               AVG(frequency) as avg_frequency
                        FROM memory_entries 
                        WHERE user_id = ?
                        GROUP BY memory_type
                    """, (user_id,))
                else:
                    cursor = await db.execute("""
                        SELECT memory_type, COUNT(*) as count,
                               AVG(confidence) as avg_confidence,
                               AVG(frequency) as avg_frequency
                        FROM memory_entries 
                        GROUP BY memory_type
                    """)
                
                stats_by_type = {}
                rows = await cursor.fetchall()
                
                for row in rows:
                    stats_by_type[row[0]] = {
                        "count": row[1],
                        "avg_confidence": round(row[2], 3),
                        "avg_frequency": round(row[3], 2)
                    }
                
                # Stats totales
                total_cursor = await db.execute("""
                    SELECT COUNT(*) as total,
                           AVG(confidence) as global_avg_confidence
                    FROM memory_entries
                """ + (f" WHERE user_id = '{user_id}'" if user_id else ""))
                
                total_row = await total_cursor.fetchone()
                
                return {
                    "user_id": user_id,
                    "total_memories": total_row[0],
                    "global_avg_confidence": round(total_row[1] or 0, 3),
                    "by_type": stats_by_type,
                    "timestamp": datetime.now().isoformat()
                }
                
        except Exception as e:
            logger.error(f"Erreur stats mémoire: {e}")
            return {}

# Instance globale Memory Engine
memory_engine = OasisMemoryEngine()

# Fonctions utilitaires
async def learn_user_preference(user_id: str, preference_key: str, value: Any, 
                               confidence: float = 0.8):
    """Apprendre une préférence utilisateur"""
    await memory_engine.learn(
        user_id, MemoryType.USER_PREFERENCE, preference_key, 
        value, {"source": "user_setting"}, confidence
    )

async def track_user_action(user_id: str, action: str, module: str, 
                          previous_action: str = None):
    """Tracker une action utilisateur pour apprentissage"""
    context = {
        "module": module,
        "timestamp": datetime.now().isoformat()
    }
    if previous_action:
        context["previous_action"] = previous_action
    
    await memory_engine.learn_user_pattern(user_id, action, context)

if __name__ == "__main__":
    # Tests du Memory Engine
    async def test_memory_engine():
        print("🧠 Test Memory Engine Oasis 2026")
        
        await memory_engine.initialize()
        
        user_id = "user_test_001"
        
        # Test apprentissage préférences
        await learn_user_preference(user_id, "theme", "dark", 0.9)
        await learn_user_preference(user_id, "language", "fr", 0.95)
        await learn_user_preference(user_id, "notifications", "minimal", 0.7)
        
        # Test patterns d'usage
        await track_user_action(user_id, "view_dashboard", "dashboard")
        await track_user_action(user_id, "create_invoice", "invoicing", "view_dashboard")
        await track_user_action(user_id, "send_email", "communication", "create_invoice")
        
        # Adaptation interface
        adaptations = await memory_engine.adapt_interface(user_id)
        print(f"📱 Adaptations interface: {adaptations}")
        
        # Suggestions IA
        suggestions = await memory_engine.get_ai_suggestions(
            user_id, {"current_action": "view_dashboard"}
        )
        print(f"🤖 Suggestions IA: {suggestions}")
        
        # Stats
        stats = await memory_engine.get_memory_stats(user_id)
        print(f"📊 Stats mémoire: {stats}")
        
        print("✅ Tests Memory Engine terminés")
    
    asyncio.run(test_memory_engine())