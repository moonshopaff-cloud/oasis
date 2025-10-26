# CHECKLIST DONES & TODO — OASIS

**Date:** 2025-10-27
**Version:** v2026.1
**Status:** PHASE A (Audit) ✅ TERMINÉE → PHASE B (Plan) → PHASE C (Corrections)

---

## ✅ DÉJÀ FAIT (Ce qui fonctionne)

### Infrastructure & DevOps
- [x] Supabase local setup (config.toml)
- [x] Docker Compose pour AI service
- [x] GitHub Actions workflows (11 workflows)
  - [x] flutter_ci.yml (analyze, test, build)
  - [x] supabase_ci.yml (migrations dry-run + smoke tests)
  - [x] edge_ci.yml
  - [x] ai_service_ci.yml
  - [x] preflight.yml
  - [x] ci.yml / cd.yml
  - [x] deploy_staging.yml
  - [x] deploy_prod.yml
  - [x] staging_healthchecks.yml
  - [x] pricing_sync.yml
- [x] Dry-run migrations dans CI
- [x] Secrets gérés via GitHub Secrets
- [x] .env.example fourni

### Backend Supabase
- [x] Migrations SQL organisées (50+ fichiers)
  - [x] 000_base.sql (extensions)
  - [x] 0001_init_core.sql (tables principales)
  - [x] 0002_rls_policies.sql (RLS complet)
  - [x] 0003_functions_triggers.sql (fonctions utilitaires)
  - [x] 0004-0008 (features, billing, AI, security)
  - [x] Migrations modules (m_*.sql pour 40+ modules)
  - [x] Migrations AI/marketplace (licences, watchdog, quotas)
  - [x] MANUAL_seed_demo_*.sql
- [x] Multi-tenant avec org_id
- [x] RLS activé sur toutes les tables
- [x] Policies basées sur org_id + role
- [x] Helper functions: `request_org_id()`, `request_role()`, `request_user_id()`
- [x] Tables core: organisations, users_profiles, org_members, clients, products, documents
- [x] Tables marketplace: modules_catalog, org_modules
- [x] Tables AI: ai_calls_log, org_ai_quota
- [x] Tables RGPD: user_consents, rgpd_requests
- [x] Tables billing: billing_links
- [x] Fonctions SQL utilitaires
  - [x] `fn_next_invoice_number()` (CMP-YYYY-00001)
  - [x] `fn_rgpd_export()` (export RGPD JSON)
  - [x] `fn_audit_log()` (trigger audit automatique)

### Edge Functions (15 fonctions)
- [x] ai_proxy (routing AI + quotas + logs)
- [x] ai_core
- [x] cart_pricing / cart_pricing_v2
- [x] checkout_modules / checkout_modules_v2
- [x] create_checkout_session (Stripe)
- [x] delete_user_data (RGPD)
- [x] export_user_data (RGPD)
- [x] get_user_org (helper)
- [x] issue-license (licences AI)
- [x] list_modules (marketplace)
- [x] marketplace_activate
- [x] support_ticket
- [x] watchdog-report (AI monitoring)
- [x] Deno lint/format/check dans CI
- [x] Tests Deno pour ai_proxy
- [x] CORS configuré
- [x] Feature flags (IA_FEATURE_ENABLED)

### AI Service (Python/FastAPI)
- [x] FastAPI app.py
- [x] Services LLM (llama-cpp-python)
- [x] Services RAG (FAISS)
- [x] Services Watchdog (monitoring)
- [x] Billing/License Manager
- [x] Endpoints: /api/generate, /api/summarize, /api/classify, /api/extract, /api/rag/*, /api/license/*, /api/watchdog/*
- [x] Mode mock (OASIS_AI_LLM_MOCK=1)
- [x] Config YAML pour modèle
- [x] CORS par environnement
- [x] Secret production (OASIS_AI_LICENSE_SECRET)

### Frontend Flutter
- [x] Structure projet organisée
  - [x] lib/pages (60+ pages)
  - [x] lib/modules (40+ modules métier)
  - [x] lib/providers (Riverpod)
  - [x] lib/services (Supabase, AI, PDF, etc.)
  - [x] lib/router (GoRouter)
  - [x] lib/widgets (composants réutilisables)
  - [x] lib/theme (light/dark)
  - [x] lib/i18n (FR/EN)
  - [x] lib/config
  - [x] lib/ui (pages publiques v2026.1)
- [x] GoRouter avec 100+ routes
- [x] AuthGuard (redirect basé sur session)
- [x] ConsentGuard (RGPD)
- [x] ShellRoute avec AppShell (layout)
- [x] i18n FR/EN (.arb files)
- [x] Thèmes light/dark
- [x] Riverpod providers pour state management
- [x] Services Supabase (singleton)
- [x] Mode simulation (développement sans Supabase)
- [x] Pages Auth complètes (login, register, reset, verify, consent)
- [x] Pages Dashboard
- [x] Pages CRUD (Clients, Products, Documents)
- [x] Pages Marketplace (list, detail, checkout)
- [x] Pages Admin (audit, quotas, marketplace, ia_monitor, seo)
- [x] Pages Billing (dashboard, invoices, payments, subscription)
- [x] Pages AI (assistant, copilot, watchdog)
- [x] Pages Settings (org, users, taxes, branding)
- [x] Pages RGPD (request, status)
- [x] Modules métier (40+ modules)
- [x] Widgets réutilisables (splash, editor, form_fields, modals, table_grid, pricing_selector)
- [x] PDF service (génération)
- [x] Audit service (logs)
- [x] Support service (tickets)

### Sécurité & RGPD
- [x] Secrets dans variables d'environnement
- [x] .env non committé
- [x] Test keys Stripe en local
- [x] RLS activé partout
- [x] Isolation multi-tenant (org_id)
- [x] JWT claims (org_id, role)
- [x] Consentements RGPD (table + UI)
- [x] Export RGPD (fonction + edge function + UI)
- [x] Suppression RGPD (edge function + UI)
- [x] Audit logs (trigger + table + UI)

---

## ❌ TODO (À faire - PHASE C)

### CRITIQUE 🔴 (Bloquant production)

#### C.1 - Tests
- [x] Cr�er structure test/
  - [x] test/unit/ (providers, services)
  - [x] test/integration/ (flows end-to-end)
  - [x] test/widget/ (UI components)
- [x] Tests unitaires providers (clients, documents, billing, etc.)
- [x] Tests unitaires services (supabase_service, pdf_service, etc.)
- [x] Tests widget pour composants critiques
- [~] Tests int�gration pour flows principaux
  - [x] Login -> Dashboard -> CRUD Clients -> Logout
  - [ ] Create Client -> Create Invoice -> Generate PDF
  - [ ] Marketplace -> Checkout -> Activate Module
- [~] Tests E2E (integration_test binding, device requis)
- [x] Coverage = 70 % (filtered core/providers/modules)
- [x] CI: flutter test --coverage obligatoire

#### C.2 - Architecture Flutter (Refactoring majeur) — Architecture Flutter (Refactoring majeur)
- [ ] Créer lib/core/
  - [ ] core/config/ (centraliser config)
  - [ ] core/theme/ (déplacer theme/)
  - [ ] core/l10n/ (déplacer i18n/)
  - [ ] core/utils/ (helpers, extensions)
  - [ ] core/errors/ (gestion erreurs)
- [ ] Créer couche Domain
  - [ ] domain/entities/ (modèles métier immuables)
  - [ ] domain/repositories/ (interfaces)
  - [ ] domain/usecases/ (logique métier)
- [ ] Créer couche Data
  - [ ] data/models/ (DTOs Supabase)
  - [ ] data/repositories/ (implémentations)
  - [ ] data/datasources/ (Supabase remote, local cache)
- [ ] Créer couche Presentation
  - [ ] presentation/pages/ (déplacer pages/)
  - [ ] presentation/widgets/ (déplacer widgets/)
  - [ ] presentation/providers/ (déplacer providers/)
- [ ] Supprimer accès Supabase direct dans pages
  - [ ] Refactor 9+ pages identifiées
  - [ ] Tout passer par repositories → usecases → providers
- [ ] Uniformiser nommage (usecases vs use_cases)

#### C.3 — RLS Hardening + Tests SQL
- [ ] Créer supabase/tests/
- [ ] Créer supabase/tests/_rls_test.sql
  - [ ] Tests inter-tenant (org A ne voit pas org B)
  - [ ] Tests par rôle (admin vs staff)
  - [ ] Tests policies READ/WRITE/DELETE
- [ ] Tests pour chaque table critique (organisations, clients, products, documents, etc.)
- [ ] CI Supabase: exécuter _rls_test.sql automatiquement
- [ ] Job CI qui crée base jetable + lance tests + détruit

#### C.4 — Dépendances obsolètes
- [ ] Mettre à jour 41 packages
  - [ ] supabase_flutter: 2.5.7 → 2.10.3
  - [ ] go_router: 14.1.4 → 16.3.0
  - [ ] hooks_riverpod: 2.5.1 → 3.0.3
  - [ ] Et tous les autres (voir flutter pub outdated)
- [ ] Tester après chaque upgrade
- [ ] Vérifier breaking changes
- [ ] Mettre à jour code si nécessaire

### MAJEUR 🟠 (Important avant production)

#### C.5 — Guards & Entitlements
- [ ] Créer AuthGuard propre (classe dédiée)
- [ ] Créer RoleGuard (owner, admin, manager, staff, auditor)
- [ ] Créer PlanGuard (free, starter, pro, enterprise)
- [ ] Créer FeatureGuard (basé sur feature flags)
- [ ] Provider entitlements (plan_features)
  - [ ] Lire org.plan
  - [ ] Charger features actives
  - [ ] Exposer hasFeature(feature_code)
- [ ] Intégrer guards dans router (redirect si accès refusé)
- [ ] UI: afficher/masquer features selon plan

#### C.6 — Inventaire cohérent (si applicable)
- [ ] Vérifier si tables stock_movements_new, stocks existent
- [ ] Créer triggers SQL pour synchronisation automatique
  - [ ] INSERT stock_movements_new → UPDATE stocks
- [ ] Tests SQL pour intégrité stock
- [ ] Transactions atomiques dans services

#### C.7 — CI/CD renforcé
- [ ] Workflow Flutter: lint strict
- [ ] Workflow Flutter: analyze --fatal-infos
- [ ] Workflow Flutter: test obligatoire (coverage ≥ 70%)
- [ ] Workflow Flutter: build web --release
- [ ] Workflow Supabase: _rls_test.sql
- [ ] Workflow Supabase: smoke tests edge functions
- [ ] Workflow E2E (Playwright ou flutter_driver)
- [ ] Branch protection: CI green obligatoire
- [ ] Lighthouse CI (performance, a11y, SEO)
  - [ ] Score ≥ 90 pour 3 pages clés
- [ ] Artefacts build web dans CI

#### C.8 — Documentation & Organisation
- [ ] Nettoyer racine du projet
  - [ ] Déplacer patch_* vers archives/ ou .gitignore
  - [ ] Déplacer modules_* vers docs/ ou supprimer si obsolète
  - [ ] Déplacer test_*.py vers tests/scripts/
- [ ] Créer docs/ structuré
  - [ ] docs/README.md (index)
  - [ ] docs/ARCHITECTURE.md
  - [ ] docs/SETUP_LOCAL.md
  - [ ] docs/DEPLOYMENT.md
  - [ ] docs/API.md (edge functions)
  - [ ] docs/DATABASE.md (schéma)
  - [ ] docs/TESTING.md
  - [ ] docs/CONTRIBUTING.md
- [ ] README.md racine : concis et à jour
- [ ] .env.example : complet et commenté

#### C.9 — Observabilité
- [ ] Intégrer Sentry
  - [ ] Frontend Flutter (sentry_flutter)
  - [ ] Edge Functions (Sentry Deno)
  - [ ] AI Service (sentry-sdk Python)
- [ ] Wrapper erreurs avec Sentry.captureException()
- [ ] Page /status (health check)
  - [ ] Version app
  - [ ] Latence Supabase
  - [ ] Latence AI service
  - [ ] Storage OK
  - [ ] Modules actifs
- [ ] Métriques KPI
  - [ ] Organisations actives
  - [ ] Utilisateurs actifs
  - [ ] Modules activés
  - [ ] Requêtes AI / jour

### MINEUR 🟡 (Nice to have)

#### C.10 — Performance & Cache
- [ ] Activer cache Supabase (realtime + offline)
- [ ] Ajouter indexes SQL
  - [ ] clients.name (GIN pour full-text)
  - [ ] products.sku
  - [ ] documents.number
  - [ ] documents.status
  - [ ] invoices.issued_at
- [ ] Pagination serveur sur toutes les listes
- [ ] Lazy loading images
- [ ] Compression images
- [ ] Minification Flutter Web (build --release déjà OK)
- [ ] Analyse bundle size (flutter build web --analyze-size)

#### C.11 — PWA & SEO
- [ ] Manifest web complet
  - [ ] Icons (192x192, 512x512)
  - [ ] Theme color
  - [ ] Background color
  - [ ] Start URL
  - [ ] Scope
- [ ] Service Worker (offline support)
- [ ] Meta tags OpenGraph
  - [ ] og:title, og:description, og:image
- [ ] Meta tags Twitter Card
- [ ] Sitemap.xml
- [ ] Robots.txt
- [ ] Canonical URLs
- [ ] Lighthouse ≥ 90 (Performance, A11y, Best Practices, SEO)

#### C.12 — i18n complet
- [ ] Traduire toutes les pages FR/EN
- [ ] Tester 3 pages clés en FR et EN
- [ ] Messages d'erreur traduits
- [ ] Validation formulaires traduite
- [ ] Dates/nombres formatés selon locale

#### C.13 — Accessibilité
- [ ] Semantic HTML
- [ ] ARIA labels sur widgets interactifs
- [ ] Contraste couleurs (WCAG AA minimum)
- [ ] Navigation clavier complète
- [ ] Focus visible
- [ ] Screen reader friendly
- [ ] Lighthouse Accessibility ≥ 90

#### C.14 — API Publique & Webhooks (si souhaité)
- [ ] Edge Functions REST CRUD
  - [ ] GET /api/v1/clients
  - [ ] POST /api/v1/clients
  - [ ] GET /api/v1/products
  - [ ] POST /api/v1/invoices
- [ ] Auth par clé API par tenant (table api_keys)
- [ ] Logs requêtes API (table api_requests)
- [ ] Quotas API
- [ ] Documentation OpenAPI/Swagger

#### C.15 — Reporting & Analytics
- [ ] Vues materialized SQL
  - [ ] v_sales_by_month
  - [ ] v_clients_activity
  - [ ] v_modules_usage
- [ ] Charts (Recharts ou Charts_flutter)
- [ ] Exports CSV/PDF/Excel
  - [ ] Edge function generate_report
- [ ] Dashboard analytique global

#### C.16 — Scripts de démarrage
- [ ] scripts/local/setup.ps1 (Windows)
  - [ ] supabase start
  - [ ] docker-compose up -d
  - [ ] flutter run
- [ ] scripts/local/setup.sh (Unix)
- [ ] scripts/db/run_rls_tests.sql
- [ ] scripts/db/seed_demo_data.sql
- [ ] README_LOCAL.md : procédure complète

---

## 📋 CHECKLIST PHASE C (Ordre recommandé)

### PR C1 — Structure Flutter & Core ⚠️ Majeur
- [ ] Créer lib/core/{config, themes, localization, utils, errors}
- [ ] Router central + guards
- [ ] Normaliser imports et noms

### PR C2 — Guards & Entitlements ⚠️ Majeur
- [ ] AuthGuard, RoleGuard, PlanGuard
- [ ] Provider entitlements

### PR C3 - RLS Hardening + Tests ?
- [x] Policies uniformes
- [x] supabase/tests/_rls_test.sql
- [x] CI Supabase ? tests SQL

### PR C4 - Tests Flutter ?
- [x] Structure test/ (unit, widget, integration)
- [x] Tests providers, services, widgets
- [x] Coverage = 70 %
- [x] CI: flutter test --coverage + integration_test

### PR C5 - Clean Architecture (� r�aliser)
 — Tests Flutter 🔴 Critique
- [ ] Structure test/ (unit, widget, integration)
- [ ] Tests providers, services, widgets
- [ ] Coverage ≥ 70%
- [ ] CI: flutter test --coverage

### PR C5 — Architecture Clean (Domain/Data/Presentation) 🔴 Critique
- [ ] Créer domain/ (entities, repositories, usecases)
- [ ] Créer data/ (models, repositories impl, datasources)
- [ ] Créer presentation/ (pages, widgets, providers)
- [ ] Supprimer accès Supabase direct dans UI

### PR C6 — Dépendances 🔴 Critique
- [ ] Mettre à jour 41 packages
- [ ] Tester après chaque upgrade

### PR C7 — CI/CD fiable ⚠️ Majeur
- [ ] Lint, analyze, test, build web
- [ ] _rls_test.sql
- [ ] Branch Protection

### PR C8 — Inventaire cohérent (si applicable) ⚠️ Majeur
- [ ] Triggers SQL
- [ ] Tests intégration

### PR C9 — Documentation & Organisation ⚠️ Majeur
- [ ] Nettoyer racine
- [ ] Créer docs/ structuré
- [ ] README.md concis

### PR C10 — Observabilité ⚠️ Majeur
- [ ] Sentry
- [ ] Page /status
- [ ] Métriques KPI

### PR C11 — i18n / PWA / SEO 🟡 Mineur
- [ ] FR/EN complet
- [ ] Manifest + Service Worker
- [ ] Meta OG/Twitter
- [ ] Lighthouse ≥ 90

### PR C12 — Performance & Cache 🟡 Mineur
- [ ] Cache Supabase
- [ ] Indexes SQL
- [ ] Pagination
- [ ] Compression

### PR C13 — Accessibilité 🟡 Mineur
- [ ] ARIA, semantic HTML
- [ ] Contraste, keyboard nav

### PR C14 — API Publique & Webhooks 🟡 Optionnel
- [ ] Edge Functions REST
- [ ] Auth API keys
- [ ] Documentation OpenAPI

### PR C15 — Reporting & Analytics 🟡 Optionnel
- [ ] Vues materialized
- [ ] Charts
- [ ] Exports

### PR C16 — Scripts de démarrage 🟡 Mineur
- [ ] setup.ps1 / setup.sh
- [ ] README_LOCAL.md

---

## 🎯 CRITÈRES DE RÉUSSITE (Definition of Done)

### Minimum Viable (avant déploiement)
- [x] Projet exécutable localement
- [ ] Login → Dashboard → CRUD → Logout fonctionne
- [ ] Tests unitaires ≥ 70% coverage
- [ ] RLS tests OK (inter-tenant étanche)
- [ ] CI/CD vert sur toutes les PR
- [ ] Aucun secret committé
- [ ] Documentation à jour

### Production Ready (qualité)
- [ ] Architecture Clean (Domain/Data/Presentation)
- [ ] Pas d'accès Supabase direct dans UI
- [ ] Tests E2E critiques OK
- [ ] Lighthouse ≥ 90 (Performance, A11y, SEO)
- [ ] Sentry configuré
- [ ] Page /status fonctionnelle
- [ ] i18n FR/EN sur 3+ pages clés
- [ ] PWA manifest complet

### Excellence (optionnel)
- [ ] Tests E2E complets (Playwright)
- [ ] API Publique REST documentée
- [ ] Dashboard Analytics
- [ ] Exports CSV/PDF/Excel
- [ ] CDN + HTTP/2 + gzip
- [ ] Monitoring Grafana

---

## 📊 PROGRESSION GLOBALE

### PHASE A — AUDIT ✅
- [x] Scanner arborescence
- [x] Analyser Flutter
- [x] Analyser Supabase
- [x] Analyser CI/CD
- [x] Analyser sécurité
- [x] Analyser modules IA
- [x] Tester build local
- [x] Générer REPORT_AUDIT.md
- [x] Générer CHECKLIST_DONES_TODO.md
- [ ] Générer PLAN_GLOBAL.md
- [ ] Générer LOG.md

### PHASE B — PLAN D'ACTION (en attente validation)
- [ ] Valider REPORT_AUDIT.md
- [ ] Valider CHECKLIST_DONES_TODO.md
- [ ] Valider PLAN_GLOBAL.md
- [ ] Obtenir feu vert utilisateur ("OK POUR PHASE C")

### PHASE C — CORRECTIONS (à venir)
- [ ] PR C1 → C16 (selon priorités)
- [ ] Tests verts
- [ ] Documentation complète
- [ ] Déploiement staging
- [ ] Validation utilisateur
- [ ] Déploiement production

---

**Dernière mise à jour:** 2025-10-27
**Prochain jalon:** Validation PHASE A → Génération PLAN_GLOBAL.md → Attente feu vert


