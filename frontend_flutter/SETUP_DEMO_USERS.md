# 🎭 OASIS v2025.11 - Configuration Utilisateurs Demo

**Date**: 18 octobre 2025
**Objectif**: Créer 2 utilisateurs avec accès gratuit à tous les modules

---

## 📋 Ce que vous allez obtenir

**2 utilisateurs demo**:
1. **demo1@oasis.app** / `Demo123456!`
2. **demo2@oasis.app** / `Demo123456!`

**Chaque utilisateur aura**:
- ✅ Une organisation (plan Enterprise)
- ✅ **35 modules** activés GRATUITEMENT
- ✅ Rôle: Owner (tous les droits)
- ✅ Statut: Active
- ✅ Consentements RGPD complets
- ✅ Données de test (clients)

---

## 🚀 Installation (3 étapes)

### ÉTAPE 1: Créer les utilisateurs dans Supabase

**Via Supabase Dashboard**:

1. Allez sur: https://supabase.com/dashboard/project/ghsqofzruagmqhhkwhji
2. Cliquez sur **Authentication** > **Users**
3. Cliquez sur **Add user** (bouton en haut à droite)

**Créer l'utilisateur 1**:
- Email: `demo1@oasis.app`
- Password: `Demo123456!`
- ✅ Cochez "Auto Confirm User"
- Cliquez sur **Create user**

**Créer l'utilisateur 2**:
- Email: `demo2@oasis.app`
- Password: `Demo123456!`
- ✅ Cochez "Auto Confirm User"
- Cliquez sur **Create user**

---

### ÉTAPE 2: Exécuter le script SQL

**Via Supabase SQL Editor**:

1. Allez sur: https://supabase.com/dashboard/project/ghsqofzruagmqhhkwhji/sql
2. Cliquez sur **New query**
3. Copiez-collez le contenu de `supabase/seed_demo_users.sql`
4. Cliquez sur **Run** (ou Ctrl+Enter)

**Ou via CLI**:
```bash
supabase db reset --db-url "postgresql://postgres:[YOUR_PASSWORD]@db.ghsqofzruagmqhhkwhji.supabase.co:5432/postgres"
```

---

### ÉTAPE 3: Vérifier l'installation

**Via SQL Editor**:
```sql
-- Vérifier les organisations
SELECT
  o.id,
  o.name,
  o.plan,
  u.email as owner_email,
  (SELECT COUNT(*) FROM org_modules om WHERE om.org_id = o.id AND om.is_active = true) as active_modules
FROM organisations o
LEFT JOIN auth.users u ON o.owner_id = u.id
WHERE o.id LIKE 'demo-org-%';
```

**Résultat attendu**:
```
id                                    | name                | plan       | owner_email        | active_modules
--------------------------------------|---------------------|------------|--------------------|--------------
demo-org-1-uuid-0000-0000-000000000001 | Demo Organization 1 | enterprise | demo1@oasis.app    | 35
demo-org-2-uuid-0000-0000-000000000002 | Demo Organization 2 | enterprise | demo2@oasis.app    | 35
```

---

## 🎯 Liste des 35 Modules Activés (GRATUITS)

### Finance & Comptabilité (5)
1. `billing_advanced` - Facturation Avancée
2. `accounting_full` - Comptabilité Complète
3. `subscriptions_mgmt` - Gestion Abonnements
4. `invoicing_pro` - Facturation Pro
5. `financial_reports` - Rapports Financiers

### Commerce & Vente (5)
6. `ecommerce_basic` - E-commerce Basic
7. `pos_retail` - Caisse Enregistreuse
8. `catalog_advanced` - Catalogue Avancé
9. `pricing_dynamic` - Tarification Dynamique
10. `discounts_coupons` - Remises & Coupons

### Stock & Logistique (5)
11. `inventory_advanced` - Stock Avancé
12. `warehouse_mgmt` - Gestion Entrepôt
13. `logistics_delivery` - Gestion Livraisons
14. `suppliers_mgmt` - Gestion Fournisseurs
15. `barcode_scanner` - Scanner Code-Barres

### RH & Paie (4)
16. `rh_planning` - Planning RH
17. `rh_payroll` - Paie & Salaires
18. `rh_recruitment` - Recrutement
19. `rh_performance` - Évaluation Performance

### CRM & Marketing (4)
20. `crm_full` - CRM Complet
21. `email_marketing` - Email Marketing
22. `loyalty_program` - Programme Fidélité
23. `campaigns_mgmt` - Gestion Campagnes

### IA & Automation (4)
24. `ai_copilot` - Assistant IA
25. `ai_forecasting` - Prévisions IA
26. `ai_recommendations` - Recommandations IA
27. `automation_studio` - Studio Automatisation

### Reporting & Analytics (3)
28. `analytics_advanced` - Analytics Avancé
29. `custom_reports` - Rapports Personnalisés
30. `bi_dashboard` - Tableau de Bord BI

### Juridique & Conformité (3)
31. `gdpr_compliance` - Conformité RGPD
32. `legal_contracts` - Contrats Juridiques
33. `security_advanced` - Sécurité Avancée

### Intégrations (2)
34. `api_unlimited` - API Illimitée
35. `webhooks_advanced` - Webhooks Avancés

---

## 🔐 Se Connecter avec les Utilisateurs Demo

### 1. Lancer l'application
```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://ghsqofzruagmqhhkwhji.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imdoc3FvZnpydWFnbXFoaGt3aGppIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA1NTUyMDgsImV4cCI6MjA3NjEzMTIwOH0.gNnDf_P-4_fg6nNHTDX7NsRvmGL5SN4wyazoHYXFtNg
```

### 2. Page de connexion
Aller sur: `http://localhost:PORT/login`

### 3. Se connecter
**Utilisateur 1**:
- Email: `demo1@oasis.app`
- Password: `Demo123456!`

**Utilisateur 2**:
- Email: `demo2@oasis.app`
- Password: `Demo123456!`

---

## ✅ Ce que vous pourrez faire

### Avec ces comptes demo:

1. **Accès complet à tous les modules** (35 modules)
2. **Pas de limitations freemium**
3. **Pas de facturation** (monthly_price = 0)
4. **Rôle Owner** (tous les droits admin)
5. **Tester toutes les fonctionnalités**

### Pages accessibles:
- ✅ Dashboard
- ✅ Clients (avec 2 clients de test)
- ✅ Produits
- ✅ Documents (devis, commandes, factures)
- ✅ Marketplace (tous modules activés)
- ✅ Admin Dashboard
- ✅ Admin Marketplace
- ✅ IA Monitor
- ✅ SEO Dashboard
- ✅ Billing (sans facturation réelle)
- ✅ Profile
- ✅ Settings

---

## 🐛 Dépannage

### Erreur: "User not found"
**Solution**: Vérifiez que vous avez bien créé les utilisateurs dans Supabase Dashboard > Authentication

### Erreur: "Organisation not found"
**Solution**: Relancez le script SQL `seed_demo_users.sql`

### Erreur: "No modules active"
**Solution**:
```sql
-- Vérifier si la table org_modules existe
SELECT COUNT(*) FROM org_modules WHERE org_id LIKE 'demo-org-%';

-- Si = 0, relancer le script
```

### Les modules n'apparaissent pas
**Solution**: Vérifiez la migration 0014:
```bash
supabase db push
```

---

## 🔄 Réinitialiser les Utilisateurs Demo

Pour repartir de zéro:

```sql
-- Supprimer toutes les données demo
DELETE FROM org_modules WHERE org_id IN (
  SELECT id FROM organisations WHERE id LIKE 'demo-org-%'
);

DELETE FROM org_members WHERE org_id IN (
  SELECT id FROM organisations WHERE id LIKE 'demo-org-%'
);

DELETE FROM organisations WHERE id LIKE 'demo-org-%';

-- Puis relancer le script seed_demo_users.sql
```

---

## 📊 Données de Test Incluses

### Clients (4 au total)
**Pour demo1@oasis.app**:
- Client Test A (Alice Dupont)
- Client Test B (Bob Martin)

**Pour demo2@oasis.app**:
- Client Test C (Charlie Dubois)
- Client Test D (Diana Rousseau)

### Consentements RGPD
- Marketing ✅
- Analytics ✅
- Cookies ✅
- Data Processing ✅
- Third Party ✅

---

## 💡 Notes Importantes

### Prix des modules
Tous les modules sont à **0€/mois** pour ces comptes demo:
```json
{
  "monthly_price": 0,
  "config": {
    "demo_mode": true,
    "unlimited_usage": true
  },
  "settings": {
    "free_tier": true,
    "no_expiration": true
  }
}
```

### Plan Organisation
Les organisations demo sont en plan **Enterprise** pour un accès complet sans restrictions.

### Sécurité
Ces comptes sont pour **DEMO/TEST uniquement**. Ne pas utiliser en production avec ces identifiants.

---

**Document créé par Claude Code**
**Date**: 2025-10-18
**Statut**: ✅ **PRÊT À INSTALLER**
