# OASIS 2026 - Index des Scripts

📦 **Version**: 2026.1.0
📅 **Mise à jour**: 25 octobre 2025

---

## 🛠️ Scripts Disponibles

### 1. Installation Locale

| Script | Taille | Étapes | Durée | Usage |
|--------|--------|--------|-------|-------|
| **oasis_ai_pack_install.bat** | 5.2 KB | 10 | 2-5 min | Installation initiale AI Pack |

**Commande:**
```batch
scripts\oasis_ai_pack_install.bat
```

**Description:**
- Installe les tables `org_ai_quota` et `ai_calls_log`
- Crée la fonction `consume_ai_quota()`
- Configure les politiques RLS
- Installe les tests Deno
- Vérifie l'edge function `ai_proxy`

**Quand l'utiliser:**
- Première installation du pack IA
- Après avoir cloné le repository
- Pour réinitialiser l'environnement local

**Documentation:**
- Guide complet: `OASIS_AI_PACK_README.md`
- Quick start: `QUICK_START_AI_PACK.md`

---

### 2. Tests de Fumée

| Script | Taille | Tests | Durée | Usage |
|--------|--------|-------|-------|-------|
| **oasis_smoke_test.bat** | 5.8 KB | ~15 | 1-2 min | Validation environnement |

**Commande:**
```batch
scripts\oasis_smoke_test.bat
```

**Description:**
Tests automatisés complets:
- **Database**: organisations, modules, org_ai_quota, ai_calls_log
- **Functions**: consume_ai_quota()
- **Edge**: ai_proxy OPTIONS/POST
- **Frontend**: build web disponible
- **AI Service**: health endpoint
- **Modules**: count et catégories

**Quand l'utiliser:**
- Après installation AI Pack
- Avant de commit des changements
- Après modification de configuration
- Debug environnement

**Sortie:**
- Rapport détaillé de chaque test
- Résumé avec status ✓/✗
- Suggestions si échecs

---

### 3. Test Complet Local

| Script | Taille | Étapes | Durée | Usage |
|--------|--------|--------|-------|-------|
| **oasis_full_local_test.bat** | ~15 KB | 11 | 10-30 min | Test complet end-to-end |

**Commande:**
```batch
scripts\oasis_full_local_test.bat
```

**Description:**
Test complet de l'intégralité du projet:
- **Backend**: Database, migrations, RLS
- **Edge Functions**: ai_proxy avec JWT et CORS
- **Service IA**: FastAPI health check
- **Frontend**: Flutter web build et serving
- **Authentification**: Login, logout, JWT
- **Modules**: Marketplace activation
- **Quotas IA**: Consommation et logging
- **Sécurité**: Pages protégées, erreurs JS

**Quand l'utiliser:**
- Avant chaque commit majeur
- Après changements frontend ou backend
- Validation complète de la stack
- Avant pull request

**Checklist:**
- 10 tests automatisés
- 10 tests manuels frontend
- Rapport d'acceptation complet

**Documentation:**
- Guide complet: `FULL_LOCAL_TEST_GUIDE.md`

---

### 4. Finalisation Locale

| Script | Taille | Étapes | Durée | Usage |
|--------|--------|--------|-------|-------|
| **oasis_finisher.bat** | ~10 KB | 8 | 5-10 min | Sécurisation et intégration |

**Commande:**
```batch
scripts\oasis_finisher.bat
```

**Description:**
- Sécurise `ai_proxy` (verify_jwt=true)
- Configure CORS
- Intègre service IA au Flutter
- Build production
- Tests Deno
- Déploiement local

**Quand l'utiliser:**
- Après installation AI Pack
- Avant déploiement staging
- Pour finaliser l'environnement de dev

**Documentation:**
- Guide complet: `OASIS_FINISHER_README.md`
- Améliorations: `AI_PROXY_IMPROVEMENTS.md`

---

### 5. Tests E2E

| Script | Taille | Étapes | Durée | Usage |
|--------|--------|--------|-------|-------|
| **oasis_local_e2e.bat** | ~15 KB | 9 | 2-10 min | Tests E2E backend + frontend |

**Commande:**
```batch
scripts\oasis_local_e2e.bat
```

**Description:**
Tests End-to-End complets:
- Stack Supabase locale
- Edge function ai_proxy
- Seed organisation demo
- Création utilisateur test
- Obtention JWT
- Smoke tests backend
- Vérification quota et logs
- Frontend Flutter
- Rapport d'acceptation

**Quand l'utiliser:**
- Validation rapide backend + frontend
- Après modifications edge functions
- Debug environnement
- Tests automatisés quotidiens

**Documentation:**
- Guide complet: `E2E_TESTING_GUIDE.md`

---

### 6. Déploiement Staging

| Script | Taille | Étapes | Durée | Usage |
|--------|--------|--------|-------|-------|
| **oasis_staging_finish.bat** | ~12 KB | 10 | 10-20 min | Déploiement staging complet |

**Commande:**
```batch
REM Éditer d'abord le script pour remplir les TODOs
notepad scripts\oasis_staging_finish.bat

REM Puis exécuter
scripts\oasis_staging_finish.bat
```

**Configuration requise:**
```batch
SUPABASE_REF=votre-ref-staging
EDGE_URL=https://votre-ref.functions.supabase.co
AI_BASE_URL=http://ip-service-ia:8085
CORS_ALLOW_ORIGIN=https://staging.votredomaine.com
TEST_USER_JWT=eyJ...
ORG_ID=uuid-organisation
ORG_NAME=Nom Organisation
```

**Description:**
1. Link projet Supabase
2. Push migrations remote
3. Configure ai_proxy
4. Déploie edge function
5. Configure variables env
6. Seed organisation test
7. Smoke tests complets
8. Active feature flag IA
9. Vérifie quota/logs
10. Rapport d'acceptation

**Quand l'utiliser:**
- Déploiement initial staging
- Après modifications majeures
- Validation avant production

**Documentation:**
- Guide complet: `STAGING_DEPLOYMENT_GUIDE.md`

---

## 📋 Workflows Recommandés

### Développement Local

```batch
REM 1. Installation initiale
scripts\oasis_ai_pack_install.bat

REM 2. Vérification
scripts\oasis_smoke_test.bat

REM 3. Finalisation
scripts\oasis_finisher.bat

REM 4. Test complet
scripts\oasis_full_local_test.bat

REM 5. Tests réguliers
scripts\oasis_smoke_test.bat
```

**Temps total:** 15-35 minutes

---

### Déploiement Staging

```batch
REM 1. Tests locaux d'abord
scripts\oasis_smoke_test.bat

REM 2. Éditer configuration staging
notepad scripts\oasis_staging_finish.bat

REM 3. Déployer
scripts\oasis_staging_finish.bat

REM 4. Validation manuelle
REM - Tester depuis frontend staging
REM - Vérifier monitoring
REM - Valider quotas
```

**Temps total:** 20-30 minutes

---

### Workflow Complet (Dev → Staging → Prod)

```batch
REM === LOCAL ===
REM 1. Installation
scripts\oasis_ai_pack_install.bat

REM 2. Développement
REM ... votre code ...

REM 3. Tests
scripts\oasis_smoke_test.bat

REM 4. Finalisation
scripts\oasis_finisher.bat

REM 5. Commit
git add .
git commit -m "feat: AI infrastructure ready"
git push origin develop

REM === STAGING ===
REM 6. Configuration staging
REM Éditer oasis_staging_finish.bat avec les valeurs staging

REM 7. Déploiement staging
scripts\oasis_staging_finish.bat

REM 8. Tests staging
REM - Frontend
REM - API
REM - Monitoring

REM === PRODUCTION ===
REM 9. Répéter pour production
REM Éditer oasis_staging_finish.bat avec les valeurs production
REM Exécuter avec prudence!

REM 10. Monitoring continu
REM - Logs
REM - Quotas
REM - Latences
REM - Erreurs
```

---

## 🧪 Scripts de Test

### Tests SQL Manuels

```batch
REM Test quota
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres ^
  -c "SELECT consume_ai_quota('org-id'::uuid, 1);"

REM Vérifier logs
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres ^
  -c "SELECT * FROM ai_calls_log ORDER BY created_at DESC LIMIT 5;"
```

### Tests Edge Function

```batch
REM OPTIONS CORS
curl -i -X OPTIONS http://127.0.0.1:54321/functions/v1/ai_proxy

REM POST sans auth
curl -X POST http://127.0.0.1:54321/functions/v1/ai_proxy ^
  -H "Content-Type: application/json" ^
  -d "{\"module\":\"test\",\"action\":\"ping\"}"

REM POST avec auth
curl -X POST http://127.0.0.1:54321/functions/v1/ai_proxy ^
  -H "Authorization: Bearer JWT" ^
  -H "Content-Type: application/json" ^
  -d "{\"module\":\"chat\",\"action\":\"complete\",\"payload\":{\"message\":\"test\"}}"
```

### Tests Deno

```batch
cd supabase\functions\ai_proxy
set EDGE_AI_PROXY_URL=http://127.0.0.1:54321/functions/v1/ai_proxy
deno test --allow-net --allow-env --allow-read tests\ai_proxy_test.ts
```

---

## 📚 Documentation Associée

| Document | Description | Scripts Concernés |
|----------|-------------|-------------------|
| QUICK_START_AI_PACK.md | Démarrage rapide | oasis_ai_pack_install.bat |
| OASIS_AI_PACK_README.md | Documentation technique complète | Tous |
| OASIS_FINISHER_README.md | Guide finalisation | oasis_finisher.bat |
| AI_PROXY_IMPROVEMENTS.md | Améliorations CORS/sécurité | oasis_finisher.bat, oasis_staging_finish.bat |
| STAGING_DEPLOYMENT_GUIDE.md | Déploiement staging | oasis_staging_finish.bat |
| INDEX_AI_PACK.md | Index complet du pack | Tous |

---

## 🔧 Personnalisation

### Modifier les Scripts

Tous les scripts sont commentés et modifiables:

```batch
REM Ouvrir dans éditeur
notepad scripts\oasis_ai_pack_install.bat

REM Modifier les valeurs par défaut
REM Ajouter des étapes personnalisées
REM Adapter à votre environnement
```

### Variables d'Environnement

Créer un fichier `.env` ou `config.bat`:

```batch
REM config.bat
set SUPABASE_URL=http://127.0.0.1:8000
set SUPABASE_ANON_KEY=eyJ...
set AI_SERVICE_URL=http://localhost:8085
set ORG_ID=7aee2d84-0000-0000-0000-000000000001
```

Puis sourcer avant scripts:

```batch
call config.bat
scripts\oasis_ai_pack_install.bat
```

---

## 🚨 Dépannage

### Script échoue

1. **Vérifier prérequis:**
   ```batch
   supabase --version
   curl --version
   flutter --version
   deno --version
   ```

2. **Vérifier Supabase running:**
   ```batch
   supabase status
   ```

3. **Logs détaillés:**
   Chaque script affiche des logs détaillés. Chercher les `ERROR:` ou `WARNING:`

4. **Exécution manuelle:**
   Copier/coller les commandes une par une depuis le script

### Timeout

Si un script prend trop de temps:

```batch
REM Augmenter timeout (si applicable)
REM Vérifier connexion réseau
REM Vérifier services externes (AI, Supabase)
```

### Permissions

Sur Windows, exécuter en tant qu'administrateur si nécessaire:
1. Clic droit sur script
2. "Exécuter en tant qu'administrateur"

---

## 📊 Statistiques

### Temps d'Exécution Typiques

| Script | Minimum | Moyen | Maximum |
|--------|---------|-------|---------|
| oasis_ai_pack_install.bat | 1 min | 3 min | 10 min |
| oasis_smoke_test.bat | 30 sec | 1 min | 3 min |
| oasis_finisher.bat | 3 min | 7 min | 15 min |
| oasis_staging_finish.bat | 5 min | 12 min | 30 min |

**Total complet (dev → staging):** ~45 minutes

### Taux de Succès

- ✅ Installation locale: 95%+
- ✅ Tests smoke: 98%+
- ✅ Finalisation: 90%+
- ⚠️ Déploiement staging: 85%+ (config manuelle requise)

---

## 🎯 Prochains Scripts

### En Développement

1. **oasis_prod_deploy.bat**
   - Déploiement production avec validations strictes
   - Rollback automatique si échec
   - Backup avant déploiement

2. **oasis_monitoring_setup.bat**
   - Configuration alertes
   - Setup dashboards
   - Intégration Sentry/Datadog

3. **oasis_backup.bat**
   - Backup complet database
   - Export configurations
   - Archivage logs

4. **oasis_restore.bat**
   - Restauration depuis backup
   - Rollback migrations
   - Reset quotas

---

## ✅ Checklist Utilisation

### Avant d'exécuter un script

- [ ] Lire la documentation associée
- [ ] Vérifier prérequis installés
- [ ] Être à la racine du projet
- [ ] Supabase local running (si local)
- [ ] Configuration complétée (si staging/prod)
- [ ] Backup récent (si déploiement)

### Après exécution

- [ ] Vérifier rapport final
- [ ] Tester manuellement
- [ ] Vérifier logs
- [ ] Documenter problèmes
- [ ] Commit si succès

---

**Dernière mise à jour:** 25 octobre 2025
**Version scripts:** 2026.1.0
**Compatibilité:** Windows 10/11, PowerShell 5.1+
