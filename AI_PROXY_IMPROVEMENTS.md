# Améliorations ai_proxy - Guide d'implémentation

## Vue d'ensemble

Ce document décrit les améliorations de sécurité et de performance pour la fonction edge `ai_proxy`.

## Fichier: supabase/functions/ai_proxy/index.ts

### 1. Helper CORS amélioré

Ajoutez cette fonction au début du fichier (après les imports):

```typescript
/**
 * Helper pour créer des réponses avec headers CORS appropriés
 */
function corsResponse(
  body: BodyInit | null = null,
  init: ResponseInit = {}
): Response {
  const allowOrigin = Deno.env.get('CORS_ALLOW_ORIGIN') ?? '*';
  const headers = new Headers(init.headers || {});

  headers.set('Access-Control-Allow-Origin', allowOrigin);
  headers.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
  headers.set('Access-Control-Allow-Headers',
    'authorization, content-type, x-client-info, apikey');
  headers.set('Access-Control-Max-Age', '86400'); // 24h cache
  headers.set('Vary', 'Origin');

  return new Response(body, { ...init, headers });
}
```

### 2. Gestionnaire OPTIONS

Au début de votre handler `serve()`, ajoutez:

```typescript
serve(async (req) => {
  // Gérer les requêtes OPTIONS (preflight CORS)
  if (req.method === 'OPTIONS') {
    return corsResponse(null, { status: 204 });
  }

  const startedAt = Date.now();
  const latency = () => Date.now() - startedAt;

  // ... reste du code
```

### 3. Wrapper pour toutes les réponses

Remplacez vos retours `new Response()` par `corsResponse()`:

**Avant:**
```typescript
return new Response(JSON.stringify({ ok: false, reason: 'missing_auth' }), {
  status: 401,
  headers: { ...corsHeaders, 'Content-Type': 'application/json' },
});
```

**Après:**
```typescript
return corsResponse(
  JSON.stringify({ ok: false, reason: 'missing_auth', meta: { latency_ms: latency() } }),
  { status: 401, headers: { 'Content-Type': 'application/json' } }
);
```

### 4. Suppression de l'ancien corsHeaders

Si vous avez un objet `corsHeaders` défini globalement, vous pouvez le supprimer car `corsResponse()` le gère:

```typescript
// Supprimer ceci:
// const corsHeaders = {
//   'Access-Control-Allow-Origin': '*',
//   ...
// };
```

### 5. Helper pour réponses JSON

Ajoutez cette fonction utilitaire pour simplifier les réponses JSON:

```typescript
/**
 * Helper pour créer des réponses JSON avec CORS
 */
function jsonResponse(
  status: number,
  body: AIProxyResponse
): Response {
  return corsResponse(
    JSON.stringify(body),
    {
      status,
      headers: { 'Content-Type': 'application/json' }
    }
  );
}
```

Puis utilisez-la partout:

```typescript
// Au lieu de:
return corsResponse(
  JSON.stringify({ ok: false, reason: 'missing_auth', meta: { latency_ms: latency() } }),
  { status: 401, headers: { 'Content-Type': 'application/json' } }
);

// Utilisez:
return jsonResponse(401, {
  ok: false,
  reason: 'missing_auth',
  meta: { latency_ms: latency() }
});
```

## Fichier: supabase/functions/ai_proxy/supabase.toml

Vérifiez que ce fichier contient:

```toml
[functions.ai_proxy]
verify_jwt = true
import_map = "./import_map.json"
```

## Variables d'environnement

Configurez dans Supabase Dashboard > Edge Functions > ai_proxy > Environment:

```bash
# URL de votre service IA
AI_BASE_URL=http://localhost:8085

# Feature flag pour activer/désactiver l'IA
IA_FEATURE_ENABLED=false

# Origine CORS autorisée (production)
CORS_ALLOW_ORIGIN=https://votre-domaine.com

# Pour staging
CORS_ALLOW_ORIGIN=https://staging.votre-domaine.com

# Pour local (ne PAS utiliser en production!)
# CORS_ALLOW_ORIGIN=*
```

## Structure complète recommandée

Voici la structure complète recommandée pour `index.ts`:

```typescript
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.38.4'

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')
const SUPABASE_ANON_KEY = Deno.env.get('SUPABASE_ANON_KEY')
const AI_BASE_URL = (Deno.env.get('AI_BASE_URL') || 'http://localhost:8085').replace(/\/$/, '')
const IA_FEATURE_ENABLED = (Deno.env.get('IA_FEATURE_ENABLED') || '').toLowerCase() === 'true'

// Interfaces
interface AIProxyRequest {
  module: string
  action: string
  payload?: Record<string, unknown>
}

interface AIProxyResponse {
  ok: boolean
  result?: unknown
  reason?: string
  meta?: Record<string, unknown>
}

// Helpers
function corsResponse(
  body: BodyInit | null = null,
  init: ResponseInit = {}
): Response {
  const allowOrigin = Deno.env.get('CORS_ALLOW_ORIGIN') ?? '*';
  const headers = new Headers(init.headers || {});

  headers.set('Access-Control-Allow-Origin', allowOrigin);
  headers.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
  headers.set('Access-Control-Allow-Headers',
    'authorization, content-type, x-client-info, apikey');
  headers.set('Access-Control-Max-Age', '86400');
  headers.set('Vary', 'Origin');

  return new Response(body, { ...init, headers });
}

function jsonResponse(status: number, body: AIProxyResponse): Response {
  return corsResponse(
    JSON.stringify(body),
    { status, headers: { 'Content-Type': 'application/json' } }
  );
}

// Handler principal
serve(async (req) => {
  // OPTIONS preflight
  if (req.method === 'OPTIONS') {
    return corsResponse(null, { status: 204 });
  }

  const startedAt = Date.now();
  const latency = () => Date.now() - startedAt;

  try {
    // Vérification auth
    const authHeader = req.headers.get('Authorization')
    if (!authHeader) {
      return jsonResponse(401, {
        ok: false,
        reason: 'missing_auth',
        meta: { latency_ms: latency() },
      })
    }

    // ... reste de votre logique actuelle ...
    // Utilisez jsonResponse() pour tous les retours

  } catch (error) {
    console.error('AI proxy unexpected error', error)
    return jsonResponse(500, {
      ok: false,
      reason: 'internal_error',
      meta: { latency_ms: latency() },
    })
  }
})
```

## Tests après modification

Après avoir appliqué ces modifications:

### 1. Test local OPTIONS

```bash
curl -i -X OPTIONS http://127.0.0.1:54321/functions/v1/ai_proxy
```

Vérifiez les headers dans la réponse:
- `Access-Control-Allow-Origin`
- `Access-Control-Allow-Methods`
- `Access-Control-Allow-Headers`
- `Access-Control-Max-Age`

### 2. Test POST sans auth

```bash
curl -i -X POST http://127.0.0.1:54321/functions/v1/ai_proxy \
  -H "Content-Type: application/json" \
  -d '{"module":"test","action":"ping"}'
```

Devrait retourner 401 avec headers CORS.

### 3. Test avec JWT

```bash
curl -i -X POST http://127.0.0.1:54321/functions/v1/ai_proxy \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{"module":"test","action":"ping","payload":{}}'
```

### 4. Test depuis le frontend

```typescript
const response = await fetch(`${SUPABASE_URL}/functions/v1/ai_proxy`, {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${jwt}`,
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    module: 'chat',
    action: 'complete',
    payload: { message: 'Hello' }
  })
});

console.log('Status:', response.status);
console.log('CORS headers:', {
  origin: response.headers.get('Access-Control-Allow-Origin'),
  methods: response.headers.get('Access-Control-Allow-Methods'),
});

const data = await response.json();
console.log('Response:', data);
```

## Déploiement

### Local (développement)

```batch
REM Les modifications sont déjà actives avec supabase start
REM Pas besoin de redéployer pour le local
```

### Staging/Production

```batch
REM Déployer la fonction
supabase functions deploy ai_proxy --project-ref YOUR_PROJECT_REF

REM Configurer les variables d'environnement
supabase secrets set ^
  AI_BASE_URL=https://ai.staging.votredomaine.com ^
  IA_FEATURE_ENABLED=true ^
  CORS_ALLOW_ORIGIN=https://staging.votredomaine.com ^
  --project-ref YOUR_PROJECT_REF
```

## Sécurité en production

**⚠️ IMPORTANT: Ne jamais utiliser `CORS_ALLOW_ORIGIN=*` en production!**

Bonnes pratiques:
1. Toujours spécifier une origine exacte en production
2. Utiliser HTTPS uniquement
3. Activer `verify_jwt = true` (déjà fait)
4. Monitorer les logs d'erreur
5. Limiter les quotas par organisation

## Monitoring

Après déploiement, surveillez:

```sql
-- Erreurs récentes
SELECT created_at, module, action, reason, latency_ms
FROM ai_calls_log
WHERE success = false
ORDER BY created_at DESC
LIMIT 20;

-- Latence moyenne par module
SELECT
  module,
  COUNT(*) as calls,
  AVG(latency_ms) as avg_latency,
  MAX(latency_ms) as max_latency
FROM ai_calls_log
WHERE created_at > NOW() - INTERVAL '1 hour'
GROUP BY module
ORDER BY avg_latency DESC;

-- Taux d'erreur
SELECT
  COUNT(CASE WHEN success THEN 1 END)::float / COUNT(*) * 100 as success_rate,
  COUNT(CASE WHEN NOT success THEN 1 END) as error_count
FROM ai_calls_log
WHERE created_at > NOW() - INTERVAL '1 hour';
```

## Dépannage

### CORS errors dans le navigateur

1. Vérifier `CORS_ALLOW_ORIGIN` dans les variables d'environnement
2. Vérifier que l'origine du frontend correspond exactement
3. Vérifier les logs de la fonction edge
4. Tester avec curl pour isoler le problème

### 401 Unauthorized avec JWT valide

1. Vérifier que `verify_jwt = true` dans supabase.toml
2. Vérifier que le JWT n'est pas expiré
3. Vérifier que SUPABASE_URL et SUPABASE_ANON_KEY sont corrects
4. Tester le JWT avec supabase.auth.getUser()

### 503 AI service unreachable

1. Vérifier que AI_BASE_URL pointe vers le bon service
2. Vérifier que le service IA est accessible depuis Supabase Edge
3. Vérifier les firewall rules
4. Tester manuellement: `curl $AI_BASE_URL/api/health`

---

**Dernière mise à jour**: 25 octobre 2025
**Version**: 2026.1.0
