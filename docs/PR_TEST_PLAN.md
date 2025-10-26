# Plan de test — Patch Oasis Universe IA v2026.1

## 1. Base de données
- [ ] `supabase db push` ou `psql -f sql/2026_01_oasis_universe_patch.sql` sans erreur.
- [ ] Tables présentes : `modules_catalog`, `org_modules`, `ai_calls_log`, `org_ai_quota`.
- [ ] RLS : `SELECT` limité aux membres d'organisation, `INSERT` sur `ai_calls_log` via `auth.uid()`.
- [ ] Seed catalogue : 8 modules `business`, 2 skills IA, 3 packs verticaux (`SELECT code, kind FROM modules_catalog ORDER BY code;`).
- [ ] Fonction `get_org_active_modules` renvoie des lignes pour une organisation de test.
- [ ] Triggers : `reset_ai_quota_if_needed`, `update_updated_at_column` correctement installés (`SELECT tgname FROM pg_trigger WHERE tgname LIKE 'trigger_%ai_quota%';`).

## 2. Edge function `ai_proxy`
- [ ] `deno lint`, `deno fmt --check`, `deno check index.ts` : OK.
- [ ] Appel sans Authorization → 401 `missing_auth`.
- [ ] Appel avec JWT valide + IA désactivée (`IA_FEATURE_ENABLED=false`) → 403 `ia_disabled`, entrée `ai_calls_log` (`success=false`, `reason='ia_disabled'`).
- [ ] Quota épuisé (`org_ai_quota.used_this_month >= monthly_quota`) → 429 `quota_exceeded`, log avec metadata `quota`.
- [ ] Succès (flag forcé à `true`, backend fictif répond 200) → `success=true`, incrément `used_this_month`.
- [ ] Erreur réseau (`AI_BASE_URL` injoignable) → 503 `ai_service_unreachable`, log `reason`.

## 3. Frontend Flutter
### 3.1 Marketplace Plus (`/marketplace-2026`)
- [ ] Chargement : spinner puis grille responsive.
- [ ] Filtre catégorie + type + recherche = filtre la liste (ex: “marketing”, “ia_skill”).
- [ ] Bouton “Actifs seulement” n'affiche que les modules déjà activés.
- [ ] Activation : appelle edge `checkout_modules_v2`; en absence, fallback `org_modules.upsert`. Badge “Actif” mis à jour.
- [ ] Fiche détail : icône par type, prix formaté, note légale, barre “Actif” si applicable.

### 3.2 Mon Compte (`/account-2026`)
- [ ] Profil : champs nom/locale éditables (table `profiles` si disponible), email en lecture seule, toast “Profil mis à jour”.
- [ ] Modules actifs : liste code/nom/type/prix/date, lien “Gérer mes modules” → Marketplace.
- [ ] Quotas IA : barre de progression, message si quota absent.
- [ ] RGPD : boutons export/suppression → snackbar d'information.
- [ ] Facturation : placeholder + bouton “Ouvrir la facturation”.

### 3.3 Pages Marketing
- [ ] Pricing (`/pricing`) : 4 cartes, CTA fonctionnels (Marketplace ou inscription), FAQ.
- [ ] About (`/about`) : sections Vision, Valeurs, RGPD, Support. Liens mail/chat/doc (placeholder).
- [ ] Navigation : entrées ajoutées (Marketplace Plus, Mon compte, Tarifs, À propos) via drawer/nav rail + menu “Plus”.

## 4. Feature flags & IA
- [ ] `lib/services/ai_feature_flags.dart` : `enabled=false`, `showCopilots=false`, `aiServiceBaseUrl=http://localhost:8000`.
- [ ] Aucun composant UI ne propose encore les copilots IA (CRM, Stock, Support).
- [ ] Activation d’un skill IA n’ouvre pas d’actions IA tant que flag OFF.

## 5. CI/CD
- [ ] `flutter_ci.yml` : `flutter analyze`, `flutter test --coverage`, `flutter build web --release`.
- [ ] `supabase_ci.yml` :
  - `supabase start` + `db push` (dry-run + apply).
  - Vérification tables via `supabase db query`.
  - `deno lint/fmt/check` sur `supabase/functions/ai_proxy`.
  - Déploiement staging (migrations + fonction) + secrets `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `AI_BASE_URL`, `IA_FEATURE_ENABLED=false`.

## 6. Données & logs
- [ ] `SELECT * FROM modules_catalog LIMIT 5;` → capture JSON anonymisée pour la revue.
- [ ] Airtable/Notion (si utilisé) : mise à jour des fiches modules/pricing (optionnel).
- [ ] `ai_calls_log` montre bien les raisons `ia_disabled`, `quota_exceeded`, `ai_error`, `ai_service_unreachable`.

## 7. Smoke tests (commande)
- [ ] `flutter analyze` (résultats connus : warnings existants, pas d'erreur bloquante).
- [ ] `flutter test --coverage`.
- [ ] `supabase functions serve --env-file .env` puis appel `ai_proxy` local (401/403 attendus).

## 8. Limitations / suivi
- Checkout Stripe non branché (actuellement stub `org_modules`).
- Export/suppression RGPD → edge à implémenter.
- Historique facturation → UI placeholder.
- Copilots IA reportés (v2026.2).
- Warnings historiques (`withOpacity` déprécié) hors périmètre du patch.

