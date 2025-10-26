# 🚀 Oasis v2026.1 — Developer Quick Start (3 minutes)

> Version : v2026.1 — Core Foundation  
> Statut : ✅ Ready for Deployment

---

## 🎯 Objectif

Démarrer rapidement le développement local avec la v2026.1 (business model + IA infrastructure).

---

## ⚡ Setup Rapide

### 1. Database (2 min)

```bash
# Démarrer Supabase local
supabase start

# Appliquer migration v2026.1
supabase db push
# OU
psql -h localhost -p 54322 -U postgres -d postgres -f supabase/sql/2026_01_oasis_universe_patch.sql

# Vérifier : 13 modules seed
psql -h localhost -p 54322 -U postgres -d postgres -c "SELECT code, name, kind, price_cents FROM modules_catalog WHERE is_active = true ORDER BY kind, name;"
```

**Résultat attendu** :
```
code                    | name                      | kind      | price_cents
------------------------+---------------------------+-----------+------------
crm_core               | CRM Core                   | business  | 1450
stock_core             | Stock Core                 | business  | 1450
factures_core          | Factures Core              | business  | 1450
...
ia_generic_rag         | IA Generic RAG             | ia_skill  | 599
ia_generic_summarize   | IA Generic Summarize       | ia_skill  | 699
vertical_resto         | Pack Restaurant            | vertical  | 2999
...
(13 rows)
```

---

### 2. Edge Function (1 min)

```bash
# Déployer ai_proxy
supabase functions deploy ai_proxy

# Configurer secrets (local)
supabase secrets set \
  IA_FEATURE_ENABLED=false \
  AI_BASE_URL=http://localhost:8085

# Tester (remplacer YOUR_JWT par un vrai token)
curl -X POST http://localhost:54321/functions/v1/ai_proxy \
  -H "Authorization: Bearer YOUR_JWT" \
  -H "Content-Type: application/json" \
  -d '{"module":"test","action":"ping","payload":{}}'
```

**Résultat attendu** :
```json
{
  "ok": false,
  "reason": "ia_disabled",
  "meta": {
    "latency_ms": 42
  }
}
```
**Status HTTP** : 403

---

### 3. Flutter (1 min)

```bash
cd frontend_flutter

# Installer dépendances
flutter pub get

# Lancer en dev
flutter run -d chrome
# OU
flutter run -d web-server --web-port 8080
```

**Accéder aux routes** :
- Marketplace : http://localhost:8080/marketplace-2026
- Pricing : http://localhost:8080/pricing
- About : http://localhost:8080/about
- Account : http://localhost:8080/account-2026 (nécessite auth)

---

## 🧪 Tests Rapides

### Database Check
```sql
-- Tables créées
SELECT table_name FROM information_schema.tables 
WHERE table_name IN ('modules_catalog', 'org_modules', 'ai_calls_log', 'org_ai_quota');
-- Attendu : 4 résultats

-- Policies actives
SELECT COUNT(*) FROM pg_policies 
WHERE tablename IN ('modules_catalog', 'org_modules', 'ai_calls_log', 'org_ai_quota');
-- Attendu : 8+

-- Seed modules
SELECT COUNT(*) FROM modules_catalog WHERE is_active = true;
-- Attendu : 13
```

### Edge Function Check
```bash
# Liste functions
supabase functions list
# Attendu : ai_proxy présente

# Logs (si erreurs)
supabase functions logs ai_proxy
```

### Flutter Check
```bash
cd frontend_flutter

# Analyze
flutter analyze
# Attendu : No issues found!

# Tests
flutter test
# Attendu : All tests passed!

# Build web
flutter build web --release
# Attendu : Build successful, < 10 MB
```

---

## 🎨 UI Preview

### Marketplace (`/marketplace-2026`)
- **Liste** : 13 modules avec cards (nom, prix, icône, badge)
- **Filtres** : Tous | Modules Métier | Skills IA | Packs Verticaux
- **Recherche** : Barre de recherche (nom/description)
- **Actions** : Bouton "Activer" + "Détails" (modal)

### Pricing (`/pricing`)
- **4 tiers** : Starter (gratuit) | Core (à la carte) | Skills IA | Oasis Pro (69€)
- **FAQ** : 3 questions courantes
- **CTAs** : Commencer, Ouvrir Marketplace, Contacter

### About (`/about`)
- **Vision** : Oasis Universe présentation
- **Valeurs** : 4 cartes (Sécurité, IA éthique, Évolution, Support)
- **RGPD** : Droits utilisateurs + mentions légales
- **Support** : Email, chat, docs

### Account (`/account-2026`)
- **Profil** : Avatar, email, ID, badge vérification
- **Modules actifs** : Liste avec pricing
- **Quotas IA** : Barre progression (used/total)
- **RGPD** : Boutons Export + Suppression
- **Facturation** : Placeholder historique

---

## 📚 Documentation Complète

- **Setup détaillé** : [docs/README_PATCH_2026_1.md](docs/README_PATCH_2026_1.md)
- **Plan de test** : [docs/PR_TEST_PLAN.md](docs/PR_TEST_PLAN.md)
- **Résumé PR** : [docs/PR_SUMMARY.md](docs/PR_SUMMARY.md)
- **TODO** : [TODO_REMAINING.md](TODO_REMAINING.md)
- **Changelog** : [CHANGELOG_v2026_1.md](CHANGELOG_v2026_1.md)

---

## 🚨 Troubleshooting

### Database migration fails
```bash
# Reset local DB
supabase db reset

# Réappliquer migration
supabase db push
```

### Edge function 500 error
```bash
# Vérifier logs
supabase functions logs ai_proxy --tail

# Vérifier secrets
supabase secrets list
# IA_FEATURE_ENABLED doit être présent
```

### Flutter route 404
```bash
# Vérifier router config
grep -n "marketplace-2026\|pricing\|about\|account-2026" frontend_flutter/lib/router/app_router.dart

# Si manquant : routes déjà ajoutées dans app_router.dart
# Relancer : flutter run -d chrome
```

### Marketplace vide (0 modules)
```sql
-- Vérifier seed
SELECT COUNT(*) FROM modules_catalog;
-- Si 0 : réexécuter migration

-- Vérifier is_active
SELECT COUNT(*) FROM modules_catalog WHERE is_active = true;
-- Si < 13 : seed data pas appliquée
```

---

## ✅ Validation Rapide

Checklist 3 minutes :

- [ ] Database : `SELECT COUNT(*) FROM modules_catalog;` → 13
- [ ] Edge function : `curl ai_proxy` → 403 `ia_disabled`
- [ ] Flutter : `flutter run -d chrome` → No errors
- [ ] Marketplace : http://localhost:8080/marketplace-2026 → 13 modules affichés
- [ ] Pricing : http://localhost:8080/pricing → 4 tiers visibles
- [ ] Account : http://localhost:8080/account-2026 → Profil + modules (si connecté)

**Si tous ✅ → Environnement dev opérationnel !**

---

## 🚀 Next Steps

1. **Tester features** : Activer module, filtrer marketplace, consulter pricing
2. **Lire docs** : [docs/README_PATCH_2026_1.md](docs/README_PATCH_2026_1.md)
3. **Exécuter tests** : [docs/PR_TEST_PLAN.md](docs/PR_TEST_PLAN.md)
4. **Déployer staging** : Voir guide déploiement dans README_PATCH

---

**Temps total setup** : ~3 minutes  
**Documentation complète** : [START_HERE_v2026_1.md](START_HERE_v2026_1.md)  
**Support** : Voir FAQ dans docs/

---

✅ **Prêt à développer v2026.1 !**
