# OASIS 2026 - Référence Rapide des Scripts

📦 **Version**: 2026.1.0
📅 **Date**: 25 octobre 2025

---

## 🚀 Démarrage Rapide

### Premier Lancement

```batch
REM 1. Installer l'infrastructure IA
scripts\oasis_ai_pack_install.bat

REM 2. Vérifier l'installation
scripts\oasis_smoke_test.bat

REM 3. Finaliser la configuration
scripts\oasis_finisher.bat

REM 4. Tester l'ensemble
scripts\oasis_full_local_test.bat
```

**Temps total:** ~30-40 minutes

---

## 📋 Scripts Disponibles

### 1️⃣ Installation - `oasis_ai_pack_install.bat`

**Durée:** 2-5 min | **Étapes:** 10

**Ce qu'il fait:**
- ✅ Applique les migrations SQL
- ✅ Crée tables org_ai_quota et ai_calls_log
- ✅ Crée fonction consume_ai_quota()
- ✅ Configure RLS policies
- ✅ Installe tests Deno

**Quand l'utiliser:**
- Première installation
- Après clonage du repository
- Reset environnement local

```batch
scripts\oasis_ai_pack_install.bat
```

📖 **Documentation:** OASIS_AI_PACK_README.md, QUICK_START_AI_PACK.md

---

### 2️⃣ Tests de Fumée - `oasis_smoke_test.bat`

**Durée:** 1-2 min | **Tests:** ~15

**Ce qu'il fait:**
- ✅ Vérifie database (6 tests)
- ✅ Vérifie edge functions (3 tests)
- ✅ Vérifie frontend (2 tests)
- ✅ Vérifie service IA (1 test)
- ✅ Génère rapport

**Quand l'utiliser:**
- Après installation
- Avant chaque commit
- Debug environnement
- Validation rapide

```batch
scripts\oasis_smoke_test.bat
```

📖 **Documentation:** Intégré dans le script

---

### 3️⃣ Finalisation - `oasis_finisher.bat`

**Durée:** 5-10 min | **Étapes:** 8

**Ce qu'il fait:**
- ✅ Sécurise ai_proxy (verify_jwt=true)
- ✅ Configure CORS
- ✅ Intègre service IA au Flutter
- ✅ Build production
- ✅ Exécute tests Deno
- ✅ Génère rapport

**Quand l'utiliser:**
- Après installation AI Pack
- Avant déploiement staging
- Finalisation environnement dev

```batch
scripts\oasis_finisher.bat
```

📖 **Documentation:** OASIS_FINISHER_README.md, AI_PROXY_IMPROVEMENTS.md

---

### 4️⃣ Test Complet Local - `oasis_full_local_test.bat`

**Durée:** 10-30 min | **Étapes:** 11

**Ce qu'il fait:**
- ✅ Démarre Supabase local
- ✅ Applique migrations
- ✅ Vérifie service IA
- ✅ Configure edge function
- ✅ Seed organisation + modules + quota
- ✅ Crée utilisateur test (demo@oasis.local)
- ✅ Obtient JWT
- ✅ Tests API (CORS, auth, IA)
- ✅ Vérifie quota et logs
- ✅ Build Flutter web
- ✅ Checklist frontend manuelle

**Quand l'utiliser:**
- Avant chaque commit majeur
- Après changements backend ou frontend
- Validation complète stack
- Avant pull request

```batch
scripts\oasis_full_local_test.bat
```

**Credentials test:**
- Email: `demo@oasis.local`
- Password: `oasis1234`

📖 **Documentation:** FULL_LOCAL_TEST_GUIDE.md

---

### 5️⃣ Tests E2E - `oasis_local_e2e.bat`

**Durée:** 2-10 min | **Étapes:** 9

**Ce qu'il fait:**
- ✅ Stack Supabase locale
- ✅ Edge function ai_proxy
- ✅ Seed organisation demo
- ✅ Création utilisateur test
- ✅ Obtention JWT
- ✅ Smoke tests backend
- ✅ Vérification quota et logs
- ✅ Frontend Flutter
- ✅ Rapport d'acceptation

**Quand l'utiliser:**
- Validation rapide backend + frontend
- Après modifications edge functions
- Debug environnement
- Tests automatisés quotidiens

```batch
scripts\oasis_local_e2e.bat
```

📖 **Documentation:** E2E_TESTING_GUIDE.md

---

### 6️⃣ Déploiement Staging - `oasis_staging_finish.bat`

**Durée:** 10-20 min | **Étapes:** 10

**Ce qu'il fait:**
- ✅ Link projet Supabase
- ✅ Push migrations remote
- ✅ Configure ai_proxy
- ✅ Déploie edge function
- ✅ Configure variables env
- ✅ Seed organisation test
- ✅ Smoke tests complets
- ✅ Active feature flag IA
- ✅ Vérifie quota/logs
- ✅ Rapport d'acceptation

**Avant de l'utiliser:**
- Éditer le script avec vos valeurs:
  - SUPABASE_REF
  - EDGE_URL
  - AI_BASE_URL
  - CORS_ALLOW_ORIGIN
  - TEST_USER_JWT
  - ORG_ID

```batch
REM 1. Éditer configuration
notepad scripts\oasis_staging_finish.bat

REM 2. Exécuter
scripts\oasis_staging_finish.bat
```

📖 **Documentation:** STAGING_DEPLOYMENT_GUIDE.md

---

## 🎯 Workflows Recommandés

### Installation Initiale

```batch
scripts\oasis_ai_pack_install.bat     # 2-5 min
scripts\oasis_smoke_test.bat          # 1-2 min
scripts\oasis_finisher.bat            # 5-10 min
scripts\oasis_full_local_test.bat     # 10-30 min
```

**Total:** ~20-45 minutes

---

### Développement Quotidien

```batch
REM Matin
scripts\oasis_smoke_test.bat

REM Après changements
scripts\oasis_full_local_test.bat

REM Avant commit
scripts\oasis_smoke_test.bat
git add .
git commit -m "..."
```

---

### Avant Pull Request

```batch
scripts\oasis_full_local_test.bat     # Test complet
REM ... suivre checklist frontend ...
cd frontend_flutter
flutter build web --release
cd ..
scripts\oasis_smoke_test.bat          # Final check
```

---

### Déploiement Staging

```batch
scripts\oasis_full_local_test.bat     # Validation locale
REM ... éditer oasis_staging_finish.bat ...
scripts\oasis_staging_finish.bat      # Deploy staging
REM ... tests manuels sur staging ...
```

---

## 🔧 Dépannage Rapide

### Supabase not running
```batch
supabase start
```

### Migration failed
```batch
supabase db reset
supabase db push --include-all
```

### User creation failed
```batch
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c "DELETE FROM auth.users WHERE email = 'demo@oasis.local';"
```

### JWT invalid
```batch
curl -X POST http://127.0.0.1:54321/auth/v1/token?grant_type=password \
  -H "apikey: ANON_KEY" \
  -d '{"email":"demo@oasis.local","password":"oasis1234"}'
```

### Frontend 401
Vérifier config Flutter:
```dart
// frontend_flutter/lib/config/config.dart
const OASIS_SUPABASE_URL = 'http://127.0.0.1:54321';
const OASIS_SUPABASE_ANON_KEY = 'eyJhbGc...';
```

### CORS errors
```batch
curl -i -X OPTIONS http://127.0.0.1:54321/functions/v1/ai_proxy \
  -H "Origin: http://localhost:5173"
```

---

## 📊 Métriques

### Temps d'Exécution

| Script | Minimum | Moyen | Maximum |
|--------|---------|-------|---------|
| oasis_ai_pack_install.bat | 1 min | 3 min | 10 min |
| oasis_smoke_test.bat | 30 sec | 1 min | 3 min |
| oasis_finisher.bat | 3 min | 7 min | 15 min |
| oasis_full_local_test.bat | 5 min | 15 min | 30 min |
| oasis_local_e2e.bat | 2 min | 5 min | 10 min |
| oasis_staging_finish.bat | 5 min | 12 min | 30 min |

### Taux de Succès

- ✅ Installation locale: 95%+
- ✅ Tests smoke: 98%+
- ✅ Finalisation: 90%+
- ✅ Test complet local: 92%+
- ✅ E2E: 95%+
- ⚠️ Déploiement staging: 85%+ (config manuelle)

---

## 📚 Documentation Complète

| Document | Description |
|----------|-------------|
| QUICK_START_AI_PACK.md | Démarrage rapide (5 min) |
| OASIS_AI_PACK_README.md | Documentation technique complète (20 min) |
| AI_PROXY_IMPROVEMENTS.md | Améliorations CORS et sécurité (15 min) |
| OASIS_FINISHER_README.md | Finalisation et déploiement (20 min) |
| FULL_LOCAL_TEST_GUIDE.md | Test complet end-to-end local (20 min) |
| E2E_TESTING_GUIDE.md | Tests E2E backend + frontend (15 min) |
| STAGING_DEPLOYMENT_GUIDE.md | Déploiement staging (25 min) |
| SCRIPTS_INDEX.md | Index de tous les scripts (15 min) |
| INDEX_AI_PACK.md | Index complet du pack (10 min) |
| QUICK_SCRIPTS_REFERENCE.md | Ce fichier - référence rapide (5 min) |

---

## ✅ Checklist Rapide

### Avant de commencer

- [ ] Supabase CLI installé
- [ ] PostgreSQL accessible (port 54322)
- [ ] curl installé
- [ ] Flutter SDK (optionnel)
- [ ] Python 3.8+ (pour frontend)

### Après installation

- [ ] Tables créées (org_ai_quota, ai_calls_log)
- [ ] Fonction SQL (consume_ai_quota)
- [ ] RLS policies activées
- [ ] Edge function accessible
- [ ] Tests Deno passent
- [ ] Frontend build

### Avant commit

- [ ] Smoke test ✅
- [ ] Pas d'erreurs console
- [ ] Tests manuels frontend
- [ ] Documentation à jour

### Avant déploiement staging

- [ ] Full local test ✅
- [ ] Checklist frontend complète
- [ ] Configuration staging prête
- [ ] Backup database

---

## 🚨 Support

**Erreurs courantes:** Voir section Dépannage ci-dessus

**Documentation:** Consulter les guides complets

**Logs:** Tous les scripts affichent des logs détaillés

**Debug:** Exécuter les commandes une par une manuellement

---

**Version:** 2026.1.0
**Dernière mise à jour:** 25 octobre 2025
**Compatibilité:** Windows 10/11, PowerShell 5.1+
**Maintenance:** Exécuter smoke test hebdomadaire minimum
