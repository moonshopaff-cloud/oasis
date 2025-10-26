# 🏗️ PLAN D'IMPLÉMENTATION OASIS 2026 - PHASE 1
*Infrastructure & Stabilisation*

## 🎯 OBJECTIFS PHASE 1 (Semaines 1-2)

### Résultats Attendus
- ✅ Service IA stable et intégré au frontend
- ✅ Architecture modulaire avec bus d'événements
- ✅ Nouveau pricing TTC en production
- ✅ Cache Redis et optimisations performance

---

## 📋 TÂCHES DÉTAILLÉES

### 1. Stabilisation Service IA (Priorité 🔴)

#### Problème Identifié
- Service FastAPI démarre mais s'arrête lors des tests HTTP
- Instabilité empêche intégration frontend Flutter
- Endpoints fonctionnels mais pas persistants

#### Actions Correctives
```python
# 1.1 Debug et correction app.py
- Ajouter gestion erreurs robuste
- Implémenter graceful shutdown
- Corriger gestion processus uvicorn
- Ajouter logging détaillé
```

```python
# 1.2 Intégration Flutter
- Créer AIServiceProvider dans Flutter
- Ajouter endpoints dans services/
- Tester connexion HTTP stable
- Implémenter retry logic
```

```python
# 1.3 Monitoring santé service
- Health check endpoint amélioré
- Metrics Prometheus intégrées
- Auto-restart en cas de crash
- Logs structurés JSON
```

### 2. Architecture Bus d'Événements

#### Conception Modulaire
```yaml
# 2.1 Event Bus Design
Events:
  - module.activated
  - module.deactivated
  - user.action
  - data.changed
  - automation.triggered
  
Publishers:
  - Frontend Flutter
  - Backend Supabase
  - Service IA
  - Modules métier
  
Subscribers:
  - Autres modules
  - IA Agents
  - Logging system
  - Analytics
```

#### Implémentation Technique
```sql
-- 2.2 Tables événements
CREATE TABLE IF NOT EXISTS public.event_bus (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  event_type text NOT NULL,
  source_module text NOT NULL,
  target_modules text[], 
  payload jsonb NOT NULL,
  metadata jsonb DEFAULT '{}',
  created_at timestamptz DEFAULT now(),
  processed_at timestamptz,
  status text DEFAULT 'pending'
);

-- Index pour performance
CREATE INDEX idx_event_bus_type_status ON public.event_bus(event_type, status);
CREATE INDEX idx_event_bus_created_at ON public.event_bus(created_at);
```

```typescript
// 2.3 Edge Function event processor
export async function processEventBus(event: EventBusMessage) {
  const { event_type, payload, target_modules } = event;
  
  // Route vers modules concernés
  for (const module of target_modules) {
    await routeToModule(module, event_type, payload);
  }
  
  // Log et analytics
  await logEvent(event);
}
```

### 3. Nouveau Pricing TTC 2026

#### Migration Business Model
```sql
-- 3.1 Nouveaux plans tarifaires TTC
DELETE FROM public.pricing_plans;

INSERT INTO public.pricing_plans (
  plan_code, plan_name, plan_description, 
  price_monthly, price_yearly, max_users, max_storage_mb,
  included_modules, features, display_order
) VALUES
  ('core', 'Core', 'Gratuit - Fonctionnalités essentielles', 
   0, 0, 3, 1024,
   '["org_identity", "catalog_basic", "clients_basic"]'::jsonb,
   '["5 modules de base", "1 GB stockage", "Support communautaire"]'::jsonb, 1),
   
  ('starter', 'Starter', 'TPE - IA et modules essentiels',
   18, 195, 5, 5120,
   '["pos", "invoicing", "catalog", "clients", "ai_copilot"]'::jsonb,
   '["15 modules inclus", "IA + RAG", "5 GB stockage", "Support email"]'::jsonb, 2),
   
  ('business', 'Business', 'PME - Modules avancés + IA',
   47, 508, 15, 25600,
   '[]'::jsonb,
   '["35 modules inclus", "IA + Agents", "25 GB stockage", "Support prioritaire"]'::jsonb, 3),
   
  ('pro', 'Pro', 'Grandes PME - Autopilot V2',
   71, 767, 50, 102400,
   '[]'::jsonb, 
   '["55 modules inclus", "Autopilot V2", "100 GB stockage", "Support téléphone"]'::jsonb, 4),
   
  ('corporate', 'Corporate', 'Entreprises - IA personnalisée',
   107, 1156, -1, 512000,
   '[]'::jsonb,
   '["Modules illimités", "Custom AI Builder", "500 GB stockage", "Support dédié"]'::jsonb, 5),
   
  ('dedicated', 'Dedicated', 'Groupes - Infrastructure dédiée',
   155, 1674, -1, 2097152,
   '[]'::jsonb,
   '["Infrastructure dédiée", "Private Cloud", "2 TB stockage", "Support 24/7 Premium"]'::jsonb, 6);
```

#### Frontend Flutter Updates
```dart
// 3.2 Mise à jour pricing dans Flutter
class PricingPlan2026 {
  final String code;
  final String name;
  final String description;
  final int priceMonthly; // Prix TTC en centimes
  final int priceYearly;
  final int maxUsers;
  final int maxStorageMb;
  final List<String> includedModules;
  final List<String> features;
  final int displayOrder;
}

// Provider mis à jour
final pricingPlans2026Provider = FutureProvider<List<PricingPlan2026>>((ref) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from('pricing_plans')
      .select()
      .order('display_order');
  
  return response.map((json) => PricingPlan2026.fromJson(json)).toList();
});
```

### 4. Cache Redis & Performance

#### Infrastructure Cache
```yaml
# 4.1 docker-compose.yml - Ajout Redis
services:
  redis:
    image: redis:7-alpine
    restart: unless-stopped
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    command: redis-server --appendonly yes
    
volumes:
  redis_data:
```

```python
# 4.2 Cache service Python
import redis
import json
from typing import Optional, Any
from datetime import timedelta

class CacheService:
    def __init__(self, redis_url: str = "redis://localhost:6379"):
        self.redis = redis.from_url(redis_url)
    
    async def get(self, key: str) -> Optional[Any]:
        value = await self.redis.get(key)
        return json.loads(value) if value else None
    
    async def set(self, key: str, value: Any, ttl: timedelta = timedelta(hours=1)):
        await self.redis.setex(key, int(ttl.total_seconds()), json.dumps(value))
    
    async def invalidate_pattern(self, pattern: str):
        keys = await self.redis.keys(pattern)
        if keys:
            await self.redis.delete(*keys)
```

#### Optimisations Frontend
```dart
// 4.3 Cache Flutter avec SharedPreferences + Memory
class CacheManager {
  static final _memoryCache = <String, dynamic>{};
  static SharedPreferences? _prefs;
  
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  static T? get<T>(String key) {
    // Try memory first
    if (_memoryCache.containsKey(key)) {
      return _memoryCache[key] as T?;
    }
    
    // Fallback to persistent storage
    final stored = _prefs?.getString(key);
    if (stored != null) {
      final value = jsonDecode(stored);
      _memoryCache[key] = value; // Cache in memory
      return value as T?;
    }
    
    return null;
  }
  
  static Future<void> set<T>(String key, T value, {Duration? ttl}) async {
    _memoryCache[key] = value;
    await _prefs?.setString(key, jsonEncode(value));
    
    // Auto-expire from memory cache
    if (ttl != null) {
      Timer(ttl, () => _memoryCache.remove(key));
    }
  }
}
```

---

## 📊 MÉTRIQUES DE SUCCÈS PHASE 1

### Stabilité Service IA
- ✅ Uptime > 99% sur tests 24h
- ✅ Réponse < 500ms pour tous endpoints
- ✅ 0 crash lors de charge 100 requêtes/min
- ✅ Intégration Flutter fonctionnelle

### Performance Cache
- ✅ Temps chargement pages < 300ms
- ✅ Hit rate cache > 80%
- ✅ Réduction requêtes DB -60%
- ✅ UI fluide 60 FPS confirmé

### Business Model
- ✅ 6 plans TTC configurés en DB
- ✅ Frontend pricing mis à jour
- ✅ Tests checkout fonctionnels
- ✅ Migration utilisateurs existants

### Architecture
- ✅ Event bus opérationnel
- ✅ 3+ modules communicants
- ✅ Logs événements structurés
- ✅ Monitoring Redis actif

---

## 🔧 OUTILS & TECHNOLOGIES

### Développement
- **VS Code** : Extensions Flutter, Python, Docker
- **Docker Desktop** : Containers locaux
- **Redis Insight** : Monitoring cache
- **Postman** : Tests API IA

### Monitoring
- **Grafana** : Dashboards métriques
- **Prometheus** : Collection métriques
- **Logs** : Structured JSON logging
- **Health checks** : Endpoints monitoring

### Tests
- **Flutter Test** : Tests widgets
- **Pytest** : Tests service IA
- **k6** : Tests charge
- **Supabase CLI** : Tests migrations

---

## 📅 PLANNING DÉTAILLÉ

### Semaine 1 : Stabilisation & Cache

| Jour | Tâches | Responsable | Validation |
|------|--------|-------------|------------|
| J1 | Debug service IA, correction HTTP | Dev Backend | Tests 100 req/min |
| J2 | Intégration Flutter ↔ IA | Dev Frontend | UI appels IA OK |
| J3 | Setup Redis, cache service | Dev Backend | Cache hit rate > 80% |
| J4 | Cache Flutter, optimisations | Dev Frontend | Pages < 300ms |
| J5 | Tests stabilité, monitoring | QA | Uptime 99% confirmé |

### Semaine 2 : Architecture & Business

| Jour | Tâches | Responsable | Validation |
|------|--------|-------------|------------|
| J1 | Event bus design, tables | Architect | Schema validé |
| J2 | Event bus implémentation | Dev Backend | 3 modules connectés |
| J3 | Nouveau pricing TTC | Dev Full Stack | 6 plans en prod |
| J4 | Migration données, tests | Dev + QA | Checkout fonctionnel |
| J5 | Documentation, formation | Tech Lead | Équipe formée |

---

## 🚨 RISQUES & MITIGATION

### Risques Techniques
| Risque | Impact | Probabilité | Mitigation |
|--------|--------|-------------|------------|
| Service IA instable | 🔴 Haut | Moyen | Debug prioritaire, fallback mock |
| Performance cache | 🟡 Moyen | Faible | Tests charge, tuning Redis |
| Migration pricing | 🟡 Moyen | Faible | Rollback plan, tests A/B |

### Risques Business
| Risque | Impact | Probabilité | Mitigation |
|--------|--------|-------------|------------|
| Résistance prix TTC | 🟡 Moyen | Moyen | Communication valeur, migration douce |
| Adoption Event Bus | 🟡 Moyen | Faible | Formation équipe, documentation |

---

## ✅ VALIDATION & DÉPLOIEMENT

### Critères de Validation Phase 1
- [ ] Service IA stable 99% uptime 24h
- [ ] Cache Redis opérationnel avec hit rate > 80%
- [ ] Event bus fonctionnel avec 3+ modules
- [ ] Pricing TTC en production avec tests OK
- [ ] Performance < 300ms partout
- [ ] Documentation technique complète

### Process Déploiement
1. **Tests locaux** : Validation sur environnement dev
2. **Staging** : Tests sur données de production
3. **Migration** : Backup + migration progressive
4. **Monitoring** : Surveillance 48h post-déploiement
5. **Rollback** : Plan retour si problèmes critiques

---

*Phase 1 complétée = Fondations solides pour Oasis 2026*