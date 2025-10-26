# Configuration requise (secrets & URLs)

Fournir ces valeurs dans vos environnements (staging/production) avant déploiement.

## Backend / Auth / Base de données
- URL du backend
- Clé publique (client) et clé de service (administration)
- Paramètres d’authentification

## Fonctions & intégrations
- Secrets de signature des webhooks
- Clés des prestataires externes (paiement, e‑commerce, etc.)
- Variables liées aux fonctions (timeouts, quotas, options sécurité)

## IA locale (service)
- Secret de licence IA
- Origines CORS autorisées (production)
- Modèle local ou mode mock (selon l’environnement)
- URL d’accès utilisée par le frontend

## Frontend / CDN
- Domaine final (prod) et domaine de staging
- En‑têtes de sécurité (CSP, HSTS, etc.)

## CI/CD (secrets)
- URLs de santé (staging): FRONTEND_HEALTH_URL, EDGE_HEALTH_URLS (liste), AI_HEALTH_URL
- Paramètres de synchronisation tarifaire (si utilisé): SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY

Note: Exploitez un gestionnaire de secrets et séparez STRICTEMENT staging et production.
