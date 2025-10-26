# Installation locale

## Prérequis
- Docker & Docker Compose
- Node.js 18+ (pour Supabase CLI et outils front)
- Flutter 3.24+
- Deno 1.45+

## Étapes
1. `cp .env.example .env` puis renseigner les clés Supabase, Stripe, SMTP, etc.
2. `make init` pour générer `.env` (facultatif si déjà fait) et vérifier les dépendances.
3. `make up` pour démarrer Postgres, Supabase, Edge et le frontend.
4. `make migrate` pour appliquer les migrations (`supabase/migrations`).
5. `make seed` pour insérer les modules freemium.
6. Accéder au frontend sur `http://localhost:8080` et compléter l'onboarding.

## Comptes de test
- Invitez des membres via l'UI pour vérifier les rôles Owner/Admin/Manager/Staff/Auditor.
- Utilisez Stripe test (`STRIPE_SECRET_KEY=sk_test...`) et un webhook local (`stripe listen` + tunnel) pour valider la marketplace.
