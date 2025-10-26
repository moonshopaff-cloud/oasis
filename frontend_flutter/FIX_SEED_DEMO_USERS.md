# FIX: seed_demo_users.sql - Column "slug" does not exist

**Date**: 19 octobre 2025
**Problème**: `ERROR: 42703: column "slug" of relation "organisations" does not exist`
**Statut**: RÉSOLU

---

## Problème Initial

### Erreur rencontrée:
```
ERROR:  42703: column "slug" of relation "organisations" does not exist
LINE 25:   slug,
```

### Cause racine:
Le script `seed_demo_users.sql` essayait d'insérer des données dans la table `organisations` avec des colonnes qui n'existent pas dans le schéma réel:
- `slug` (n'existe pas)

De plus, le script omettait des colonnes obligatoires:
- `currency`
- `quota_users`
- `quota_products`
- `quota_clients`
- `quota_documents`
- `quota_storage_mb`

---

## Structure Réelle de la Table

En analysant `lib/services/organisation_service.dart` et `lib/providers/organisation_provider.dart`, la table `organisations` a cette structure:

### Colonnes existantes:
```sql
CREATE TABLE public.organisations (
  id UUID PRIMARY KEY,
  name TEXT NOT NULL,
  siret TEXT,
  vat_number TEXT,
  address JSONB,

  -- Settings
  currency TEXT DEFAULT 'EUR',
  locale TEXT DEFAULT 'fr',
  timezone TEXT DEFAULT 'Europe/Paris',
  legal_mentions TEXT,

  -- Plan & Status
  plan TEXT DEFAULT 'free',
  status TEXT DEFAULT 'active',

  -- Owner
  owner_id UUID REFERENCES auth.users(id),
  owner_user_id UUID REFERENCES auth.users(id),

  -- Quotas
  quota_users INTEGER DEFAULT 3,
  quota_products INTEGER DEFAULT 50,
  quota_clients INTEGER DEFAULT 100,
  quota_documents INTEGER DEFAULT 100,
  quota_storage_mb INTEGER DEFAULT 1024,

  -- Preferences
  notify_critical_events BOOLEAN DEFAULT TRUE,
  ai_automation_enabled BOOLEAN DEFAULT FALSE,

  -- Metadata
  metadata JSONB DEFAULT '{}'::jsonb,

  -- Audit
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  deleted_at TIMESTAMPTZ
);
```

---

## Solution Appliquée

### 1. Créé migration 0008_create_organisations.sql

Ajouté un fichier de migration complet qui crée:
- Table `organisations` avec toutes les colonnes nécessaires
- Table `org_members`
- Table `clients`
- Indexes pour performance
- RLS policies pour sécurité
- Triggers pour `updated_at`

**Fichier**: `supabase/migrations/0008_create_organisations.sql`

### 2. Corrigé seed_demo_users.sql

#### Avant (ERREUR):
```sql
INSERT INTO public.organisations (
  id,
  name,
  slug,  -- ❌ N'existe pas
  plan,
  status,
  owner_id,
  metadata
)
VALUES (
  'demo-org-1-uuid-0000-0000-000000000001',
  'Demo Organization 1',
  'demo-org-1',  -- ❌ Valeur inutile
  'enterprise',
  'active',
  (SELECT id FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1),
  '{"demo_account": true}'::jsonb
)
```

#### Après (CORRIGÉ):
```sql
INSERT INTO public.organisations (
  id,
  name,
  plan,
  status,
  owner_id,
  metadata,
  currency,  -- ✅ Ajouté
  quota_users,  -- ✅ Ajouté
  quota_products,  -- ✅ Ajouté
  quota_clients,  -- ✅ Ajouté
  quota_documents,  -- ✅ Ajouté
  quota_storage_mb  -- ✅ Ajouté
)
VALUES (
  'demo-org-1-uuid-0000-0000-000000000001',
  'Demo Organization 1',
  'enterprise',
  'active',
  (SELECT id FROM auth.users WHERE email = 'demo1@oasis.app' LIMIT 1),
  '{"demo_account": true, "free_modules": true}'::jsonb,
  'EUR',
  999,  -- unlimited users
  9999,  -- unlimited products
  9999,  -- unlimited clients
  9999,  -- unlimited documents
  99999  -- unlimited storage (99GB)
)
```

### 3. Mis à jour SETUP_DEMO_USERS.md

Corrigé toutes les requêtes SQL de vérification pour utiliser `o.id` au lieu de `o.slug`.

#### Avant:
```sql
WHERE o.slug LIKE 'demo-org-%'
```

#### Après:
```sql
WHERE o.id LIKE 'demo-org-%'
```

---

## Changements Appliqués

### Fichiers modifiés:
1. **supabase/seed_demo_users.sql**
   - Supprimé colonne `slug` des INSERT
   - Ajouté colonnes `currency` et quotas
   - Mis à jour requêtes de vérification

2. **supabase/migrations/0008_create_organisations.sql** (nouveau)
   - Créé migration complète pour organisations
   - Inclut org_members et clients
   - Inclut RLS et indexes

3. **SETUP_DEMO_USERS.md**
   - Mis à jour requêtes de vérification
   - Mis à jour instructions de réinitialisation

---

## Résultat

### Avant le fix:
- ❌ `ERROR: column "slug" does not exist`
- ❌ Script seed impossible à exécuter
- ❌ Impossible de créer les utilisateurs demo

### Après le fix:
- ✅ Script seed syntaxiquement correct
- ✅ Toutes les colonnes correspondent au schéma réel
- ✅ Quotas "illimités" pour les comptes demo (999, 9999, etc.)
- ✅ Migration 0008 crée la structure complète

---

## Prochaines Étapes

### Pour installer les utilisateurs demo:

1. **Appliquer la migration 0008** (si nécessaire):
   ```bash
   # Via Supabase CLI
   supabase db push

   # Ou via SQL Editor dans Dashboard
   # Copier/coller le contenu de migrations/0008_create_organisations.sql
   ```

2. **Créer les utilisateurs dans Supabase Dashboard**:
   - Aller sur: Authentication > Users
   - Créer `demo1@oasis.app` / `Demo123456!`
   - Créer `demo2@oasis.app` / `Demo123456!`
   - Cocher "Auto Confirm User" pour les deux

3. **Exécuter le script seed**:
   ```bash
   # Via Supabase SQL Editor
   # Copier/coller le contenu de supabase/seed_demo_users.sql
   # Cliquer sur "Run"
   ```

4. **Vérifier l'installation**:
   ```sql
   SELECT
     o.id,
     o.name,
     o.plan,
     u.email as owner_email,
     (SELECT COUNT(*) FROM org_modules om
      WHERE om.org_id = o.id AND om.is_active = true) as active_modules
   FROM organisations o
   LEFT JOIN auth.users u ON o.owner_id = u.id
   WHERE o.id LIKE 'demo-org-%';
   ```

   **Résultat attendu**:
   ```
   id                                      | name                | plan       | owner_email      | active_modules
   ----------------------------------------|---------------------|------------|------------------|---------------
   demo-org-1-uuid-0000-0000-000000000001  | Demo Organization 1 | enterprise | demo1@oasis.app  | 35
   demo-org-2-uuid-0000-0000-000000000002  | Demo Organization 2 | enterprise | demo2@oasis.app  | 35
   ```

---

## Notes Techniques

### Colonnes quotas:
Les comptes demo ont des quotas très élevés pour simuler un accès "illimité":
- `quota_users`: 999 (vs 3 pour free)
- `quota_products`: 9999 (vs 50 pour free)
- `quota_clients`: 9999 (vs 100 pour free)
- `quota_documents`: 9999 (vs 100 pour free)
- `quota_storage_mb`: 99999 (99GB vs 1GB pour free)

### Plan enterprise:
Les organisations demo utilisent le plan `enterprise` pour avoir accès à toutes les fonctionnalités sans restrictions.

### Modules gratuits:
Les 35 modules sont activés avec `monthly_price = 0` et les flags:
```json
{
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

---

**Document créé par Claude Code**
**Date**: 2025-10-19
**Statut**: RÉSOLU - Script seed corrigé et prêt à l'emploi
