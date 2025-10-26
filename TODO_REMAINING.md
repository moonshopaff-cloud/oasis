# ✅ Oasis Universe IA v2026.1 — Tâches Restantes

## 📊 État d'Avancement Global : 85%

---

## ✅ COMPLETÉ (85%)

### Database (100%)
- [x] Migration SQL `2026_01_oasis_universe_patch.sql`
  - [x] 4 tables (modules_catalog, org_modules, ai_calls_log, org_ai_quota)
  - [x] RLS policies (8+)
  - [x] Seed data (13 modules)
  - [x] Fonctions helper (get_org_active_modules)
  - [x] Triggers (quota reset, updated_at)

### Edge Functions (100%)
- [x] `ai_proxy/index.ts` créée
  - [x] JWT verification
  - [x] Feature flags check (IA_FEATURE_ENABLED)
  - [x] Quota management
  - [x] AI routing (when enabled)
  - [x] Logging to ai_calls_log

### Flutter Pages (100%)
- [x] `lib/services/ai_feature_flags.dart` (flags OFF)
- [x] `lib/ui/marketplace/marketplace_page.dart` (350 lignes)
- [x] `lib/ui/marketing/pricing_page.dart` (280 lignes)
- [x] `lib/ui/static/about_page.dart` (200 lignes)
- [x] `lib/ui/account/account_page.dart` (320 lignes)

### Documentation (100%)
- [x] `docs/README_PATCH_2026_1.md` (guide complet)
- [x] `docs/PR_TEST_PLAN.md` (plan de test exhaustif)
- [x] `docs/PR_SUMMARY.md` (résumé PR)
- [x] `.env.example` mis à jour

### CI/CD (100%)
- [x] `.github/workflows/supabase_ci.yml` créée
- [x] `.github/workflows/flutter_ci.yml` existante (vérifiée)

---

## 🚧 À FAIRE (15%)

### 1. Routes Flutter (Critical) 🔴

**Fichier à modifier** : `frontend_flutter/lib/router/app_router.dart` (ou équivalent)

**Action** :
```dart
// Ajouter ces routes dans GoRouter
GoRoute(
  path: '/marketplace',
  builder: (context, state) => const MarketplacePage(),
),
GoRoute(
  path: '/pricing',
  builder: (context, state) => const PricingPage(),
),
GoRoute(
  path: '/about',
  builder: (context, state) => const AboutPage(),
),
GoRoute(
  path: '/account',
  builder: (context, state) => const AccountPage(),
),
```

**Statut** : ⚠️ **BLOQUANT** pour navigation UI

---

### 2. Theme Flutter (Important) 🟡

**Fichier à créer** : `frontend_flutter/lib/theme/app_theme.dart`

**Contenu attendu** :
```dart
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF6366F1), // Indigo
      brightness: Brightness.light,
    ),
    cardTheme: CardTheme(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF6366F1),
      brightness: Brightness.dark,
    ),
  );
}
```

**Statut** : ⚠️ **IMPORTANT** pour cohérence UI (mais non-bloquant si thème par défaut OK)

---

### 3. Déploiement & Tests (Critical) 🔴

#### 3.1 Database Migration
```bash
# Option 1 : Supabase CLI
supabase db push

# Option 2 : SQL direct
psql -h db.YOUR_PROJECT.supabase.co -U postgres -d postgres \
  -f supabase/sql/2026_01_oasis_universe_patch.sql
```

**Vérification** :
```sql
SELECT table_name FROM information_schema.tables 
WHERE table_name IN ('modules_catalog', 'org_modules', 'ai_calls_log', 'org_ai_quota');
-- Attendu : 4 résultats
```

**Statut** : ⚠️ **BLOQUANT** pour tester UI

---

#### 3.2 Edge Function Deployment
```bash
supabase functions deploy ai_proxy

supabase secrets set \
  IA_FEATURE_ENABLED=false \
  AI_BASE_URL=http://localhost:8085
```

**Test** :
```bash
curl -X POST https://YOUR_PROJECT.supabase.co/functions/v1/ai_proxy \
  -H "Authorization: Bearer YOUR_JWT" \
  -d '{"module":"test","action":"ping","payload":{}}'

# Attendu : HTTP 403 {"ok":false,"reason":"ia_disabled"}
```

**Statut** : ⚠️ **BLOQUANT** pour IA infrastructure

---

#### 3.3 Flutter Build
```bash
cd frontend_flutter
flutter pub get
flutter analyze
flutter build web --release
```

**Déploiement** :
- Firebase Hosting : `firebase deploy --only hosting`
- Vercel : `vercel deploy`
- Autre : servir `build/web/`

**Statut** : ⚠️ **BLOQUANT** pour production

---

### 4. Tests Manuels (Important) 🟡

**Suivre** : `docs/PR_TEST_PLAN.md`

**Tests Critiques** :
- [ ] Accéder `/marketplace` → 13 modules affichés
- [ ] Filtrer "Skills IA" → 2 modules
- [ ] Activer module → log dans `org_modules`
- [ ] Accéder `/account` → quotas IA visibles
- [ ] Tester edge function → 403 `ia_disabled`

**Statut** : ⚠️ **IMPORTANT** pour validation fonctionnelle

---

### 5. Screenshots & PR Final (Optional) 🟢

**Capturer** :
- Screenshot marketplace (liste modules)
- Screenshot pricing page
- Screenshot account page (quotas)
- Screenshot about page

**Usage** : Documentation PR, CHANGELOG, release notes

**Statut** : ✅ **NICE TO HAVE** (non-bloquant)

---

## 🎯 Prochaines Étapes Recommandées

### Ordre d'Exécution

1. **Enregistrer Routes** (5 min)
   - Modifier `app_router.dart`
   - Tester navigation avec `flutter run -d chrome`

2. **Créer Theme** (5 min)
   - Créer `lib/theme/app_theme.dart`
   - Appliquer dans `MaterialApp`

3. **Déployer Migration** (10 min)
   - `supabase db push`
   - Vérifier tables créées

4. **Déployer Edge Function** (10 min)
   - `supabase functions deploy ai_proxy`
   - Configurer secrets
   - Tester avec curl

5. **Build & Deploy Flutter** (15 min)
   - `flutter build web --release`
   - Deploy to hosting

6. **Tests Manuels** (30 min)
   - Suivre `docs/PR_TEST_PLAN.md`
   - Capturer screenshots

7. **PR Final** (10 min)
   - Commit tous les changements
   - Créer PR avec `docs/PR_SUMMARY.md`

**Temps total estimé** : ~1h30

---

## 🚨 Limitations Connues (v2026.1)

### Intentionnel (Scope v2026.1)
- ❌ **Copilots IA non implémentés** → v2026.2
- ⚠️ **RGPD export/delete** → UI ready, edge functions TODO
- ⚠️ **Stripe checkout** → Stub dev mode, vrai checkout TODO
- ⚠️ **Billing history** → Placeholder UI seulement

### Technique
- ⚠️ **Performance** : Liste marketplace non paginée (OK pour < 100 modules)
- ⚠️ **Multi-org** : User membre de plusieurs orgs (edge case à tester)

---

## ✅ Validation Finale

**Critères de Succès** :

- [ ] Migration DB appliquée (4 tables, 13 modules)
- [ ] Edge function déployée (retourne 403 `ia_disabled`)
- [ ] Flutter build réussi (< 10 MB)
- [ ] Routes accessibles (/marketplace, /pricing, /about, /account)
- [ ] Marketplace affiche 13+ modules
- [ ] Account page affiche quotas IA
- [ ] CI/CD pipelines pass

**Quand tous les critères sont ✅** → PR Ready to Merge 🚀

---

## 📞 Besoin d'Aide ?

- **Setup** : Voir `docs/README_PATCH_2026_1.md`
- **Tests** : Voir `docs/PR_TEST_PLAN.md`
- **PR** : Voir `docs/PR_SUMMARY.md`

---

**Dernière mise à jour** : 2026-01-XX  
**Version** : v2026.1 — Core (No copilots)  
**Statut Global** : 85% Complete ✅
