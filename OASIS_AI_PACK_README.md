# OASIS 2026 - AI Foundation Pack v2026.1

## Vue d'ensemble

Ce pack installe les composants essentiels pour la gestion des quotas IA et le logging dans OASIS 2026:

- **Tables de base de données**: `org_ai_quota`, `ai_calls_log`
- **Fonction SQL**: `consume_ai_quota()` pour la gestion transactionnelle des quotas
- **Politiques RLS**: Sécurité au niveau des lignes pour toutes les tables
- **Tests Deno**: Suite de tests pour la fonction edge `ai_proxy`
- **Scripts d'installation**: Windows batch scripts pour automatisation
- **CI/CD**: Workflow GitHub Actions pour tests automatisés

## Fichiers créés

```
supabase/
├── migrations/
│   └── 20251025000000_ai_quota_and_logging.sql    # Migration principale
└── functions/
    └── ai_proxy/
        ├── import_map.json                         # Dépendances Deno
        ├── index.ts                                # Fonction edge (existant)
        └── tests/
            └── ai_proxy_test.ts                    # Suite de tests

scripts/
├── oasis_ai_pack_install.bat                       # Installation Windows
└── oasis_smoke_test.bat                            # Tests de fumée

.github/workflows/
└── supabase_ci.yml                                 # CI mise à jour
```

## Installation

### Prérequis

✅ **Obligatoires:**
- Supabase CLI installé et configuré
- PostgreSQL accessible (local: 127.0.0.1:54322)
- Git
- curl

⚠️ **Optionnels (pour les tests):**
- Deno runtime (pour les tests edge)
- Flutter SDK (pour les tests frontend)

### Installation rapide

```batch
REM Exécuter depuis la racine du projet OASIS
scripts\oasis_ai_pack_install.bat
```

Ce script va:
1. Vérifier les prérequis
2. Appliquer la migration SQL
3. Vérifier les tables créées
4. Tester la fonction `consume_ai_quota`
5. Tester les endpoints `ai_proxy`
6. Exécuter les tests Deno (si Deno est installé)
7. Vérifier Flutter (si disponible)

### Installation manuelle

```batch
REM 1. Appliquer la migration
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres ^
  -f supabase\migrations\20251025000000_ai_quota_and_logging.sql

REM 2. Vérifier les tables
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres ^
  -c "SELECT tablename FROM pg_tables WHERE tablename IN ('org_ai_quota', 'ai_calls_log');"

REM 3. Tester la fonction
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres ^
  -c "SELECT consume_ai_quota('7aee2d84-0000-0000-0000-000000000001'::uuid, 1);"
```

## Composants

### 1. Table: `org_ai_quota`

Suivi des quotas IA mensuels par organisation.

**Colonnes principales:**
- `org_id`: UUID de l'organisation (clé primaire)
- `monthly_quota`: Limite mensuelle (défaut: 5000)
- `used_this_month`: Utilisé ce mois
- `reset_at`: Date de dernier reset
- `created_at`, `updated_at`: Timestamps

**Contraintes:**
- Quota positif
- Utilisé positif
- Utilisé ≤ Quota

**Politiques RLS:**
- `org_ai_quota_select`: Membres actifs peuvent consulter
- `org_ai_quota_update`: Admins/owners peuvent modifier

### 2. Table: `ai_calls_log`

Log détaillé de tous les appels IA via `ai_proxy`.

**Colonnes principales:**
- `id`: UUID unique
- `org_id`, `user_id`: Références organisation/utilisateur
- `module`, `action`: Module IA et action appelée
- `prompt`, `output`: Payload d'entrée/sortie (JSON stringifié)
- `success`: Booléen de succès
- `reason`: Raison d'échec (si applicable)
- `latency_ms`: Latence en millisecondes
- `metadata`: JSONB pour données additionnelles
- `created_at`: Timestamp

**Index optimisés:**
- Par organisation
- Par utilisateur
- Par date (DESC)
- Par module/action
- Par succès

**Politiques RLS:**
- `ai_calls_log_select`: Membres actifs peuvent consulter
- `ai_calls_log_insert`: Service role ou utilisateur authentifié

### 3. Fonction: `consume_ai_quota()`

Consomme du quota IA de manière transactionnelle avec verrouillage pessimiste.

**Signature:**
```sql
public.consume_ai_quota(p_org_id uuid, p_used integer)
RETURNS TABLE (org_id uuid, monthly_quota integer, used_this_month integer)
```

**Comportement:**
1. Vérifie que `p_used > 0`
2. Verrouille la ligne quota avec `FOR UPDATE`
3. Crée la ligne si inexistante (défaut 5000)
4. Vérifie que quota ne sera pas dépassé
5. Met à jour `used_this_month`
6. Retourne le nouveau status

**Exceptions:**
- `Invalid usage increment` si p_used ≤ 0
- `quota exceeded` si dépassement

**Usage:**
```sql
SELECT * FROM consume_ai_quota('org-uuid-here'::uuid, 1);
```

### 4. Edge Function: `ai_proxy`

Fonction edge Deno déjà existante, maintenant complétée avec:

**Import Map (`import_map.json`):**
```json
{
  "imports": {
    "std/": "https://deno.land/std@0.207.0/",
    "@supabase/supabase-js": "https://esm.sh/@supabase/supabase-js@2.43.4"
  }
}
```

**Tests (`tests/ai_proxy_test.ts`):**
- OPTIONS CORS headers
- POST sans JWT → 401
- POST avec body invalide → 400
- POST sans module/action → 400
- POST avec IA désactivée → 403
- Tracking de latence

### 5. Scripts Windows

#### `oasis_ai_pack_install.bat`

Script d'installation complet avec 10 étapes:
1. Vérification prérequis (Supabase CLI, Deno, Flutter)
2. Application migration
3. Vérification tables
4. Test fonction SQL
5-6. Tests endpoints ai_proxy
7. Tests Deno
8. Analyse Flutter (optionnel)
9. Status Git
10. Résumé installation

#### `oasis_smoke_test.bat`

Tests de fumée complets:
- **Database**: organisations, modules, org_ai_quota, ai_calls_log, consume_ai_quota
- **Edge functions**: ai_proxy OPTIONS/POST, marketplace_activate
- **Frontend**: build web, serveur HTTP
- **AI Service**: health endpoint
- **Modules**: count et catégories

**Usage:**
```batch
scripts\oasis_smoke_test.bat
```

## CI/CD GitHub Actions

### Nouveau job: `edge-smoke`

Ajouté au workflow `.github/workflows/supabase_ci.yml`:

```yaml
edge-smoke:
  runs-on: ubuntu-latest
  needs: [validate-migrations, validate-edge-functions]
  steps:
    - Checkout code
    - Setup Supabase CLI + Deno
    - Start local Supabase
    - Run ai_proxy Deno tests
    - Stop Supabase
```

**Déclenchement:** Après validation migrations + edge functions

**Variables d'environnement requises:**
- `TEST_USER_JWT`: Token JWT d'un utilisateur test
- `EDGE_AI_PROXY_URL`: URL du proxy (défaut: http://127.0.0.1:54321/functions/v1/ai_proxy)

### Secrets GitHub requis

Pour le déploiement staging/production, configurez:

```
SUPABASE_ACCESS_TOKEN          # Token d'accès Supabase
STAGING_SUPABASE_PROJECT_REF   # Ref du projet staging
STAGING_SUPABASE_URL           # URL staging
STAGING_SUPABASE_ANON_KEY      # Clé anon staging
STAGING_AI_BASE_URL            # URL AI service staging
TEST_USER_JWT                  # JWT utilisateur test (CI)
```

## Utilisation

### Créer un quota pour une organisation

```sql
INSERT INTO org_ai_quota (org_id, monthly_quota)
VALUES ('your-org-uuid'::uuid, 10000);
```

### Consommer du quota

```sql
-- Consomme 5 unités
SELECT * FROM consume_ai_quota('org-uuid'::uuid, 5);

-- Résultat:
--   org_id | monthly_quota | used_this_month
-- ---------+---------------+-----------------
--   xxx    |         10000 |               5
```

### Consulter les logs IA

```sql
-- Derniers appels IA
SELECT
  created_at,
  module,
  action,
  success,
  latency_ms
FROM ai_calls_log
WHERE org_id = 'your-org-uuid'::uuid
ORDER BY created_at DESC
LIMIT 20;

-- Statistiques par module
SELECT
  module,
  COUNT(*) as total_calls,
  SUM(CASE WHEN success THEN 1 ELSE 0 END) as successful,
  AVG(latency_ms) as avg_latency_ms
FROM ai_calls_log
WHERE org_id = 'your-org-uuid'::uuid
  AND created_at > NOW() - INTERVAL '7 days'
GROUP BY module
ORDER BY total_calls DESC;
```

### Appeler ai_proxy depuis le frontend

```typescript
const response = await fetch(`${SUPABASE_URL}/functions/v1/ai_proxy`, {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${userJWT}`,
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    module: 'chat',
    action: 'complete',
    payload: {
      messages: [{ role: 'user', content: 'Hello!' }]
    }
  })
});

const data = await response.json();
// {
//   ok: true,
//   result: { ... },
//   meta: { latency_ms: 234, quota: { used: 15, limit: 5000 } }
// }
```

## Tests

### Tests SQL

```batch
REM Test création quota
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c ^
  "INSERT INTO org_ai_quota (org_id) VALUES (gen_random_uuid());"

REM Test consommation quota
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c ^
  "SELECT consume_ai_quota('org-uuid'::uuid, 10);"

REM Test dépassement quota
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c ^
  "SELECT consume_ai_quota('org-uuid'::uuid, 999999);"
```

### Tests Deno

```batch
cd supabase\functions\ai_proxy
set EDGE_AI_PROXY_URL=http://127.0.0.1:54321/functions/v1/ai_proxy
deno test --allow-net --allow-env --allow-read tests\ai_proxy_test.ts
```

### Tests d'intégration

```batch
REM Lancer tous les tests de fumée
scripts\oasis_smoke_test.bat
```

## Dépannage

### Migration échoue avec "org_members.deleted_at does not exist"

✅ **Corrigé:** La migration utilise maintenant `status = 'active'` au lieu de `deleted_at IS NULL`

### Tables déjà existantes

```sql
-- Supprimer et recréer
DROP TABLE IF EXISTS org_ai_quota CASCADE;
DROP TABLE IF EXISTS ai_calls_log CASCADE;

-- Réappliquer
psql ... -f supabase\migrations\20251025000000_ai_quota_and_logging.sql
```

### Fonction consume_ai_quota non trouvée

```sql
-- Vérifier existence
SELECT proname FROM pg_proc WHERE proname = 'consume_ai_quota';

-- Si vide, réappliquer migration
```

### Tests Deno échouent

```batch
REM Vérifier Deno installé
where deno

REM Installer Deno (Windows)
REM Voir: https://deno.land/

REM Vérifier URL correcte
echo %EDGE_AI_PROXY_URL%
```

### ai_proxy retourne 503

- Vérifier que Supabase est démarré: `supabase status`
- Vérifier que AI service tourne: `curl http://localhost:8085/api/health`
- Vérifier variable `AI_BASE_URL` dans les secrets edge function

## Maintenance

### Reset quotas mensuels

```sql
-- Fonction cron à ajouter (exemple)
CREATE OR REPLACE FUNCTION reset_monthly_quotas()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE org_ai_quota
  SET used_this_month = 0,
      reset_at = NOW()
  WHERE reset_at IS NULL
     OR reset_at < DATE_TRUNC('month', NOW());
END;
$$;

-- Appeler manuellement
SELECT reset_monthly_quotas();
```

### Archiver anciens logs

```sql
-- Supprimer logs > 90 jours
DELETE FROM ai_calls_log
WHERE created_at < NOW() - INTERVAL '90 days';

-- Ou archiver dans une table séparée
CREATE TABLE ai_calls_log_archive AS
SELECT * FROM ai_calls_log
WHERE created_at < NOW() - INTERVAL '90 days';

DELETE FROM ai_calls_log
WHERE created_at < NOW() - INTERVAL '90 days';
```

## Prochaines étapes

1. **Configurer les secrets GitHub**
   ```batch
   gh secret set TEST_USER_JWT
   gh secret set STAGING_SUPABASE_URL
   gh secret set STAGING_AI_BASE_URL
   ```

2. **Tester en local**
   ```batch
   scripts\oasis_ai_pack_install.bat
   scripts\oasis_smoke_test.bat
   ```

3. **Commit et push**
   ```batch
   git add .
   git commit -m "feat: add AI quota tables, consume_ai_quota function, and edge tests"
   git push origin develop
   ```

4. **Vérifier CI/CD**
   - Vérifier que le workflow `edge-smoke` passe sur GitHub Actions
   - Vérifier le déploiement staging automatique

5. **Déployer en production**
   ```batch
   git checkout main
   git merge develop
   git push origin main
   ```

## Support

Pour toute question ou problème:
1. Consulter les logs: `supabase status` et vérifier les containers Docker
2. Exécuter smoke tests: `scripts\oasis_smoke_test.bat`
3. Vérifier la documentation Supabase: https://supabase.com/docs
4. Vérifier les workflows GitHub Actions pour les erreurs CI/CD

---

**Version**: 2026.1.0
**Date**: 25 octobre 2025
**Status**: ✅ Testé et opérationnel
