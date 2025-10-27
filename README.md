# Oasis Universe IA — v1.0.0

> **✅ Release — v1.0.0 (Phase H)**  
> 100% open-source, self-hostable release with CI/CD, docs, and mobile builds.  
> Billing remains OFF by default (BILLING_ENABLED=false).  
> See docs below for deployment and build guides.

---

## Documentation (Start here)

- Architecture: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- Deployment (VPS 4GB + local): [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)
- Billing setup (Stripe, later): [docs/BILLING_SETUP.md](docs/BILLING_SETUP.md)
- Mobile build (APK/IPA): [docs/MOBILE_BUILD.md](docs/MOBILE_BUILD.md)
- Open-source policy: [docs/OPEN_SOURCE_POLICY.md](docs/OPEN_SOURCE_POLICY.md)

---

> **⚠️ IMPORTANT — v2026.1 Implementation**  
> **Nouvelle implémentation en cours** : Voir **[START_HERE_v2026_1.md](START_HERE_v2026_1.md)** pour la v2026.1 — Core Foundation.  
> Cette version apporte : Marketplace modules, Pricing, Account management, AI infrastructure (feature flags OFF).  
> **Documentation complète** : [docs/README_PATCH_2026_1.md](docs/README_PATCH_2026_1.md)

---

## Oasis AI 2025 Pro – Local CPU + Licences + Marketplace + AI Watchdog

Section livrable prêt à déployer

Ce projet est pensé pour être immédiatement déployable après saisie des paramètres nécessaires. L’application est structurée, cohérente et testée via des workflows d’intégration continue. Avant le déploiement final, fournissez simplement les valeurs de configuration requises (URL, clés, secrets) dans votre environnement d’hébergement ou dans les secrets du dépôt. Les étapes de déploiement et la préparation d’un environnement de pré‑production/staging sont décrites dans la documentation associée.

Pack complet et **parfaitement intégrable** à Oasis (Supabase + Flutter + Codex), 100% **local CPU-only**.
Ajouts "Pro" : **AI Watchdog** (diagnostic auto, rapports, recommandations) + pages Flutter + SQL + Edge.

## Supabase
1. Vérifie supabase/config.toml (Postgres 17, shadow_port).
2. Applique les migrations :
   `ash
   supabase db push --include-all
   `
3. Déploie les Edge Functions :
   `ash
   supabase functions deploy list_modules cart_pricing marketplace_activate checkout_modules ai_core issue-license watchdog-report
   `
4. (Optionnel) Seed marketplace :
   `ash
   supabase db seed --file supabase/seeds/modules_seed.sql
   `

## IA locale (CPU)
1. Dépendances minimales :
   `ash
   pip install -r ai_service/requirements.txt
   `
   Les dépendances lourdes (llama-cpp-python, aiss-cpu, sentence-transformers) sont dans i_service/requirements.optional.txt.
2. Place un modèle .gguf dans i_service/models/model.gguf (ex. Phi-3 Mini instruct Q4)
   — ou active le mode mock avec OASIS_AI_LLM_MOCK=1.
3. Lance le service :
   `ash
   cd ai_service
   uvicorn app:app --port 8085
   `
4. Endpoints clés : /api/health, /api/generate, /api/summarize, /api/classify, /api/extract, /api/rag/*, /api/license/*, /api/watchdog/*.

## Flutter
1. cd frontend_flutter && flutter pub get
2. Lancement :
   `ash
   flutter run -d chrome ^
     --dart-define=SUPABASE_URL=... ^
     --dart-define=SUPABASE_ANON_KEY=... ^
     --dart-define=OASIS_AI_BASE_URL=http://localhost:8085
   `
3. Écrans IA : AIMarketplacePage, AICopilotPage, AIWatchdogDashboardPage.

## Variables

Avant production, renseignez les paramètres requis (hébergeur, secrets sécurisés) et utilisez les pipelines fournis pour construire, vérifier et publier. Consultez également `docs/DEPLOYMENT.md` pour le déroulé complet.
- SUPABASE_URL, SUPABASE_ANON_KEY, SERVICE_ROLE_KEY
- OASIS_AI_LICENSE_SECRET
- OASIS_AI_THREADS
- OASIS_AI_BASE_URL
- AI_OLLAMA_URL (ou moteur externe)
- Clés de paiement (Stripe, PayPal) si nécessaire
