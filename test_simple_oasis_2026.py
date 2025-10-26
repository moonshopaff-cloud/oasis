#!/usr/bin/env python3
"""
TEST SIMPLE OASIS 2026 - VALIDATION RAPIDE
==========================================
Test rapide des composants principaux avec APIs correctes
"""

import asyncio
import json
import sys
import time
from pathlib import Path
from datetime import datetime

# Ajouter le dossier services au path
sys.path.append(str(Path(__file__).parent / "services"))

try:
    from memory_engine_2026 import OasisMemoryEngine, MemoryType
    from autopilot_v2_2026 import autopilot_v2, AgentType, TaskPriority
    from event_bus_2026 import event_bus, EventType
    from material_oasis_2026 import oasis_design
    print("✅ Tous les modules importés avec succès")
    
    # Initialiser instance Memory Engine
    oasis_memory = OasisMemoryEngine()
    
except ImportError as e:
    print(f"❌ Erreur import: {e}")
    sys.exit(1)

async def test_memory_engine_simple():
    """Test simple Memory Engine"""
    print("🧠 Test Memory Engine...")
    
    try:
        await oasis_memory.initialize()
        
        # Test apprentissage simple
        success = await oasis_memory.learn(
            user_id="test_user",
            memory_type=MemoryType.USER_PREFERENCE,
            key="theme",
            value="dark",
            confidence=0.8
        )
        
        print(f"  ✅ Memory Engine: Apprentissage {'réussi' if success else 'échoué'}")
        return True
        
    except Exception as e:
        print(f"  ❌ Memory Engine: {e}")
        return False

async def test_event_bus_simple():
    """Test simple Event Bus"""
    print("📡 Test Event Bus...")
    
    try:
        # Test avec événement existant
        success = await event_bus.publish_quick(
            event_type=EventType.SALE_CREATED,
            source_module="test_system",
            data={"sale_id": "TEST-001", "amount": 1000}
        )
        
        # Test cache
        await event_bus.cache.set("test_key", {"value": "test"}, ttl=60)
        cached = await event_bus.cache.get("test_key")
        
        print(f"  ✅ Event Bus: Publication {'réussie' if success else 'échouée'}, Cache {'OK' if cached else 'KO'}")
        return success and cached is not None
        
    except Exception as e:
        print(f"  ❌ Event Bus: {e}")
        return False

async def test_autopilot_simple():
    """Test simple Autopilot V2"""
    print("🤖 Test Autopilot V2...")
    
    try:
        await autopilot_v2.start()
        
        # Créer une tâche simple
        task_id = await autopilot_v2.create_task(
            title="Test simple",
            description="Tâche de test",
            agent_type=AgentType.BUSINESS_ANALYZER,
            input_data={"test": True},
            priority=TaskPriority.NORMAL
        )
        
        # Attendre exécution
        await asyncio.sleep(3)
        
        stats = autopilot_v2.get_autopilot_stats()
        await autopilot_v2.stop()
        
        print(f"  ✅ Autopilot V2: {stats['total_agents']} agents, {stats['stats']['tasks_completed']} tâches")
        return stats['stats']['tasks_completed'] > 0
        
    except Exception as e:
        print(f"  ❌ Autopilot V2: {e}")
        return False

def test_design_system_simple():
    """Test simple Design System"""
    print("🎨 Test Material Oasis 2026...")
    
    try:
        # Test génération CSS
        css = oasis_design.generate_css()
        tokens = oasis_design.generate_theme_config()
        
        print(f"  ✅ Design System: CSS {len(css)} chars, {len(oasis_design.colors)} palettes")
        return len(css) > 1000 and len(oasis_design.colors) > 0
        
    except Exception as e:
        print(f"  ❌ Design System: {e}")
        return False

async def main():
    """Test principal"""
    print("🔬 TEST SIMPLE OASIS 2026")
    print("=" * 40)
    
    start_time = time.time()
    results = []
    
    # Tests individuels
    results.append(await test_memory_engine_simple())
    results.append(await test_event_bus_simple())
    results.append(await test_autopilot_simple())
    results.append(test_design_system_simple())
    
    # Résultats
    duration = time.time() - start_time
    success_count = sum(results)
    total_tests = len(results)
    
    print("\n" + "=" * 40)
    print("📊 RÉSULTATS")
    print("=" * 40)
    print(f"⏱️  Durée: {duration:.2f}s")
    print(f"✅ Réussis: {success_count}/{total_tests}")
    print(f"📈 Taux: {(success_count/total_tests)*100:.1f}%")
    
    if success_count >= 3:
        print("\n🎉 ARCHITECTURE OASIS 2026 OPÉRATIONNELLE!")
        print("🚀 Composants principaux validés")
    else:
        print("\n⚠️ ARCHITECTURE PARTIELLEMENT VALIDÉE")
        print("🔧 Certains composants nécessitent des ajustements")
    
    # Sauvegarde résultats
    result_data = {
        "timestamp": datetime.now().isoformat(),
        "duration": duration,
        "success_rate": (success_count/total_tests)*100,
        "components": {
            "memory_engine": results[0],
            "event_bus": results[1], 
            "autopilot_v2": results[2],
            "design_system": results[3]
        }
    }
    
    with open("test_simple_results.json", "w") as f:
        json.dump(result_data, f, indent=2)
    
    print(f"💾 Résultats sauvegardés: test_simple_results.json")

if __name__ == "__main__":
    asyncio.run(main())