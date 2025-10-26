# 🚀 Pull Request — Oasis Universe IA v2026.1 (Core Foundation)

## 📌 Résumé Exécutif

Cette PR implémente la **v2026.1 — Core (No copilots)** de Oasis Universe IA, posant les **fondations business et infrastructure IA** conformément au SYSTEM specification.

### ✅ Livrables Principaux
- ✅ **Business Model Pay-as-you-Grow** : Marketplace modules, pricing, quotas
- ✅ **Infrastructure IA** : Edge function proxy, feature flags (OFF), logging
- ✅ **UI Complète** : 4 nouvelles pages (Marketplace, Pricing, About, Account)
- ✅ **Conformité RGPD** : Export/suppression données (UI ready)
- ✅ **Documentation** : Setup, tests, FAQ, roadmap

### 🎯 Scope de la v2026.1
**Inclus** :
- Fondations business (modules, pricing, quotas)
- Infrastructure IA (proxy, logs, feature flags OFF)
- UI marketplace et account management
- Migration DB + edge functions + Flutter pages

**Exclu (v2026.2)** :
- Copilots IA (Coach, Business, Dev)
- Suggestions automatiques
- RAG génériques et vertical-specific

---

## 📊 Changements par Composant

### 1. Base de Données (Supabase SQL)

**Fichier** : `supabase/sql/2026_01_oasis_universe_patch.sql`

#### Nouvelles Tables (4)
1. **`modules_catalog`** : Catalogue modules business + skills IA + packs verticaux
   - 13 modules seed : 8 business, 2 skills IA, 3 verticaux
   - Prix en centimes (1450-6900 cents)
   - RLS : lecture publique, modification admin only

2. **`org_modules`** : Modules activés par organisation
   - Historique activation (date, user, checkout_session)
   - RLS : lecture org members, insertion restricted
   
3. **`ai_calls_log`** : Logs appels IA (toutes tentatives)
   - Tracking module, action, success/failure, latency
   - RLS : lecture org members, insertion service role
   
4. **`org_ai_quota`** : Quotas mensuels IA par org
   - Quota total + used this month
   - Auto-reset monthly via trigger
   - RLS : lecture org members, update admin

#### Fonctions & Triggers
- `get_org_active_modules(p_org_id UUID)` : Helper RPC pour account page
- `trigger_reset_ai_quota` : Reset quotas le 1er du mois
- `trigger_modules_catalog_updated_at` : Timestamp auto-update

#### Seed Data (13 modules)
```sql
-- Business Modules (8)
crm_core, stock_core, factures_core, docs_core, kanban_core, tickets_core, rdv_core, paiements_core

-- IA Skills (2)
ia_generic_rag, ia_generic_summarize

-- Vertical Packs (3)
vertical_resto, vertical_auto, vertical_ecom
```

**Impact** : Migration idempotente, non-destructive, exécutable plusieurs fois sans erreur.

---

### 2. Edge Functions (Deno / Supabase)

**Fichier** : `supabase/functions/ai_proxy/index.ts`

#### Fonctionnalités
- ✅ **Feature Flag Check** : Si `IA_FEATURE_ENABLED=false` → 403 `ia_disabled`
- ✅ **JWT Verification** : Extraction org_id + user_id depuis token
- ✅ **Quota Check** : Vérification `org_ai_quota` avant routing
- ✅ **AI Routing** : Proxy vers AI Service (si enabled)
- ✅ **Logging** : Toutes tentatives enregistrées dans `ai_calls_log`

#### Variables d'Environnement Requises
```bash
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=eyJ...
AI_BASE_URL=http://localhost:8085
IA_FEATURE_ENABLED=false
```

#### Déploiement
```bash
supabase functions deploy ai_proxy
supabase secrets set IA_FEATURE_ENABLED=false
```

**Impact** : Nouvelle edge function, pas d'impact sur existant.

---

### 3. Frontend Flutter

#### Nouveaux Fichiers (5 pages + 1 service)

**Service** : `lib/services/ai_feature_flags.dart`
- Flags globaux : `enabled=false`, `showCoach=false`, `showCopilots=false`
- Méthode `isFeatureEnabled()` pour gating UI

**Pages** :

1. **`lib/ui/marketplace/marketplace_page.dart`** (350 lignes)
   - Liste modules catalog avec filtres (business/ia_skill/vertical)
   - Recherche + activation stub (dev mode)
   - Modal détails module
   
2. **`lib/ui/marketing/pricing_page.dart`** (280 lignes)
   - 4 tiers : Starter (gratuit), Core (à la carte), Skills IA, Oasis Pro (69€/mois)
   - FAQ intégrée
   
3. **`lib/ui/static/about_page.dart`** (200 lignes)
   - Vision Oasis Universe
   - Valeurs (Sécurité, IA éthique, Évolution, Support)
   - Conformité RGPD + contacts support
   
4. **`lib/ui/account/account_page.dart`** (320 lignes)
   - Profil utilisateur (email, id, avatar)
   - Modules actifs avec pricing
   - Quotas IA avec barre progression
   - RGPD : Export + Suppression (UI ready, edge functions TODO)
   - Facturation (placeholder)

#### Dépendances
- Riverpod 2.6.1 (state management)
- GoRouter 14.1.4 (routing)
- Intl (formatage prix)

**Impact** : 4 nouvelles routes à enregistrer dans router, aucune modification code existant.

---

### 4. Configuration & Documentation

#### Variables Environnement
**Fichier** : `.env.example`
```bash
# Nouvelles variables
AI_BASE_URL=http://localhost:8085
IA_FEATURE_ENABLED=false
```

#### Documentation
1. **`docs/README_PATCH_2026_1.md`** (350+ lignes)
   - What's new, configuration, déploiement
   - Test checklist, FAQ, security notes
   
2. **`docs/PR_TEST_PLAN.md`** (400+ lignes)
   - Plan de test exhaustif (DB, edge functions, UI)
   - Critères de succès, sign-off template

#### CI/CD
- **`.github/workflows/flutter_ci.yml`** : Déjà existant (pub get, analyze, test, build web)
- **`.github/workflows/supabase_ci.yml`** : Nouveau (validate SQL, deploy staging)

---

## 🧪 Plan de Test

Voir **`docs/PR_TEST_PLAN.md`** pour checklist complète.

### Tests Critiques

#### 1. Migration DB
```bash
supabase db push
# Vérifier : 4 tables, 8+ policies, 13 modules
```

#### 2. Edge Function IA (Feature OFF)
```bash
curl -X POST https://YOUR_PROJECT.supabase.co/functions/v1/ai_proxy \
  -H "Authorization: Bearer JWT_TOKEN" \
  -d '{"module":"test","action":"ping","payload":{}}'

# Attendu : HTTP 403 {"ok":false,"reason":"ia_disabled"}
```

#### 3. Marketplace UI
- Accès `/marketplace` → 13 modules affichés
- Filtres "Skills IA" → 2 modules
- Activer module → log dans `org_modules`

#### 4. Account Page
- Afficher quotas IA (barre progression)
- Liste modules actifs avec prix
- RGPD : export/delete buttons visibles

---

## 🚨 Breaking Changes

**Aucun breaking change** : Cette PR ajoute uniquement de nouvelles fonctionnalités.

### Migration Safe
- Migration SQL idempotente (DROP IF EXISTS + CREATE OR REPLACE)
- Aucune modification tables existantes
- Seed data avec ON CONFLICT DO NOTHING

### Backward Compatibility
- Edge function nouvellement déployée, pas de dépendance existante
- Flutter pages nouvelles, routes à ajouter manuellement

---

## 📋 Checklist Déploiement

### Pre-Deployment
- [ ] Review code files (SQL, TypeScript, Dart)
- [ ] Merge conflicts resolved
- [ ] CI/CD pipelines pass (Flutter + Supabase)

### Deployment Steps
1. **Database**
   ```bash
   supabase db push
   # ou
   psql -h db.YOUR_PROJECT.supabase.co -U postgres -d postgres -f supabase/sql/2026_01_oasis_universe_patch.sql
   ```

2. **Edge Functions**
   ```bash
   supabase functions deploy ai_proxy
   supabase secrets set IA_FEATURE_ENABLED=false AI_BASE_URL=https://your-ai-service.com
   ```

3. **Frontend**
   ```bash
   cd frontend_flutter
   flutter build web --release
   # Deploy to hosting (Firebase, Vercel, etc.)
   ```

4. **Configuration**
   - Mettre à jour `.env` avec `IA_FEATURE_ENABLED=false`
   - Configurer secrets Supabase (dashboard ou CLI)

### Post-Deployment
- [ ] Vérifier marketplace accessible
- [ ] Tester activation module
- [ ] Vérifier quotas IA affichés
- [ ] Tester edge function (devrait retourner 403)
- [ ] Logs dans `ai_calls_log`

---

## 🔐 Sécurité & Conformité

### RLS Policies
- ✅ `modules_catalog` : Lecture publique, modification admin only
- ✅ `org_modules` : Lecture org members, insertion restricted
- ✅ `ai_calls_log` : Lecture org members, insertion service role
- ✅ `org_ai_quota` : Lecture org members, update admin

### RGPD
- ✅ Export données : UI ready (edge function TODO)
- ✅ Suppression compte : UI ready avec confirmation modal
- ✅ Mentions légales : Section RGPD dans About page

### Feature Flags
- ✅ Toutes features IA désactivées par défaut
- ✅ Edge function retourne 403 si `IA_FEATURE_ENABLED=false`
- ✅ UI n'affiche pas coach/copilots

---

## 📈 Métriques de Succès

### Database
- 13 modules minimum dans `modules_catalog`
- RLS policies appliquées (8+)
- Migration < 30 secondes

### Edge Functions
- `ai_proxy` déployée
- 403 `ia_disabled` retourné (feature OFF)
- Latency < 100ms pour rejection

### Frontend
- Build web < 10 MB
- 4 nouvelles pages accessibles
- Marketplace : 13+ modules affichés
- Account : quotas IA visibles

---

## 🛣️ Roadmap v2026.2 (Next)

### Prévu v2026.2 — Copilots Launch
- ✅ Activation copilots IA (feature flags ON)
- ✅ Coach IA générique
- ✅ Business Copilot (CRM, Stock, Factures)
- ✅ Dev Copilot (code assistance)
- ✅ RAG skills vertical-specific

### Bloqueurs pour v2026.2
- [ ] AI Service backend opérationnel
- [ ] Quotas IA attribués aux orgs
- [ ] Stripe checkout implémenté (vrais paiements)

---

## 👥 Reviewers

**@backend-team** : Review migration SQL + edge functions  
**@frontend-team** : Review Flutter pages + routing  
**@devops** : Review CI/CD workflows  

---

## ✅ Sign-Off

**Auteur** : AI Agent (GitHub Copilot)  
**Date** : 2026-01-XX  
**Version** : v2026.1 — Core (No copilots)  
**Status** : ✅ Ready for Review  

---

**Questions ?** → Voir `docs/README_PATCH_2026_1.md` ou `docs/PR_TEST_PLAN.md`
