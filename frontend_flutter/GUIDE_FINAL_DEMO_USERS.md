# GUIDE FINAL - Créer 2 Utilisateurs Demo avec 35 Modules Gratuits

**Date**: 19 octobre 2025
**Durée**: 5-10 minutes
**Résultat**: 2 utilisateurs avec TOUS les modules OASIS gratuits

---

## ✅ CORRECTION FINALE APPLIQUÉE

### Problème identifié:
La migration 0008 contenait des colonnes (`owner_id`, `plan`, `status`, `quotas`) qui ne correspondent pas à la structure réelle utilisée par le code Flutter.

### Solution:
Migration 0008 **simplifiée et corrigée** pour correspondre exactement à ce que le code utilise:
- ✅ Supprimé `owner_id` (seul `owner_user_id` existe)
- ✅ Supprimé `plan` et `status` (non utilisés)
- ✅ Supprimé `quota_*` (non utilisés)
- ✅ Gardé structure minimale fonctionnelle

---

## 🚀 PROCÉDURE COMPLÈTE (3 ÉTAPES)

### ÉTAPE 1: Appliquer les migrations SQL (2 minutes)

#### 1.1 Aller sur Supabase SQL Editor
URL: https://supabase.com/dashboard/project/ghsqofzruagmqhhkwhji/sql

#### 1.2 Exécuter Migration 0008
1. Cliquer sur **New query**
2. Copier **TOUT** le contenu de `supabase/migrations/0008_create_organisations.sql`
3. Cliquer sur **Run** (ou Ctrl+Enter)
4. Vérifier: ✅ "Success. No rows returned"

#### 1.3 Exécuter Migration 0014
1. Cliquer sur **New query**
2. Copier **TOUT** le contenu de `supabase/migrations/0014_missing_tables.sql`
3. Cliquer sur **Run** (ou Ctrl+Enter)
4. Vérifier: ✅ "Success. No rows returned"

**✅ Tables créées**:
- `organisations`
- `org_members`
- `clients`
- `org_modules`
- `invoices`
- `user_consents`

---

### ÉTAPE 2: Créer les 2 utilisateurs (2 minutes)

#### 2.1 Aller sur Supabase Auth
URL: https://supabase.com/dashboard/project/ghsqofzruagmqhhkwhji/auth/users

#### 2.2 Créer Utilisateur 1
1. Cliquer sur **Add user** (bouton vert)
2. Remplir:
   - **Email**: `demo1@oasis.app`
   - **Password**: `Demo123456!`
   - ✅ **IMPORTANT**: Cocher **"Auto Confirm User"**
3. Cliquer sur **Create user**

#### 2.3 Créer Utilisateur 2
1. Cliquer sur **Add user**
2. Remplir:
   - **Email**: `demo2@oasis.app`
   - **Password**: `Demo123456!`
   - ✅ **IMPORTANT**: Cocher **"Auto Confirm User"**
3. Cliquer sur **Create user**

**Pourquoi "Auto Confirm User"?**
Sans cette option, les utilisateurs doivent cliquer sur un lien de vérification email avant de se connecter. En cochant cette option, ils peuvent se connecter immédiatement.

---

### ÉTAPE 3: Exécuter le script seed (1 minute)

#### 3.1 Retour sur SQL Editor
URL: https://supabase.com/dashboard/project/ghsqofzruagmqhhkwhji/sql

#### 3.2 Exécuter le seed script
1. Cliquer sur **New query**
2. Copier **TOUT** le contenu de `supabase/seed_demo_users.sql`
3. Cliquer sur **Run** (ou Ctrl+Enter)
4. Attendre 2-5 secondes
5. Vérifier le résultat final (voir section Vérification ci-dessous)

**Le script va créer**:
- ✅ 2 organisations (Demo Organization 1, Demo Organization 2)
- ✅ 2 membres owner (1 par org)
- ✅ 70 modules actifs (35 × 2 orgs) - **TOUS GRATUITS (0€/mois)**
- ✅ 4 clients de test (2 par org)
- ✅ 10 consentements RGPD (5 × 2 users)

---

## 🔍 VÉRIFICATION

### Requête SQL à exécuter

Copier-coller dans SQL Editor:

```sql
-- Vérifier les organisations et modules
SELECT
  o.id,
  o.name,
  o.currency,
  u.email as owner_email,
  (SELECT COUNT(*) FROM org_modules om
   WHERE om.org_id = o.id AND om.is_active = true) as active_modules
FROM organisations o
LEFT JOIN auth.users u ON o.owner_user_id = u.id
WHERE o.id LIKE 'demo-org-%'
ORDER BY o.created_at DESC;
```

### Résultat Attendu

```
id                                      | name                | currency | owner_email      | active_modules
----------------------------------------|---------------------|----------|------------------|---------------
demo-org-1-uuid-0000-0000-000000000001  | Demo Organization 1 | EUR      | demo1@oasis.app  | 35
demo-org-2-uuid-0000-0000-000000000002  | Demo Organization 2 | EUR      | demo2@oasis.app  | 35
```

**✅ Si vous voyez 2 lignes avec 35 modules chacune = SUCCÈS TOTAL!**

### Voir les modules en détail (optionnel)

```sql
SELECT
  o.name as org_name,
  om.module_name,
  om.monthly_price,
  om.is_active
FROM org_modules om
JOIN organisations o ON om.org_id = o.id
WHERE o.id LIKE 'demo-org-%'
AND om.is_active = true
ORDER BY o.name, om.module_name
LIMIT 10;
```

Devrait afficher les 10 premiers modules (sur 70 au total).

---

## 🎮 SE CONNECTER

### Lancer l'application

```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://ghsqofzruagmqhhkwhji.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imdoc3FvZnpydWFnbXFoaGt3aGppIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA1NTUyMDgsImV4cCI6MjA3NjEzMTIwOH0.gNnDf_P-4_fg6nNHTDX7NsRvmGL5SN4wyazoHYXFtNg
```

Ou simplement (si variables déjà configurées):

```bash
flutter run -d chrome
```

### Page de connexion

Aller sur: `http://localhost:PORT/login`

(PORT sera affiché dans le terminal, généralement 8080 ou autre)

### Identifiants

**Utilisateur 1**:
- Email: `demo1@oasis.app`
- Password: `Demo123456!`

**Utilisateur 2**:
- Email: `demo2@oasis.app`
- Password: `Demo123456!`

---

## ✅ ACCÈS COMPLET

### Ce qu'ils peuvent faire

✅ **Dashboard**
- Voir métriques
- Graphiques temps réel
- Raccourcis rapides

✅ **Clients**
- Liste des clients
- 2 clients de test inclus (Alice, Bob pour demo1 / Charlie, Diana pour demo2)
- Créer/éditer clients
- Historique complet

✅ **Produits**
- Catalogue complet
- Créer/éditer produits
- Gestion stock

✅ **Documents**
- Devis
- Commandes
- Factures
- Génération PDF

✅ **Marketplace**
- **35 modules TOUS ACTIVÉS**
- 0€/mois (GRATUIT)
- Pas d'expiration
- Accès immédiat

✅ **Billing**
- Voir abonnement
- Historique factures
- Moyens paiement

✅ **Profil & Settings**
- Informations personnelles
- Sécurité & 2FA
- Paramètres organisation
- Branding

✅ **Admin** (rôle Owner)
- Dashboard admin avec graphiques
- Marketplace admin
- Monitoring IA
- SEO Dashboard
- Audit logs
- Quotas

✅ **Toutes les 67 routes**

---

## 📊 LES 35 MODULES GRATUITS

### Finance & Comptabilité (5)
1. ✅ Facturation Avancée
2. ✅ Comptabilité Complète
3. ✅ Gestion Abonnements
4. ✅ Facturation Pro
5. ✅ Rapports Financiers

### Commerce & Vente (5)
6. ✅ E-commerce Basic
7. ✅ Caisse Enregistreuse
8. ✅ Catalogue Avancé
9. ✅ Tarification Dynamique
10. ✅ Remises & Coupons

### Stock & Logistique (5)
11. ✅ Stock Avancé
12. ✅ Gestion Entrepôt
13. ✅ Gestion Livraisons
14. ✅ Gestion Fournisseurs
15. ✅ Scanner Code-Barres

### RH & Paie (4)
16. ✅ Planning RH
17. ✅ Paie & Salaires
18. ✅ Recrutement
19. ✅ Évaluation Performance

### CRM & Marketing (4)
20. ✅ CRM Complet
21. ✅ Email Marketing
22. ✅ Programme Fidélité
23. ✅ Gestion Campagnes

### IA & Automation (4)
24. ✅ Assistant IA
25. ✅ Prévisions IA
26. ✅ Recommandations IA
27. ✅ Studio Automatisation

### Reporting & Analytics (3)
28. ✅ Analytics Avancé
29. ✅ Rapports Personnalisés
30. ✅ Tableau de Bord BI

### Juridique & Conformité (3)
31. ✅ Conformité RGPD
32. ✅ Contrats Juridiques
33. ✅ Sécurité Avancée

### Intégrations (2)
34. ✅ API Illimitée
35. ✅ Webhooks Avancés

**Prix**: **0€/mois à vie** pour les comptes demo

---

## 🐛 DÉPANNAGE

### Erreur: "column owner_id does not exist"
**Cause**: Ancienne version de migration 0008
**Solution**: Utiliser la version CORRIGÉE de `0008_create_organisations.sql` (sans colonnes owner_id, plan, status, quotas)

### Erreur: "User not found" à la connexion
**Cause**: Utilisateurs pas créés ou "Auto Confirm User" pas coché
**Solution**:
1. Vérifier dans Supabase > Auth > Users
2. Chercher demo1@oasis.app
3. Vérifier que "Email Confirmed" = true
4. Si non confirmé, cliquer sur le user > onglet "Email" > "Confirm email"

### Erreur: "Organisation not found"
**Cause**: Script seed pas exécuté ou erreur SQL
**Solution**:
1. Vérifier que les 2 utilisateurs existent
2. Re-exécuter `seed_demo_users.sql`
3. Vérifier avec requête SQL de vérification

### Erreur: "No modules active"
**Cause**: Table org_modules pas créée ou script incomplet
**Solution**:
1. Vérifier migration 0014 appliquée
2. Re-exécuter `seed_demo_users.sql`
3. Vérifier avec: `SELECT COUNT(*) FROM org_modules WHERE org_id LIKE 'demo-org-%';`
   (devrait retourner 70)

### Les modules n'apparaissent pas dans l'app
**Cause**: Mode demo activé (marketplace utilise données fictives)
**Solution**: C'est normal! Le marketplace utilise `ModuleDemoData` pour l'instant. Les modules sont bien activés en base de données et seront visibles quand le mode production sera activé.

---

## 📝 CHECKLIST FINALE

### Avant de commencer
- [ ] Supabase project ID: `ghsqofzruagmqhhkwhji`
- [ ] Accès au dashboard Supabase
- [ ] Fichiers prêts:
  - [ ] `supabase/migrations/0008_create_organisations.sql` (VERSION CORRIGÉE)
  - [ ] `supabase/migrations/0014_missing_tables.sql`
  - [ ] `supabase/seed_demo_users.sql`

### Étape 1: Migrations
- [ ] Migration 0008 exécutée (organisations, org_members, clients)
- [ ] Migration 0014 exécutée (org_modules, invoices, user_consents)
- [ ] Aucune erreur SQL

### Étape 2: Utilisateurs
- [ ] demo1@oasis.app créé
- [ ] demo2@oasis.app créé
- [ ] "Auto Confirm User" coché pour les 2
- [ ] Statut = "Confirmed" pour les 2

### Étape 3: Seed
- [ ] Script seed_demo_users.sql exécuté
- [ ] Aucune erreur SQL
- [ ] Vérification OK (2 orgs avec 35 modules chacune)

### Test
- [ ] Application Flutter lancée
- [ ] Connexion demo1@oasis.app réussie
- [ ] Dashboard visible
- [ ] Marketplace accessible
- [ ] Clients de test visibles

---

## 🎯 RÉSULTAT FINAL

**Si toutes les étapes sont validées**:

✅ **2 utilisateurs demo opérationnels**
✅ **70 modules actifs** (35 × 2)
✅ **0€ de coût** - tout gratuit
✅ **Accès complet** à OASIS v2025.11
✅ **Données de test** incluses
✅ **Prêt pour démonstration**

---

## 📁 FICHIERS UTILISÉS

1. `supabase/migrations/0008_create_organisations.sql` - Migration organisations (CORRIGÉE)
2. `supabase/migrations/0014_missing_tables.sql` - Migration tables manquantes
3. `supabase/seed_demo_users.sql` - Script seed complet
4. `GUIDE_FINAL_DEMO_USERS.md` - Ce guide

---

**Temps total estimé**: 5-10 minutes
**Difficulté**: Facile (copier-coller SQL)
**Résultat**: 2 comptes demo avec accès complet gratuit

**Document créé par Claude Code**
**Date**: 2025-10-19
**Status**: ✅ **PRÊT À EXÉCUTER**
