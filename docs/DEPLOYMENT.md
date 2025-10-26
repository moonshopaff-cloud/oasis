# Deploiement

## Strategie generale
- Utiliser Docker Compose pour les environnements de preproduction.
- Basculer sur des services managés (Supabase heberge, Cloud Run, Fly.io, etc.) pour la production.
- Stocker les secrets dans un gestionnaire dedie (Vault, AWS Secrets Manager, Doppler).

## CI/CD
- Le dépôt inclut des workflows d’intégration continue pour analyser, tester et construire l’application.
- Définissez les secrets requis dans votre plate‑forme (URLs, clés et tokens) avant d’exécuter un déploiement.
- Prévoyez un environnement de staging pour valider les builds et les fonctions avant bascule en production.
	- Un workflow de health‑checks (staging) vérifie automatiquement la disponibilité du front, des fonctions et du service IA.
	- La synchronisation tarifaire est disponible via un workflow manuel après configuration des secrets.

## Etapes recommandees
1. Construire les images : `make build-web` (frontend) puis `docker build -f infrastructure/docker/edge.Dockerfile`.
2. Pousser les images sur votre registre (GHCR, Docker Hub, ...).
3. Appliquer les migrations : `make migrate` ou `supabase db push --project-dir supabase`.
4. Deployer les Edge Functions conformite : `make deploy-functions` ou `supabase functions deploy export_user_data delete_user_data support_ticket --project-dir supabase`.
5. Deployer l'image frontend sur un CDN / hebergeur statique (CloudFront, Netlify, Vercel).
6. Configurer les webhooks Stripe (`stripe webhook endpoints ...`) vers `edge/stripe_webhook`.

## Ordre d’exécution conseillé
1. Renseigner tous les secrets (staging ou production). Voir `docs/CONFIGURATION.md`.
2. Appliquer les migrations et politiques.
3. Déployer les fonctions.
4. Construire et publier le frontend.
5. (Optionnel) Lancer la synchronisation tarifaire.
6. Lancer les health‑checks (staging) et valider.
7. Basculer en production.

## Configuration
- Backend, authentification et intégrations externes: fournir les URLs, clés et secrets correspondants dans l’environnement de déploiement.
- Sécurité: activer HTTPS, limiter l’accès aux endpoints sensibles, appliquer les politiques et la rotation des secrets.
- Observabilité: activer le reporting d’erreurs et les métriques avant la mise en production.
 - CORS et domaines: définir les origines autorisées (staging + production) pour le frontend et le service IA.

## Observabilite & backup
- Activer les metriques Supabase (stats Postgres).
- Automatiser les sauvegardes via `scripts/backup_db.sh` (stockage chiffre recommande).
- Optionnel : brancher Grafana/Prometheus via `infrastructure/grafana`.
