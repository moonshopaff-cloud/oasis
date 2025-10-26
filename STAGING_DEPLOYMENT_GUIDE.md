# Guide de Déploiement Staging - OASIS 2026

## 📋 Vue d'ensemble

Ce guide décrit le processus complet de déploiement de l'infrastructure IA OASIS 2026 en environnement staging.

## 🎯 Objectifs

1. Déployer les migrations SQL (org_ai_quota, ai_calls_log)
2. Déployer l'edge function ai_proxy avec JWT verification
3. Configurer les variables d'environnement
4. Seed les données de test
5. Valider avec smoke tests
6. Obtenir rapport d'acceptation complet

## 📋 Prérequis

### Obligatoires

- ✅ Supabase CLI installé et configuré
- ✅ Projet Supabase créé (staging)
- ✅ Access token Supabase
- ✅ curl installé
- ✅ Git repository configuré

### Informations Requises

Avant d'exécuter le script, récupérez ces informations:

#### 1. SUPABASE_REF

**Où le trouver:**
- Dashboard Supabase > Settings > General > Reference ID
- Format: `abcdefghijklmnop`
- Exemple: `xyzabcdef123`

#### 2. EDGE_URL

**Format:** `https://[SUPABASE_REF].functions.supabase.co`
- **Sans** le `/` final
- Exemple: `https://xyzabcdef123.functions.supabase.co`

#### 3. AI_BASE_URL

**Service IA backend:**
- URL de votre service FastAPI IA
- Doit être accessible depuis Supabase Edge
- Format: `http://[IP_OU_DNS]:8085`
- Exemple: `http://10.0.0.12:8085` ou `https://ai-staging.votredomaine.com`

#### 4. CORS_ALLOW_ORIGIN

**Frontend staging:**
- URL exacte de votre frontend staging
- **Avec** le protocole HTTPS
- Format: `https://staging.votredomaine.com`
- **Pas de** wildcard `*` en staging!

#### 5. TEST_USER_JWT

**Token utilisateur test:**

Méthode 1 - Via frontend:
```javascript
// Dans console navigateur après login
console.log(supabase.auth.session().access_token)
```

Méthode 2 - Via API:
```bash
curl -X POST https://[SUPABASE_REF].supabase.co/auth/v1/token?grant_type=password \
  -H "apikey: [ANON_KEY]" \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

Méthode 3 - Via CLI:
```bash
supabase db query "SELECT * FROM auth.users WHERE email = 'test@example.com';"
# Utiliser l'id avec un JWT generator
```

#### 6. ORG_ID & ORG_NAME

**Organisation de test:**
- `ORG_ID`: UUID de l'organisation (peut être généré)
- `ORG_NAME`: Nom descriptif
- Défaut: `7aee2d84-0000-0000-0000-000000000001` / `Demo OASIS 2026`

## 🚀 Installation

### Étape 1: Récupérer les informations

Créez un fichier `staging_config.txt` avec vos valeurs:

```
SUPABASE_REF=abcdefghijk123
EDGE_URL=https://abcdefghijk123.functions.supabase.co
AI_BASE_URL=http://10.0.0.12:8085
CORS_ALLOW_ORIGIN=https://staging.oasis-demo.com
TEST_USER_JWT=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
ORG_ID=7aee2d84-0000-0000-0000-000000000001
ORG_NAME=Demo OASIS 2026
```

### Étape 2: Éditer le script

Ouvrir `scripts/oasis_staging_finish.bat` et remplacer les valeurs TODO:

```batch
REM AVANT:
set SUPABASE_REF=TODO_VOTRE_SUPABASE_REF
set EDGE_URL=https://TODO_VOTRE_PROJET.functions.supabase.co

REM APRES:
set SUPABASE_REF=abcdefghijk123
set EDGE_URL=https://abcdefghijk123.functions.supabase.co
```

### Étape 3: Exécuter le script

```batch
REM Depuis la racine du projet
scripts\oasis_staging_finish.bat
```

## 📝 Déroulement du Script

### [1/10] Lier le projet Supabase

Connecte le CLI local au projet staging.

**Commande:**
```bash
supabase link --project-ref VOTRE_REF
```

**Résultat attendu:**
```
Linked to project: your-project
```

### [2/10] Push migrations

Applique toutes les migrations SQL au projet staging.

**Commande:**
```bash
supabase db push
```

**Tables créées:**
- `org_ai_quota`
- `ai_calls_log`

**Fonction créée:**
- `consume_ai_quota(uuid, int)`

**Policies créées:**
- 4 RLS policies

### [3/10] Configuration ai_proxy

Vérifie/crée les fichiers de configuration:

**Fichiers:**
- `supabase/functions/ai_proxy/supabase.toml`
- `supabase/functions/ai_proxy/import_map.json`

**Contenu supabase.toml:**
```toml
[functions.ai_proxy]
verify_jwt = true
import_map = "./import_map.json"
```

### [4/10] Déploiement Edge Function

Déploie la fonction `ai_proxy` en staging.

**Commande:**
```bash
supabase functions deploy ai_proxy --project-ref VOTRE_REF
```

**URL résultante:**
```
https://VOTRE_REF.functions.supabase.co/ai_proxy
```

### [5/10] Variables d'Environnement

Configure les variables pour l'edge function.

**Via CLI (si supporté):**
```bash
supabase secrets set \
  AI_BASE_URL=... \
  IA_FEATURE_ENABLED=false \
  CORS_ALLOW_ORIGIN=...
```

**Configuration Manuelle (Dashboard):**

Si la CLI échoue, configurer manuellement:

1. Ouvrir: https://app.supabase.com/project/VOTRE_REF/functions
2. Cliquer sur: `ai_proxy`
3. Onglet: Settings > Environment Variables
4. Ajouter:

| Variable | Valeur | Description |
|----------|--------|-------------|
| AI_BASE_URL | `http://10.0.0.12:8085` | URL service IA |
| IA_FEATURE_ENABLED | `false` | Feature flag (activer plus tard) |
| CORS_ALLOW_ORIGIN | `https://staging.votredomaine.com` | CORS whitelist |
| SUPABASE_URL | `https://VOTRE_REF.supabase.co` | URL Supabase |
| SUPABASE_ANON_KEY | `eyJ...` | Anon key (depuis dashboard) |

### [6/10] Seed Organisation

Crée l'organisation de test avec module IA et quota.

**SQL exécuté:**
```sql
-- Organisation
INSERT INTO organisations (id, name)
VALUES ('ORG_ID', 'ORG_NAME')
ON CONFLICT (id) DO NOTHING;

-- Module IA activé
INSERT INTO organisation_modules (org_id, module_id, status)
SELECT 'ORG_ID', m.id, 'active'
FROM modules m WHERE m.code = 'ia_generic_rag'
ON CONFLICT DO UPDATE SET status = 'active';

-- Quota initial
INSERT INTO org_ai_quota (org_id, monthly_quota, used_this_month)
VALUES ('ORG_ID', 5000, 0)
ON CONFLICT (org_id) DO NOTHING;
```

### [7/10] Smoke Tests Edge

Teste l'edge function avec différents scénarios.

#### Test 1: CORS OPTIONS

**Commande:**
```bash
curl -i -X OPTIONS https://VOTRE_REF.functions.supabase.co/ai_proxy \
  -H "Origin: https://staging.votredomaine.com"
```

**Attendu:**
```
HTTP/2 200 OK
Access-Control-Allow-Origin: https://staging.votredomaine.com
Access-Control-Allow-Methods: POST, OPTIONS
Access-Control-Allow-Headers: authorization, content-type, ...
```

#### Test 2: POST sans JWT (401)

**Commande:**
```bash
curl -X POST https://VOTRE_REF.functions.supabase.co/ai_proxy \
  -H "Content-Type: application/json" \
  -d '{"module":"test","action":"ping"}'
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

**Commande:**
```bash
curl -X POST https://VOTRE_REF.functions.supabase.co/ai_proxy \
  -H "Authorization: Bearer JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"module":"ia_generic_rag","action":"generate","payload":{"prompt":"test"}}'
```

**Attendu:**
```json
HTTP 403
{
  "ok": false,
  "reason": "ia_disabled",
  "meta": {"latency_ms": 45}
}
```

### [8/10] Activation IA

**Action manuelle requise:**

1. Dashboard > Functions > ai_proxy > Settings
2. Modifier `IA_FEATURE_ENABLED` = `true`
3. Sauvegarder

**Puis test avec JWT, IA ON:**

**Attendu:**
```json
HTTP 200
{
  "ok": true,
  "result": { ... },
  "meta": {
    "latency_ms": 234,
    "quota": {"used": 1, "limit": 5000}
  }
}
```

### [9/10] Vérification Effets

Vérifie que les appels ont bien eu des effets.

**Quota:**
```sql
SELECT org_id, monthly_quota, used_this_month
FROM org_ai_quota
WHERE org_id = 'ORG_ID';
```

**Résultat attendu:**
```
org_id      | monthly_quota | used_this_month
------------+---------------+-----------------
ORG_ID      |          5000 |               1
```

**Logs:**
```sql
SELECT created_at, module, action, success, reason, latency_ms
FROM ai_calls_log
WHERE org_id = 'ORG_ID'
ORDER BY created_at DESC
LIMIT 5;
```

**Résultat attendu:**
- Appels loggés avec success=true/false
- Latences enregistrées
- Raisons d'échec si applicable

### [10/10] Rapport d'Acceptation

Génère un rapport complet du déploiement.

**Sections:**
- ✅ Database (tables, fonction, policies)
- ✅ Edge Function (déploiement, config)
- ✅ Tests Smoke (CORS, auth, feature flag)
- ✅ Configuration (variables env)
- 📋 Prochaines étapes

## ✅ Validation Complète

### Checklist Post-Déploiement

- [ ] Migrations SQL appliquées
- [ ] Tables créées (org_ai_quota, ai_calls_log)
- [ ] Fonction consume_ai_quota() testée
- [ ] Edge function ai_proxy déployée
- [ ] Variables d'environnement configurées
- [ ] CORS OPTIONS retourne headers corrects
- [ ] POST sans JWT retourne 401
- [ ] POST avec IA OFF retourne 403
- [ ] POST avec IA ON retourne 200
- [ ] Quota décrémenté après appel
- [ ] Logs créés dans ai_calls_log
- [ ] Rapport d'acceptation généré

### Tests Additionnels

#### Test Frontend

```typescript
const aiService = new AiService(
  proxyUrl: 'https://VOTRE_REF.functions.supabase.co/ai_proxy',
  jwt: userJWT,
);

const result = await aiService.callAction(
  module: 'ia_generic_rag',
  action: 'generate',
  payload: {'prompt': 'Test depuis staging'},
);

console.log('Résultat:', result);
```

#### Test Quota Exceeded

```sql
-- Simuler quota dépassé
UPDATE org_ai_quota
SET used_this_month = monthly_quota
WHERE org_id = 'ORG_ID';

-- Tester appel (devrait retourner 429)
```

#### Test Latence

```sql
SELECT
  module,
  AVG(latency_ms) as avg_latency,
  MIN(latency_ms) as min_latency,
  MAX(latency_ms) as max_latency
FROM ai_calls_log
GROUP BY module;
```

## 🔧 Dépannage

### Erreur: "Project not linked"

**Solution:**
```bash
supabase link --project-ref VOTRE_REF
```

### Erreur: "Migration failed"

**Causes possibles:**
1. Tables déjà existantes
2. Permissions insuffisantes
3. Syntax error dans migration

**Solution:**
```bash
# Vérifier remote schema
supabase db pull

# Comparer avec local
supabase db diff
```

### Erreur: "Edge function deploy failed"

**Vérifier:**
1. supabase.toml valide
2. import_map.json valide
3. index.ts sans erreur de syntaxe

**Logs:**
```bash
supabase functions inspect ai_proxy
```

### CORS errors

**Vérifier:**
1. CORS_ALLOW_ORIGIN exact (protocole + domaine)
2. Pas de `/` final
3. Headers dans réponse OPTIONS

**Test:**
```bash
curl -i -X OPTIONS URL -H "Origin: ORIGIN"
```

### 401 avec JWT valide

**Vérifier:**
1. JWT non expiré
2. verify_jwt = true dans supabase.toml
3. SUPABASE_URL et SUPABASE_ANON_KEY corrects

### 503 AI service unreachable

**Vérifier:**
1. AI_BASE_URL accessible depuis edge
2. Service IA running
3. Firewall rules
4. Network routing

**Test:**
```bash
curl http://AI_BASE_URL/api/health
```

## 📊 Monitoring

### Métriques Importantes

#### Taux de Succès

```sql
SELECT
  COUNT(CASE WHEN success THEN 1 END)::float / COUNT(*) * 100 as success_rate
FROM ai_calls_log
WHERE created_at > NOW() - INTERVAL '1 hour';
```

#### Latence Moyenne

```sql
SELECT
  module,
  AVG(latency_ms) as avg_ms,
  PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY latency_ms) as p95_ms
FROM ai_calls_log
WHERE created_at > NOW() - INTERVAL '1 day'
GROUP BY module;
```

#### Usage Quota

```sql
SELECT
  o.name,
  q.used_this_month,
  q.monthly_quota,
  (q.used_this_month::float / q.monthly_quota * 100) as usage_percent
FROM org_ai_quota q
JOIN organisations o ON o.id = q.org_id
ORDER BY usage_percent DESC;
```

### Alertes Recommandées

1. **Quota > 80%**: Email admin
2. **Taux erreur > 10%**: Slack notification
3. **Latence p95 > 5s**: Investigation
4. **0 appels pendant 1h**: Service peut-être down

## 📋 Prochaines Étapes

### Immédiat

1. ✅ Tester depuis frontend staging
2. ✅ Vérifier logs en continu
3. ✅ Documenter comportements observés

### Court Terme

1. Configurer monitoring (Sentry, Datadog, etc.)
2. Mettre en place alertes
3. Tests de charge
4. Documentation utilisateur

### Moyen Terme

1. Optimiser latences
2. Tuning quotas par plan
3. A/B testing features IA
4. Feedback utilisateurs

### Long Terme

1. Déploiement production (répéter ce process)
2. Multi-région
3. Auto-scaling
4. Analytics avancées

---

**Version**: 2026.1.0
**Date**: 25 octobre 2025
**Auteur**: OASIS Team
**Status**: ✅ Production Ready
