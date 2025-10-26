# OASIS AI Pack - Démarrage Rapide

## ✅ Ce qui a été installé

**Fichiers créés:**
- ✅ Migration: `supabase/migrations/20251025000000_ai_quota_and_logging.sql`
- ✅ Import map: `supabase/functions/ai_proxy/import_map.json`
- ✅ Tests: `supabase/functions/ai_proxy/tests/ai_proxy_test.ts`
- ✅ Script install: `scripts/oasis_ai_pack_install.bat`
- ✅ Script tests: `scripts/oasis_smoke_test.bat`
- ✅ CI workflow: `.github/workflows/supabase_ci.yml` (mis à jour)
- ✅ Documentation: `OASIS_AI_PACK_README.md`

**Base de données:**
- ✅ Table `org_ai_quota` - Quotas IA mensuels
- ✅ Table `ai_calls_log` - Logs d'appels IA
- ✅ Fonction `consume_ai_quota()` - Gestion transactionnelle
- ✅ 4 politiques RLS - Sécurité au niveau lignes

## 🚀 Utilisation immédiate

### 1. Vérifier que tout fonctionne

```batch
REM Tester la fonction SQL
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c "SELECT consume_ai_quota('7aee2d84-0000-0000-0000-000000000001'::uuid, 1);"

REM Vérifier les tables
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c "SELECT COUNT(*) FROM org_ai_quota;"
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c "SELECT COUNT(*) FROM ai_calls_log;"
```

### 2. Tester l'endpoint ai_proxy

```batch
REM OPTIONS (devrait retourner 200 ou 204)
curl -X OPTIONS http://127.0.0.1:54321/functions/v1/ai_proxy

REM POST sans auth (devrait retourner 401)
curl -X POST -H "Content-Type: application/json" -d "{\"module\":\"test\",\"action\":\"ping\"}" http://127.0.0.1:54321/functions/v1/ai_proxy
```

### 3. Exécuter tous les tests de fumée

```batch
scripts\oasis_smoke_test.bat
```

## 📝 Prochaines étapes

1. **Commit les changements**
   ```batch
   git status
   git add .
   git commit -m "feat: add AI quota system and logging infrastructure"
   ```

2. **Configurer les secrets GitHub (si déploiement CI/CD)**
   ```batch
   gh secret set TEST_USER_JWT
   gh secret set STAGING_SUPABASE_URL
   gh secret set STAGING_SUPABASE_ANON_KEY
   gh secret set STAGING_AI_BASE_URL
   ```

3. **Push vers develop**
   ```batch
   git push origin develop
   ```

## 📊 Statistiques actuelles

```batch
REM Quota actuel pour votre organisation
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c "SELECT * FROM org_ai_quota WHERE org_id = '7aee2d84-0000-0000-0000-000000000001'::uuid;"
```

## 🔧 Personnalisation

### Modifier le quota par défaut

```sql
UPDATE org_ai_quota
SET monthly_quota = 10000
WHERE org_id = 'your-org-uuid'::uuid;
```

### Consulter les logs IA

```sql
SELECT created_at, module, action, success, latency_ms
FROM ai_calls_log
WHERE org_id = 'your-org-uuid'::uuid
ORDER BY created_at DESC
LIMIT 20;
```

## ℹ️ Plus d'infos

Consultez `OASIS_AI_PACK_README.md` pour la documentation complète.

---
**Status**: ✅ Installé et testé
**Date**: 25 octobre 2025
