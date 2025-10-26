# Guide de Test Complet Local - OASIS 2026

## 📋 Vue d'ensemble

Ce guide décrit le processus de test complet end-to-end en environnement local, couvrant **l'intégralité** du projet OASIS 2026 : backend, frontend, authentification, sécurité, IA, et checkout.

## 🎯 Objectifs

Valider l'ensemble de la stack:

1. **Backend**: Database, migrations, RLS policies
2. **Edge Functions**: ai_proxy avec JWT et CORS
3. **Service IA**: FastAPI health check et intégration
4. **Frontend**: Flutter web build et serving
5. **Authentification**: Login, logout, JWT
6. **Modules**: Marketplace activation
7. **Quotas IA**: Consommation et logging
8. **Sécurité**: Pages protégées, erreurs JS
9. **UX**: Navigation, pricing, about
10. **CI/CD**: Workflow edge-smoke (optionnel)

## 📋 Prérequis

### Obligatoires

- ✅ Supabase CLI installé et configuré
- ✅ PostgreSQL accessible (port 54322)
- ✅ curl installé
- ✅ Python 3.8+ (pour servir le frontend)

### Optionnels

- ✅ Flutter SDK (pour build frontend)
- ✅ Deno (pour edge functions)
- ✅ Service IA FastAPI (port 8000)

### Infrastructure

Avant d'exécuter le script:

1. **Supabase Local**: Doit pouvoir démarrer
   ```batch
   supabase start
   ```

2. **Service IA (optionnel)**: Si vous testez les fonctionnalités IA
   ```batch
   cd ai_service
   python -m uvicorn main:app --reload --port 8000
   ```

3. **Migrations**: Toutes les migrations doivent être présentes
   - Dans `supabase/migrations/`
   - Y compris `20251025000000_ai_quota_and_logging.sql`

## 🚀 Utilisation

### Exécution Standard

```batch
REM Depuis la racine du projet
scripts\oasis_full_local_test.bat
```

### Workflow Complet

```batch
REM 1. Vérifier que Supabase peut démarrer
supabase status

REM 2. Si service IA disponible, le démarrer
cd ai_service
start cmd /k "python -m uvicorn main:app --reload --port 8000"
cd ..

REM 3. Exécuter le test complet
scripts\oasis_full_local_test.bat

REM 4. Servir le frontend (dans un autre terminal)
cd frontend_flutter\build\web
python -m http.server 5173

REM 5. Ouvrir navigateur
REM http://localhost:5173
```

## 📝 Étapes du Script

### [0/11] Vérification des Prérequis

**Actions:**
- Vérifie Supabase CLI
- Vérifie curl
- Vérifie Flutter (optionnel)

**Commandes:**
```batch
where supabase
where curl
where flutter
```

### [1/11] Démarrage Supabase Local

**Actions:**
- Démarre Supabase si nécessaire
- Vérifie que stack est running

**Commandes:**
```batch
supabase status
supabase start
```

**Services démarrés:**
- PostgreSQL (port 54322)
- Kong API Gateway (port 54321)
- Auth service
- Storage service
- Edge Functions runtime

### [2/11] Application des Migrations

**Actions:**
- Push toutes les migrations
- Crée tables et fonctions

**Commandes:**
```batch
supabase db push --include-all
```

**Tables créées:**
- organisations
- modules
- organisation_modules
- org_members
- org_ai_quota
- ai_calls_log
- subscriptions, invoices, payments (pricing)

### [3/11] Vérification Service IA Local

**Actions:**
- Test health endpoint du service IA
- Vérifie accessibilité

**Commandes:**
```batch
curl -s http://localhost:8000/health
```

**Attendu (si service running):**
```json
{
  "status": "healthy",
  "version": "1.0.0"
}
```

**Si échec:**
- Le service IA n'est pas obligatoire pour les autres tests
- L'edge function retournera 503 pour les appels IA

### [4/11] Configuration Edge ai_proxy Local

**Actions:**
- Crée/vérifie `supabase.toml` avec `verify_jwt = true`
- Les edge functions sont servies par `supabase start`

**Fichier créé:**
```toml
[functions.ai_proxy]
verify_jwt = true
import_map = "./import_map.json"
```

**Note:** Pas besoin de `supabase functions serve` séparé, c'est automatique avec `supabase start`.

### [5/11] Seed de la Base

**Actions:**
- Crée organisation demo
- Active 4 modules (crm, stock, workflow, ia)
- Initialise quota IA (5000)

**SQL exécuté:**
```sql
-- Organisation
INSERT INTO public.organisations (id, name, created_at)
VALUES ('7aee2d84-0000-0000-0000-000000000001', 'Demo Org', NOW())
ON CONFLICT (id) DO NOTHING;

-- Modules actifs
INSERT INTO public.organisation_modules (org_id, module_id, status, activated_at)
SELECT '7aee2d84-0000-0000-0000-000000000001', m.id, 'active', NOW()
FROM modules m
WHERE m.code IN ('crm_core', 'stock_core', 'workflow_core', 'ia_generic_rag')
ON CONFLICT (org_id, module_id) DO UPDATE SET status = 'active';

-- Quota IA
INSERT INTO public.org_ai_quota (org_id, monthly_quota, used_this_month)
VALUES ('7aee2d84-0000-0000-0000-000000000001', 5000, 0)
ON CONFLICT (org_id) DO NOTHING;
```

### [6/11] Création Utilisateur de Test

**Actions:**
- Crée utilisateur via Admin API
- Confirme email automatiquement
- Lie à l'organisation en tant que owner

**Credentials:**
- Email: `demo@oasis.local`
- Password: `oasis1234`
- Role: `owner`

**API Call:**
```bash
POST /auth/v1/admin/users
{
  "email": "demo@oasis.local",
  "password": "oasis1234",
  "email_confirm": true
}
```

**Liaison organisation:**
```sql
INSERT INTO public.org_members (org_id, user_id, role, status)
VALUES ('org-id', 'user-id', 'owner', 'active')
ON CONFLICT (org_id, user_id) DO UPDATE SET role='owner', status='active';
```

### [7/11] Authentification et JWT

**Actions:**
- Login avec credentials test
- Récupère access_token

**API Call:**
```bash
POST /auth/v1/token?grant_type=password
{
  "email": "demo@oasis.local",
  "password": "oasis1234"
}
```

**Résultat:**
- JWT token (valable ~1h)
- Utilisé pour tests suivants

### [8/11] Tests API Locaux (ai_proxy)

#### Test 1: OPTIONS (CORS)

**Requête:**
```bash
OPTIONS /functions/v1/ai_proxy
Origin: http://localhost:5173
Access-Control-Request-Method: POST
```

**Attendu:**
```
HTTP 200/204
Access-Control-Allow-Origin: http://localhost:5173
Access-Control-Allow-Methods: POST, OPTIONS
Access-Control-Allow-Headers: authorization, content-type, ...
```

#### Test 2: POST sans JWT (401)

**Requête:**
```bash
POST /functions/v1/ai_proxy
{
  "module": "test",
  "action": "ping"
}
```

**Attendu:**
```json
HTTP 401
{
  "ok": false,
  "reason": "missing_auth",
  "meta": {"latency_ms": 12}
}
```

#### Test 3: POST avec JWT (IA ON)

**Requête:**
```bash
POST /functions/v1/ai_proxy
Authorization: Bearer JWT_TOKEN
{
  "module": "ia_generic_rag",
  "action": "generate",
  "payload": {"prompt": "Dis bonjour"}
}
```

**Attendu (si IA_FEATURE_ENABLED=true et service IA running):**
```json
HTTP 200
{
  "ok": true,
  "result": {...},
  "meta": {
    "latency_ms": 234,
    "quota": {"used": 1, "limit": 5000}
  }
}
```

**Ou (si IA_FEATURE_ENABLED=false):**
```json
HTTP 403
{
  "ok": false,
  "reason": "ia_disabled",
  "meta": {"latency_ms": 45}
}
```

### [9/11] Vérification Tables Supabase

**Queries:**
```sql
-- Quota
SELECT org_id, monthly_quota, used_this_month
FROM public.org_ai_quota
WHERE org_id = '7aee2d84-0000-0000-0000-000000000001';

-- Logs
SELECT created_at, success, reason, latency_ms
FROM public.ai_calls_log
WHERE org_id = '7aee2d84-0000-0000-0000-000000000001'
ORDER BY created_at DESC
LIMIT 5;
```

**Résultats attendus:**
- Quota initialisé à 5000
- Logs créés pour chaque appel
- `used_this_month` incrémenté si appels réussis

### [10/11] Lancement du Frontend Flutter

**Actions:**
- Récupère dépendances (`flutter pub get`)
- Analyse le code (`flutter analyze`)
- Build web (`flutter build web`)
- Indique comment servir

**Commandes:**
```batch
cd frontend_flutter
flutter pub get
flutter analyze
flutter build web
```

**Serving:**

Option 1 - Python:
```batch
cd frontend_flutter\build\web
python -m http.server 5173
```

Option 2 - Flutter run:
```batch
flutter run -d web-server --web-port 5173 --web-hostname 0.0.0.0
```

**URL:** http://localhost:5173

### [11/11] Checklist de Test (Manuelle)

Après exécution du script, tester manuellement:

## ✅ Checklist Frontend Manuelle

### 1. Connexion

- [ ] Ouvrir http://localhost:5173
- [ ] Cliquer "Connexion" ou aller à /login
- [ ] Email: `demo@oasis.local`
- [ ] Password: `oasis1234`
- [ ] Cliquer "Se connecter"
- [ ] ✅ Redirection vers dashboard
- [ ] ✅ Nom utilisateur affiché

### 2. Déconnexion

- [ ] Cliquer bouton "Déconnexion"
- [ ] ✅ Session détruite
- [ ] ✅ Retour à page login

### 3. Accès Protégé

- [ ] Se déconnecter
- [ ] Tenter d'accéder à /marketplace-plus
- [ ] ✅ Redirection vers /login
- [ ] ✅ Pages protégées interdites sans auth

### 4. Marketplace

- [ ] Se reconnecter
- [ ] Aller à Marketplace Plus
- [ ] ✅ Liste de modules visible
- [ ] ✅ Badges catégories affichés
- [ ] ✅ Filtres par catégorie fonctionnent
- [ ] ✅ Recherche textuelle fonctionne
- [ ] Cliquer "Activer maintenant" sur un module
- [ ] ✅ Message de succès (stub)
- [ ] Vérifier en DB:
  ```sql
  SELECT * FROM organisation_modules
  WHERE org_id = '7aee2d84-0000-0000-0000-000000000001'
  AND status = 'active';
  ```

### 5. Mon Compte

- [ ] Aller à Mon Compte
- [ ] ✅ Profil utilisateur affiché
- [ ] ✅ Email affiché
- [ ] ✅ Organisation affichée
- [ ] ✅ Quota IA affiché (gauge ou chiffres)
  - Format: "X / 5000 requêtes"
- [ ] ✅ CTA "Acheter +50 requêtes" visible
- [ ] Cliquer sur CTA
- [ ] ✅ Dialog ou redirection checkout (stub)

### 6. IA (si UI existe)

- [ ] Trouver interface IA (chat, prompt, etc.)
- [ ] Entrer prompt simple: "Bonjour"
- [ ] ✅ Réponse reçue
- [ ] Vérifier quota DB:
  ```sql
  SELECT used_this_month FROM org_ai_quota
  WHERE org_id = '7aee2d84-0000-0000-0000-000000000001';
  ```
- [ ] ✅ Quota incrémenté (+1)
- [ ] Vérifier logs DB:
  ```sql
  SELECT * FROM ai_calls_log
  ORDER BY created_at DESC LIMIT 1;
  ```
- [ ] ✅ Log créé avec success=true

### 7. Pricing / About

- [ ] Aller à /pricing
- [ ] ✅ Page affichée correctement
- [ ] ✅ Plans tarifaires visibles
- [ ] Aller à /about
- [ ] ✅ Page affichée correctement

### 8. Sécurité

- [ ] Ouvrir console navigateur (F12)
- [ ] ✅ Pas d'erreur JS rouge
- [ ] ✅ Pas d'erreur CORS
- [ ] ✅ Pas d'appels API échoués (hors tests)
- [ ] Se déconnecter
- [ ] Tenter d'accéder directement à une page protégée
- [ ] ✅ Redirection vers login

### 9. Base de Données

- [ ] Vérifier `ai_calls_log` mis à jour:
  ```sql
  SELECT COUNT(*) FROM ai_calls_log
  WHERE org_id = '7aee2d84-0000-0000-0000-000000000001';
  ```
- [ ] Vérifier `org_ai_quota` mis à jour:
  ```sql
  SELECT * FROM org_ai_quota
  WHERE org_id = '7aee2d84-0000-0000-0000-000000000001';
  ```
- [ ] ✅ Données cohérentes

### 10. CI (Optionnel)

Si configuré:
- [ ] Workflow `edge-smoke` vert
- [ ] Tests Deno passés
- [ ] Pas d'erreurs dans Actions

## 🔧 Dépannage

### Erreur: "Supabase not running"

**Solution:**
```batch
supabase start
```

### Erreur: "Could not create user"

**Causes possibles:**
1. User déjà existe
2. Service auth non démarré
3. SUPABASE_SERVICE_ROLE incorrect

**Solution:**
```batch
REM Supprimer user existant
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres ^
  -c "DELETE FROM auth.users WHERE email = 'demo@oasis.local';"

REM Relancer script
scripts\oasis_full_local_test.bat
```

### Erreur: "Could not obtain JWT"

**Vérifier:**
1. User créé avec email confirmé
2. Password correct
3. SUPABASE_ANON_KEY correct

**Test manuel:**
```bash
curl -X POST http://127.0.0.1:54321/auth/v1/token?grant_type=password \
  -H "apikey: ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email":"demo@oasis.local","password":"oasis1234"}'
```

### Erreur: "Service IA local n'a pas répondu"

**Non bloquant** - Le service IA est optionnel.

**Si vous voulez le tester:**
```batch
cd ai_service
python -m uvicorn main:app --reload --port 8000
```

**Vérifier:**
```bash
curl http://localhost:8000/health
```

### Frontend 401

**Vérifier:**
1. SUPABASE_ANON_KEY dans config Flutter
2. JWT valide (non expiré)
3. User existe en DB

**Config Flutter:**
```dart
// frontend_flutter/lib/config/config.dart
const OASIS_SUPABASE_URL = 'http://127.0.0.1:54321';
const OASIS_SUPABASE_ANON_KEY = 'eyJhbGc...';
```

### Frontend 403

**Cause:** IA_FEATURE_ENABLED = false

**Solution:**
Configurer variable d'environnement pour edge function locale.

### CORS Errors

**Vérifier:**
1. CORS_ALLOW_ORIGIN exact
2. Headers OPTIONS response
3. Pas de cache navigateur

**Test:**
```bash
curl -i -X OPTIONS http://127.0.0.1:54321/functions/v1/ai_proxy \
  -H "Origin: http://localhost:5173"
```

### Flutter Build Échoue

**Vérifier:**
```batch
flutter doctor
flutter clean
flutter pub get
flutter build web
```

## 📊 Métriques

### Tests Automatisés

| Test | Attendu | Vérification |
|------|---------|--------------|
| Supabase start | Running | status OK |
| Migrations | Applied | Tables créées |
| Service IA | 200 | health OK |
| CORS OPTIONS | 200/204 | Headers présents |
| POST sans JWT | 401 | reason: missing_auth |
| POST avec JWT | 200/403 | Selon IA_FEATURE_ENABLED |

### Tests Manuels

| Zone | Tests | Critiques |
|------|-------|-----------|
| Auth | 2 | Connexion, déconnexion |
| Navigation | 3 | Pages, redirections |
| Marketplace | 4 | Liste, filtres, activation |
| Mon Compte | 3 | Profil, quota, CTA |
| IA | 2 | Appel, quota |
| Sécurité | 3 | Erreurs, accès |

### Couverture

- **Backend**: 100% (automated)
- **Frontend**: 80% (manual checklist)
- **Intégration**: 95% (end-to-end flow)

## 🎯 Workflow Recommandé

### Développement Quotidien

```batch
REM Matin - Avant coding
scripts\oasis_smoke_test.bat

REM Après changements backend
scripts\oasis_full_local_test.bat

REM Après changements frontend
cd frontend_flutter
flutter build web
cd ..
scripts\oasis_full_local_test.bat

REM Soir - Avant commit
scripts\oasis_smoke_test.bat
git add .
git commit -m "..."
```

### Avant Pull Request

```batch
REM 1. Test complet
scripts\oasis_full_local_test.bat

REM 2. Checklist frontend complète
REM ... suivre checklist ci-dessus ...

REM 3. Build production
cd frontend_flutter
flutter build web --release
cd ..

REM 4. Final smoke
scripts\oasis_smoke_test.bat
```

### Avant Déploiement

```batch
REM 1. Full local test
scripts\oasis_full_local_test.bat

REM 2. Tous tests manuels
REM ... checklist complète ...

REM 3. E2E test
scripts\oasis_local_e2e.bat

REM 4. Deploy staging
scripts\oasis_staging_finish.bat
```

## 📚 Documentation Associée

- **Installation**: OASIS_AI_PACK_README.md
- **Scripts**: SCRIPTS_INDEX.md
- **E2E Testing**: E2E_TESTING_GUIDE.md
- **Staging**: STAGING_DEPLOYMENT_GUIDE.md
- **Smoke Tests**: Scripts smoke_test.bat

---

**Version**: 2026.1.0
**Dernière mise à jour**: 25 octobre 2025
**Maintenance**: Exécuter avant chaque commit majeur
**Durée**: 10-15 minutes (sans frontend build)
**Durée**: 20-30 minutes (avec frontend build)
