# Oasis Universe IA v2026.1 — Core (sans copilots)

## Vue d'ensemble

- Modèle **pay-as-you-grow** : modules métiers (14,50–29 EUR), skills IA (4,99–9,99 EUR), packs verticaux (19,99–39,99 EUR), offre Oasis Pro (69 EUR, 10 modules + 10 skills + 5 000 actions IA).
- **Marketplace Plus** : catalogue dynamique connecté à `modules_catalog`, filtres par catégorie/type, activation (stub ou edge `checkout_modules_v2`), badges d'état.
- **Mon Compte / Abonnement** : profil utilisateur (table `profiles` si disponible), modules actifs (RPC `get_org_active_modules`), quotas IA (`org_ai_quota`), actions RGPD (export/suppression placeholders), lien facturation.
- **Fondation IA** : tables `modules_catalog`, `org_modules`, `ai_calls_log`, `org_ai_quota`, edge function `ai_proxy` (feature flag OFF, quotas, logs success/erreurs).
- **Branding** : pages Pricing, About, Marketplace, Account intégrées à la navigation (drawer + menu Plus).
- **CI/CD** : pipelines Flutter (analyse, tests, build web) et Supabase (migrations + edge function, secrets IA).
- **Documentation & tests** : README patch, plan de tests, FAQ et check-list de déploiement.

## Prérequis & configuration

1. **Variables d'environnement (`.env` / `.env.example`)**
   ```
   SUPABASE_URL=https://xxx.supabase.co
   SUPABASE_ANON_KEY=public-anon-key
   SUPABASE_SERVICE_ROLE=service-role-key
   AI_BASE_URL=http://localhost:8000
   IA_FEATURE_ENABLED=false
   BRAND_NAME=Oasis
   DEFAULT_LOCALE=fr-FR
   DEFAULT_TIMEZONE=Europe/Paris
   STRIPE_PUBLIC_KEY=pk_test_xxx
   STRIPE_WEBHOOK_SECRET=whsec_xxx
   ```
   Ajouter également les secrets requis par les fonctions existantes (`checkout_modules`, `marketplace_activate`, `rgpd_*`).

2. **Migrations PostgreSQL**
   ```
   supabase db push
   # ou
   psql $DATABASE_URL -f sql/2026_01_oasis_universe_patch.sql
   ```
   Tables créées/ajoutées (idempotentes) :
   - `modules_catalog` (catalogue modulaire, seed 13 entrées de base)
   - `org_modules` (activation par organisation)
   - `ai_calls_log` (journal IA avec `reason`, `metadata`)
   - `org_ai_quota` (quota mensuel, reset auto)
   - Fonction `get_org_active_modules`, triggers `reset_ai_quota_if_needed`, `update_updated_at_column`

3. **Edge function `ai_proxy`**
   ```
   supabase functions deploy ai_proxy
   supabase secrets set \
     SUPABASE_URL=https://xxx.supabase.co \
     SUPABASE_ANON_KEY=public-anon-key \
     AI_BASE_URL=http://localhost:8000 \
     IA_FEATURE_ENABLED=false
   ```
   Comportement : JWT obligatoire, vérification des quotas (`org_ai_quota`), retour 403 `ia_disabled` tant que le flag n'est pas activé, logging systématique dans `ai_calls_log`, fallback réseau géré (`ai_service_unreachable`).

4. **Frontend Flutter**
   ```
   cd frontend_flutter
   flutter pub get
   flutter build web --release
   ```
   Nouvelles routes : `/marketplace-2026`, `/pricing`, `/about`, `/account-2026`.

## Fonctionnalités livrées

- **Marketplace Plus**
  - Grille responsive, filtres catégorie/type/recherche, badge "Actif".
  - Activation : tentative `checkout_modules_v2`, fallback `org_modules.upsert`.
  - Détails module : description, note légale, tarification formatée (`NumberFormat`).
  - Multi-langue ready via helper `context.t(key, fallback)`.

- **Mon Compte / Abonnement**
  - Profil (`profiles` si présent) : nom, locale, email (lecture seule).
  - Modules actifs : RPC `get_org_active_modules`, prix, date, type.
  - Quotas IA : `org_ai_quota`, jauge `LinearProgressIndicator`, message si non configuré.
  - Section RGPD : boutons export/suppression (snackbars placeholder).
  - Facturation : message TODO + bouton vers `/billing`.

- **Pages Marketing**
  - Pricing : 4 cartes (Starter, Core, Skills IA, Oasis Pro) + FAQ.
  - About : vision, valeurs, RGPD, support.
  - Navigation : drawer/rail + menu "Plus" enrichi (Tarifs, A propos, Mon compte).

- **Feature flags IA**
  - `frontend_flutter/lib/services/ai_feature_flags.dart` : toutes les options à `false`, base URL 8000.
  - Pas d'exposition de copilots dans l'UI (uniquement Skills IA listés pour activation).

## Activer l'IA lors d'une future release (v2026.2)

1. Mettre `IA_FEATURE_ENABLED=true` dans Supabase (secrets + `.env`).
2. Passer `AiFlags.enabled = true`, `showCopilots = true` (et options associées).
3. Déployer les copilots (CRM/Stock/Support) et la navigation correspondante.
4. Vérifier quotas et journaux (`ai_calls_log`) pour monitoring.

## FAQ rapide

- **Pourquoi l'IA est-elle bloquée ?**  
  Pour garantir une fondation robuste (quotas/logs) avant l'arrivée des copilots v2026.2.

- **Peut-on activer les skills IA sans IA Proxy ?**  
  Oui, l'activation prépare la facturation et les quotas. Les appels IA restent bloqués tant que `IA_FEATURE_ENABLED=false`.

- **Les migrations sont-elles sûres ?**  
  Toutes les créations sont `CREATE IF NOT EXISTS` / `ON CONFLICT DO NOTHING`. Aucun DROP.

- **Bilans RGPD ?**  
  Export/Suppression exposés côté UI, edge functions à compléter (placeholders + toasts).

- **CI/CD ?**  
  - `flutter_ci.yml` : analyse, tests, build web.  
  - `supabase_ci.yml` : migrations (dry-run + apply), vérifications tables, lint Deno, déploiement `ai_proxy`, secrets (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `AI_BASE_URL`, `IA_FEATURE_ENABLED`).

## Limitations connues

- Pas de copilots ni d'automatisations IA (prévu v2026.2).
- Checkout modules : fallback insertion `org_modules` (stub) en attendant l'intégration Stripe.
- Historique facturation : placeholder UI uniquement.
- Export/Suppression RGPD : edge functions à brancher (snackbars informatifs).

## Commandes utiles

```
# Lancer les tests Flutter
flutter analyze
flutter test --coverage

# Déploiement edge function local
supabase functions serve --env-file ../.env

# Vérifier les tables clés
supabase db query "select * from modules_catalog limit 5;"
supabase db query "select * from ai_calls_log order by created_at desc limit 5;"
```

## Livrables attendus

- Screenshots Marketplace / Mon Compte / Pricing dans le rapport d'acceptation.
- Exemple JSON `modules_catalog` (5 entrées) redigé/anonymisé.
- Résultat migration (`supabase db push`) dans le log CI.
- Mention explicite : « Copilots intentionnellement exclus de cette version ».

