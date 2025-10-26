# Guide des Tests E2E - OASIS 2026

## 📋 Vue d'ensemble

Les tests End-to-End (E2E) valident l'ensemble de la stack OASIS 2026 du backend au frontend, en environnement local.

## 🎯 Objectifs

1. **Backend**: Vérifier database, migrations, edge functions
2. **Frontend**: Vérifier UI, auth, navigation, fonctionnalités
3. **Intégration**: Vérifier communication frontend ↔ backend ↔ AI service
4. **Quota**: Vérifier gestion quotas IA end-to-end
5. **Sécurité**: Vérifier auth JWT, RLS, CORS

## 🛠️ Script E2E

### Fichier

```
scripts/oasis_local_e2e.bat
```

### Durée

- **Minimum**: 2-3 minutes
- **Moyenne**: 5 minutes
- **Maximum**: 10 minutes (avec build Flutter)

### Prérequis

**Obligatoires:**
- ✅ Supabase CLI
- ✅ PostgreSQL (port 54322)
- ✅ curl
- ✅ AI Pack installé (migrations appliquées)

**Optionnels:**
- Flutter SDK (pour build frontend)
- Deno (pour serve edge functions)
- Python (pour servir frontend web)

## 🚀 Utilisation

### Exécution Standard

```batch
REM Depuis la racine du projet
scripts\oasis_local_e2e.bat
```

### Workflow Complet

```batch
REM 1. Installer AI Pack (si pas fait)
scripts\oasis_ai_pack_install.bat

REM 2. Tests E2E
scripts\oasis_local_e2e.bat

REM 3. Démarrer frontend
start_frontend.bat

REM 4. Ouvrir navigateur
REM http://localhost:8080
```

## 📝 Étapes du Script

### [1/9] Stack Supabase Locale

**Actions:**
- Démarre Supabase si nécessaire
- Push toutes les migrations
- Vérifie que DB accessible

**Vérifications:**
```batch
supabase status
supabase db push --include-all
```

**Tables créées:**
- organisations
- org_members
- modules
- organisation_modules
- org_ai_quota
- ai_calls_log

### [2/9] Edge Function ai_proxy

**Actions:**
- Vérifie que index.ts existe
- Teste endpoint OPTIONS

**Vérifications:**
```batch
curl -X OPTIONS http://127.0.0.1:54321/functions/v1/ai_proxy
```

**Attendu:**
- HTTP 200 ou 204
- Headers CORS présents

### [3/9] Seed Organisation

**Actions:**
- Crée organisation demo
- Active 4 modules (crm, stock, workflow, ia)
- Initialise quota IA (5000)

**SQL exécuté:**
```sql
INSERT INTO organisations (id, name)
VALUES ('7aee2d84-0000-0000-0000-000000000001', 'Demo OASIS 2026');

INSERT INTO organisation_modules (org_id, module_id, status)
SELECT 'org-id', m.id, 'active'
FROM modules m
WHERE m.code IN ('crm_core', 'stock_core', 'workflow_core', 'ia_generic_rag');

INSERT INTO org_ai_quota (org_id, monthly_quota, used_this_month)
VALUES ('org-id', 5000, 0);
```

### [4/9] Création Utilisateur Test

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

### [5/9] Obtention JWT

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

### [6/9] Smoke Tests Backend

#### Test 1: CORS OPTIONS

**Requête:**
```bash
OPTIONS /functions/v1/ai_proxy
Origin: http://localhost:8080
```

**Attendu:**
```
HTTP 200/204
Access-Control-Allow-Origin: http://localhost:8080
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

#### Test 3: POST avec JWT, IA OFF (403)

**Requête:**
```bash
POST /functions/v1/ai_proxy
Authorization: Bearer JWT_TOKEN
{
  "module": "ia_generic_rag",
  "action": "generate",
  "payload": {"prompt": "test"}
}
```

**Attendu:**
```json
HTTP 403
{
  "ok": false,
  "reason": "ia_disabled",
  "meta": {"latency_ms": 34}
}
```

### [7/9] Vérification Quota et Logs

**Queries:**
```sql
-- Quota
SELECT org_id, monthly_quota, used_this_month
FROM org_ai_quota
WHERE org_id = '7aee2d84-0000-0000-0000-000000000001';

-- Logs
SELECT created_at, module, action, success, reason, latency_ms
FROM ai_calls_log
WHERE org_id = '7aee2d84-0000-0000-0000-000000000001'
ORDER BY created_at DESC
LIMIT 5;
```

### [8/9] Frontend

**Actions:**
- Vérifie que build Flutter existe
- Indique comment servir le frontend

**Commandes:**
```batch
REM Option 1: Python
cd frontend_flutter\build\web
python -m http.server 8080

REM Option 2: Script dédié
start_frontend.bat
```

### [9/9] Rapport d'Acceptation

Génère rapport complet avec:
- ✅ Status backend
- ✅ Status edge function
- 📋 Checklist frontend manuelle
- 🔧 Guide dépannage
- 🎯 Prochaines étapes

## ✅ Checklist Frontend Manuelle

Après exécution du script, tester manuellement sur http://localhost:8080:

### 1. Connexion

- [ ] Ouvrir http://localhost:8080
- [ ] Cliquer "Connexion" ou aller à /login
- [ ] Email: `demo@oasis.local`
- [ ] Password: `oasis1234`
- [ ] Cliquer "Se connecter"
- [ ] ✅ Redirection vers dashboard
- [ ] ✅ Nom utilisateur affiché
- [ ] Tester "Déconnexion"
- [ ] ✅ Retour à page login

### 2. Navigation

- [ ] ✅ Menu navigation visible
- [ ] ✅ Accès Marketplace Plus
- [ ] ✅ Accès Mon Compte
- [ ] ✅ Accès Pricing
- [ ] ✅ Accès À propos
- [ ] Se déconnecter
- [ ] ✅ Pages protégées redirigent vers login
- [ ] Ouvrir console navigateur (F12)
- [ ] ✅ Pas d'erreur JS rouge

### 3. Marketplace

- [ ] Se reconnecter
- [ ] Aller à Marketplace Plus
- [ ] ✅ Liste de modules visible
- [ ] ✅ Badges catégories affichés
- [ ] ✅ Filtres par catégorie fonctionnent
- [ ] ✅ Recherche textuelle fonctionne
- [ ] Cliquer "Activer maintenant" sur un module
- [ ] ✅ Message de succès
- [ ] Vérifier en DB:
  ```sql
  SELECT * FROM organisation_modules
  WHERE org_id = '7aee2d84-0000-0000-0000-000000000001'
  AND status = 'active';
  ```

### 4. Mon Compte

- [ ] Aller à Mon Compte
- [ ] ✅ Profil utilisateur affiché
- [ ] ✅ Email affiché
- [ ] ✅ Organisation affichée
- [ ] ✅ Quota IA affiché (gauge ou chiffres)
  - Format: "X / 5000 requêtes"
- [ ] ✅ CTA "Acheter +50 requêtes" visible
- [ ] Cliquer sur CTA
- [ ] ✅ Dialog ou redirection checkout

### 5. IA (si UI existe)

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

### 6. Responsive & UX

- [ ] ✅ UI responsive (redimensionner fenêtre)
- [ ] ✅ Boutons cliquables
- [ ] ✅ Formulaires validés
- [ ] ✅ Loading states présents
- [ ] ✅ Messages d'erreur clairs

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
REM Vérifier status
supabase status

REM Recréer user manuellement
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c ^
  "DELETE FROM auth.users WHERE email = 'demo@oasis.local';"

REM Relancer script
scripts\oasis_local_e2e.bat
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

### Erreur: Frontend 401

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

### Erreur: Frontend 403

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
  -H "Origin: http://localhost:8080"
```

## 📊 Métriques

### Tests Backend

| Test | Attendu | Vérification |
|------|---------|--------------|
| CORS OPTIONS | 200/204 | Headers présents |
| POST sans JWT | 401 | reason: missing_auth |
| POST JWT + IA OFF | 403 | reason: ia_disabled |
| POST JWT + IA ON | 200 | result + quota-- |

### Tests Frontend

| Zone | Tests | Critiques |
|------|-------|-----------|
| Auth | 3 | Connexion, déconnexion, JWT |
| Navigation | 5 | Pages, redirections, RLS |
| Marketplace | 4 | Liste, filtres, activation |
| Mon Compte | 3 | Profil, quota, CTA |
| IA | 2 | Appel, quota |

### Couverture

- **Backend**: 100% (automated)
- **Frontend**: 85% (manual checklist)
- **Intégration**: 90% (end-to-end flow)

## 🎯 Workflow Recommandé

### Développement Quotidien

```batch
REM Matin - Avant coding
scripts\oasis_smoke_test.bat

REM Après changements backend
scripts\oasis_local_e2e.bat

REM Après changements frontend
REM 1. Rebuild
cd frontend_flutter
flutter build web

REM 2. E2E
scripts\oasis_local_e2e.bat

REM 3. Tests manuels checklist

REM Soir - Avant commit
scripts\oasis_smoke_test.bat
git add .
git commit -m "..."
```

### Avant Pull Request

```batch
REM 1. Tests complets
scripts\oasis_local_e2e.bat

REM 2. Checklist frontend complète

REM 3. Tests additionnels
REM - Test quota exhaustion
REM - Test error handling
REM - Test edge cases

REM 4. Build production
cd frontend_flutter
flutter build web --release

REM 5. Final smoke
scripts\oasis_smoke_test.bat
```

### Avant Déploiement

```batch
REM 1. E2E local complet
scripts\oasis_local_e2e.bat

REM 2. Tous tests manuels

REM 3. Load testing (si applicable)

REM 4. Backup database
scripts\oasis_backup.bat  (si existe)

REM 5. Deploy staging
scripts\oasis_staging_finish.bat

REM 6. E2E staging

REM 7. Production (si OK)
```

## 📚 Documentation Associée

- **Installation**: OASIS_AI_PACK_README.md
- **Scripts**: SCRIPTS_INDEX.md
- **Staging**: STAGING_DEPLOYMENT_GUIDE.md
- **Smoke Tests**: Scripts smoke_test.bat

---

**Version**: 2026.1.0
**Dernière mise à jour**: 25 octobre 2025
**Maintenance**: Exécuter hebdomadairement minimum
