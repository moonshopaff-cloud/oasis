# OASIS Finisher v2026.1 - Guide Complet

## 📋 Vue d'ensemble

Le script **OASIS Finisher** complète l'installation du pack IA en sécurisant `ai_proxy`, en intégrant le service IA au frontend Flutter, et en déployant en staging.

## 🎯 Objectifs

1. **Sécuriser ai_proxy**: JWT verification + CORS whitelist + import_map
2. **Intégrer Flutter**: Service IA + appels depuis le frontend
3. **Tests complets**: Deno + Flutter + smoke tests
4. **Déploiement**: Push migrations + deploy edge function
5. **Validation**: Rapport de santé complet

## 📁 Fichiers

### Script principal

```
scripts/
└── oasis_finisher.bat          # Script Windows complet (8 étapes)
```

### Documentation

```
AI_PROXY_IMPROVEMENTS.md         # Guide d'amélioration ai_proxy
OASIS_FINISHER_README.md         # Ce fichier
```

## 🚀 Installation

### Prérequis

**Obligatoires:**
- ✅ AI Pack installé (voir `OASIS_AI_PACK_README.md`)
- ✅ Supabase local running (`supabase status`)
- ✅ PostgreSQL accessible (127.0.0.1:54322)
- ✅ Git initialisé

**Optionnels:**
- ⚠️ Deno (pour tests edge)
- ⚠️ Flutter SDK (pour build web)
- ⚠️ Supabase project linked (pour deploy staging)

### Exécution

```batch
REM Depuis la racine du projet OASIS
scripts\oasis_finisher.bat
```

## 📝 Étapes détaillées

### [1/8] Sécurisation ai_proxy

**Actions:**
- Crée `supabase/functions/ai_proxy/supabase.toml` avec `verify_jwt = true`
- Vérifie `import_map.json` (créé par AI pack)
- Logs améliorés

**Résultat:**
```toml
[functions.ai_proxy]
verify_jwt = true
import_map = "./import_map.json"
```

### [2/8] Migrations SQL

**Actions:**
- Démarre Supabase si nécessaire
- Push toutes les migrations avec `--include-all`
- Vérifie tables `org_ai_quota` et `ai_calls_log`

**Commande:**
```batch
supabase db push --include-all
```

### [3/8] Tests Deno

**Actions:**
- Configure `EDGE_AI_PROXY_URL`
- Exécute tests si Deno disponible
- Tests OPTIONS, POST sans auth, etc.

**Commande:**
```batch
cd supabase\functions\ai_proxy
deno test --allow-net --allow-env --allow-read tests\ai_proxy_test.ts
```

**Tests exécutés:**
1. OPTIONS CORS headers
2. POST sans JWT → 401
3. POST avec body invalide → 400
4. POST sans module/action → 400
5. POST avec IA désactivée → 403
6. Tracking latence

### [4/8] Intégration Flutter

**Actions:**
- Crée `frontend_flutter/lib/services/ai_service.dart`
- Service pour appeler ai_proxy depuis Flutter
- Gestion erreurs (403, 429, 402)

**Fichier créé:**
```dart
class AiService {
  final String proxyUrl;
  final String jwt;

  Future<Map<String, dynamic>> callAction({
    required String module,
    required String action,
    Map<String, dynamic>? payload,
  }) async {
    // Appel HTTP à ai_proxy
    // Gestion quota exceeded, IA disabled, etc.
  }
}
```

**Usage:**
```dart
final aiService = AiService(
  proxyUrl: '$SUPABASE_URL/functions/v1/ai_proxy',
  jwt: userJWT,
);

final result = await aiService.callAction(
  module: 'chat',
  action: 'complete',
  payload: {'message': 'Hello!'},
);
```

### [5/8] Build Flutter

**Actions:**
- `flutter pub get`
- `flutter analyze`
- `flutter test --coverage`
- `flutter build web --release`

**Résultat:**
```
frontend_flutter/build/web/
├── index.html
├── main.dart.js
└── ...
```

### [6/8] Déploiement staging

**Actions:**
- Vérifie si project linked
- Deploy `ai_proxy` function
- Affiche instructions pour configurer variables d'environnement

**Commande:**
```batch
supabase functions deploy ai_proxy
```

**Variables à configurer:**
```bash
AI_BASE_URL=http://localhost:8085
IA_FEATURE_ENABLED=false
CORS_ALLOW_ORIGIN=https://staging.votredomaine.com
```

### [7/8] Rapport de validation

**Actions:**
- Vérifie tables SQL
- Test OPTIONS endpoint
- Test POST sans auth
- Affiche status quota

**Tests effectués:**
```batch
# Database
SELECT table_name FROM information_schema.tables
WHERE table_name IN ('org_ai_quota', 'ai_calls_log');

# Edge function
curl -X OPTIONS http://127.0.0.1:54321/functions/v1/ai_proxy
curl -X POST http://127.0.0.1:54321/functions/v1/ai_proxy

# Quota
SELECT org_id, monthly_quota, used_this_month
FROM org_ai_quota LIMIT 3;
```

### [8/8] Commit Git

**Actions:**
- Git add nouveaux fichiers
- Commit avec message descriptif
- Skip si pas de changements

**Fichiers committé:**
- `supabase/functions/ai_proxy/supabase.toml`
- `supabase/functions/ai_proxy/import_map.json`
- `frontend_flutter/lib/services/ai_service.dart`

## ✅ Vérification post-installation

### 1. Vérifier tables SQL

```batch
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c ^
  "SELECT COUNT(*) FROM org_ai_quota;"

psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c ^
  "SELECT COUNT(*) FROM ai_calls_log;"
```

### 2. Tester ai_proxy OPTIONS

```batch
curl -i -X OPTIONS http://127.0.0.1:54321/functions/v1/ai_proxy
```

Attendu:
```
HTTP/1.1 204 No Content
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: POST, OPTIONS
Access-Control-Allow-Headers: authorization, content-type, x-client-info, apikey
```

### 3. Tester ai_proxy POST (sans auth)

```batch
curl -i -X POST http://127.0.0.1:54321/functions/v1/ai_proxy ^
  -H "Content-Type: application/json" ^
  -d "{\"module\":\"test\",\"action\":\"ping\"}"
```

Attendu:
```json
HTTP/1.1 401 Unauthorized
{
  "ok": false,
  "reason": "missing_auth",
  "meta": { "latency_ms": 12 }
}
```

### 4. Vérifier build Flutter

```batch
dir frontend_flutter\build\web\index.html
```

### 5. Vérifier AiService

```batch
type frontend_flutter\lib\services\ai_service.dart
```

## 🔧 Améliorations ai_proxy

Pour améliorer davantage `ai_proxy`, consultez:

📄 **AI_PROXY_IMPROVEMENTS.md**

Contient:
- Helper CORS amélioré
- Gestionnaire OPTIONS
- Wrapper réponses JSON
- Variables d'environnement
- Tests complets
- Monitoring
- Dépannage

### Application rapide

1. Lire `AI_PROXY_IMPROVEMENTS.md`
2. Modifier `supabase/functions/ai_proxy/index.ts`:
   - Ajouter `corsResponse()` helper
   - Ajouter `jsonResponse()` helper
   - Gérer OPTIONS en premier
   - Remplacer tous les `new Response()` par `corsResponse()`
3. Tester localement
4. Déployer

## 📊 Configuration Variables d'Environnement

### Local (Development)

Les variables par défaut suffisent pour le local.

### Staging

Dans Supabase Dashboard > Edge Functions > ai_proxy > Environment:

```bash
# Service IA staging
AI_BASE_URL=https://ai-staging.votredomaine.com

# Feature flag (désactivé au début)
IA_FEATURE_ENABLED=false

# CORS strict (staging frontend)
CORS_ALLOW_ORIGIN=https://staging.votredomaine.com
```

### Production

```bash
# Service IA production
AI_BASE_URL=https://ai.votredomaine.com

# Feature flag activé
IA_FEATURE_ENABLED=true

# CORS strict (production frontend)
CORS_ALLOW_ORIGIN=https://votredomaine.com

# Supabase standard
SUPABASE_URL=https://xxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGc...
```

## 🎯 Utilisation depuis Flutter

### Import du service

```dart
import 'package:oasis/services/ai_service.dart';
import 'package:oasis/config/config.dart';
```

### Initialisation

```dart
final aiService = AiService(
  proxyUrl: '${OASIS_SUPABASE_URL}/functions/v1/ai_proxy',
  jwt: supabase.auth.currentSession?.accessToken ?? '',
);
```

### Appel simple

```dart
try {
  final result = await aiService.callAction(
    module: 'chat',
    action: 'complete',
    payload: {
      'messages': [
        {'role': 'user', 'content': 'Bonjour!'}
      ],
    },
  );

  print('Réponse IA: ${result['result']}');
  print('Quota utilisé: ${result['meta']['quota']['used']}');
  print('Latence: ${result['meta']['latency_ms']}ms');

} on Exception catch (e) {
  if (e.toString().contains('Quota IA depasse')) {
    // Afficher dialog "Acheter +50 requêtes"
  } else if (e.toString().contains('IA desactivee')) {
    // Feature pas activée
  } else {
    // Erreur générique
  }
}
```

### Exemple complet avec provider

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider
final aiServiceProvider = Provider<AiService>((ref) {
  final session = ref.watch(authProvider).session;
  return AiService(
    proxyUrl: '${OASIS_SUPABASE_URL}/functions/v1/ai_proxy',
    jwt: session?.accessToken ?? '',
  );
});

// Widget
class ChatPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiService = ref.watch(aiServiceProvider);

    return ElevatedButton(
      onPressed: () async {
        try {
          final result = await aiService.callAction(
            module: 'chat',
            action: 'complete',
            payload: {'message': 'Hello!'},
          );
          // Traiter result
        } catch (e) {
          // Gérer erreur
        }
      },
      child: Text('Envoyer'),
    );
  }
}
```

## 🧪 Tests Complets

### Suite complète

```batch
REM 1. Tests SQL
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres ^
  -c "SELECT consume_ai_quota('7aee2d84-0000-0000-0000-000000000001'::uuid, 1);"

REM 2. Tests Edge
curl -X OPTIONS http://127.0.0.1:54321/functions/v1/ai_proxy
curl -X POST http://127.0.0.1:54321/functions/v1/ai_proxy ^
  -H "Content-Type: application/json" ^
  -d "{\"module\":\"test\",\"action\":\"ping\"}"

REM 3. Tests Deno
cd supabase\functions\ai_proxy
deno test --allow-net --allow-env --allow-read tests\ai_proxy_test.ts
cd ..\..\..

REM 4. Tests Flutter
cd frontend_flutter
flutter test
cd ..

REM 5. Smoke tests complets
scripts\oasis_smoke_test.bat
```

## 📈 Monitoring

### Logs en temps réel

```sql
-- Derniers appels
SELECT
  created_at,
  module,
  action,
  success,
  latency_ms,
  reason
FROM ai_calls_log
ORDER BY created_at DESC
LIMIT 20;
```

### Statistiques

```sql
-- Par module
SELECT
  module,
  COUNT(*) as total,
  SUM(CASE WHEN success THEN 1 ELSE 0 END) as success,
  AVG(latency_ms) as avg_latency
FROM ai_calls_log
WHERE created_at > NOW() - INTERVAL '1 hour'
GROUP BY module;

-- Taux d'erreur
SELECT
  COUNT(*) FILTER (WHERE success) * 100.0 / COUNT(*) as success_rate
FROM ai_calls_log
WHERE created_at > NOW() - INTERVAL '1 day';

-- Quota par organisation
SELECT
  o.name,
  q.monthly_quota,
  q.used_this_month,
  (q.used_this_month * 100.0 / q.monthly_quota) as usage_percent
FROM org_ai_quota q
JOIN organisations o ON o.id = q.org_id
ORDER BY usage_percent DESC;
```

## 🔒 Sécurité

### Checklist Production

- [ ] `verify_jwt = true` dans supabase.toml
- [ ] `CORS_ALLOW_ORIGIN` = domaine exact (pas `*`)
- [ ] `IA_FEATURE_ENABLED` contrôlé par feature flag
- [ ] Quotas appropriés par plan organisation
- [ ] RLS policies activées sur toutes les tables
- [ ] Logs monitored pour erreurs
- [ ] AI_BASE_URL pointe vers service sécurisé (HTTPS)
- [ ] Supabase secrets configurés (pas en clair)
- [ ] Rate limiting activé (Supabase)
- [ ] Alertes configurées (quota dépassé, erreurs)

## 🚨 Dépannage

### Erreur: "Deno not found"

```batch
REM Installer Deno
REM Windows: https://deno.land/#installation
irm https://deno.land/install.ps1 | iex
```

### Erreur: "Flutter not found"

```batch
REM Installer Flutter
REM https://docs.flutter.dev/get-started/install/windows
```

### Erreur: "Supabase project not linked"

```batch
REM Lier le projet
supabase link --project-ref YOUR_PROJECT_REF

REM Obtenir le ref depuis le dashboard Supabase
```

### CORS errors dans le navigateur

1. Vérifier `CORS_ALLOW_ORIGIN` exact
2. Appliquer améliorations de `AI_PROXY_IMPROVEMENTS.md`
3. Vérifier protocole (HTTP vs HTTPS)
4. Tester avec curl d'abord

### 429 Quota exceeded

```sql
-- Vérifier quota
SELECT * FROM org_ai_quota
WHERE org_id = 'your-org-id';

-- Augmenter quota
UPDATE org_ai_quota
SET monthly_quota = 10000
WHERE org_id = 'your-org-id';

-- Reset utilisé
UPDATE org_ai_quota
SET used_this_month = 0
WHERE org_id = 'your-org-id';
```

## 📚 Documentation Complète

1. **QUICK_START_AI_PACK.md** - Démarrage rapide AI Pack
2. **OASIS_AI_PACK_README.md** - Documentation technique complète
3. **AI_PROXY_IMPROVEMENTS.md** - Améliorations ai_proxy
4. **OASIS_FINISHER_README.md** - Ce fichier

## 🎓 Prochaines Étapes

### Immédiat

1. ✅ Exécuter `scripts\oasis_finisher.bat`
2. ✅ Vérifier que tout passe (voir rapport final)
3. ✅ Tester ai_proxy avec curl
4. ✅ Tester AiService depuis Flutter

### Court Terme

1. Appliquer améliorations de `AI_PROXY_IMPROVEMENTS.md`
2. Ajouter CTA "Acheter +50 requêtes" dans Mon Compte
3. Implémenter module checkout pour achats quota
4. Créer dashboards de monitoring
5. Configurer alertes (quota > 80%, erreurs)

### Moyen Terme

1. Déployer en staging
2. Tests d'intégration complets
3. Load testing
4. Documentation utilisateur
5. Formation équipe

### Long Terme

1. Déploiement production
2. Scaling AI service
3. Multi-région
4. Analytics avancées
5. ML pour optimiser quotas

---

**Version**: 2026.1.0
**Date**: 25 octobre 2025
**Status**: ✅ Production Ready
**Auteur**: OASIS Team

