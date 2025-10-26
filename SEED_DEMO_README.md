# Guide de Seed des Données de Démonstration

Ce guide explique comment initialiser la base de données avec des données de démonstration pour Oasis.

## Fichiers disponibles

1. **`create_demo_users.sql`** - Crée les utilisateurs de démonstration dans `auth.users`
2. **`seed_demo_quick.sql`** - Remplit la base avec organisations, modules, consentements et clients

## Prérequis

- Supabase local en cours d'exécution (`supabase start`)
- Migrations appliquées
- Accès à PostgreSQL via `psql`

## Étapes d'initialisation

### 1. Créer les utilisateurs de démonstration

**Option A : Via Supabase Studio (recommandé pour production)**

1. Ouvrir Supabase Studio : http://localhost:54323
2. Aller dans Authentication > Users
3. Cliquer sur "Add user"
4. Créer les utilisateurs suivants :
   - Email: `demo1@oasis.app`, Password: `demo123456`
   - Email: `demo2@oasis.app`, Password: `demo123456`

**Option B : Via SQL (pour développement local uniquement)**

```bash
psql "postgresql://postgres:postgres@localhost:54322/postgres" -f create_demo_users.sql
```

⚠️ **Note** : Le script SQL crée les utilisateurs mais avec un hash de mot de passe simplifié. Pour une vraie authentification, utilisez l'option A.

### 2. Vérifier que les utilisateurs existent

```bash
psql "postgresql://postgres:postgres@localhost:54322/postgres" -c "SELECT id, email FROM auth.users WHERE email IN ('demo1@oasis.app', 'demo2@oasis.app');"
```

Vous devriez voir 2 lignes.

### 3. Exécuter le seed des données

```bash
psql "postgresql://postgres:postgres@localhost:54322/postgres" -v ON_ERROR_STOP=1 -f seed_demo_quick.sql
```

Le flag `-v ON_ERROR_STOP=1` arrête l'exécution si une erreur se produit.

### 4. (Optionnel) Appliquer les catégories de modules

Pour une meilleure expérience dans la Marketplace, appliquez les catégories sur `public.modules` via:

```bash
psql "postgresql://postgres:postgres@localhost:54322/postgres" -f update_modules_categories.sql
```

## Données créées

Le script `seed_demo_quick.sql` crée :

### Organisations
- **Demo Organization 1** (UUID: `00000000-0000-0000-0000-000000000001`)
  - Propriétaire: demo1@oasis.app
  - Devise: EUR

- **Demo Organization 2** (UUID: `00000000-0000-0000-0000-000000000002`)
  - Propriétaire: demo2@oasis.app
  - Devise: EUR

### Modules
~35 modules activés pour chaque organisation, incluant :
- Facturation avancée, Comptabilité
- E-commerce, Point de vente
- Inventaire, Logistique
- RH (Planning, Paie, Recrutement)
- CRM, Marketing
- IA (Copilote, Prévisions)
- Analytics, Rapports
- RGPD, Sécurité
- API, Webhooks

### Consentements
- **demo1@oasis.app** : Tous les consentements acceptés
  - `accepted_terms`: true
  - `accepted_privacy`: true
  - `consent_marketing`: true
  - `consent_rgpd`: true
  - `consent_ai`: true

- **demo2@oasis.app** : Tous acceptés sauf IA
  - `consent_ai`: false (pour tester les cas où l'IA est désactivée)

### Clients
4 clients de test (2 par organisation) :

**Organisation 1 :**
- **Client Test A SARL** (B2B)
  - Contact: Alice Dupont
  - Email: alice@client-a.com
  - Adresse: Paris 75001
  - TVA: FR12345678901

- **Bob Martin** (B2C)
  - Email: bob@client-b.com
  - Adresse: Paris 75008

**Organisation 2 :**
- **Client Test C SAS** (B2B)
  - Contact: Charlie Dubois
  - Email: charlie@client-c.com
  - Adresse: Lyon 69001
  - TVA: FR98765432109

- **Diana Rousseau** (B2C)
  - Email: diana@client-d.com
  - Adresse: Marseille 13001

## Idempotence

Les scripts sont idempotents et peuvent être exécutés plusieurs fois sans créer de doublons :
- Utilisation de `ON CONFLICT` pour les organisations, membres, clients
- Utilisation de `ON CONFLICT ... DO UPDATE` pour les consentements
- Les modules sont créés seulement s'ils n'existent pas déjà

## Notes sur le schéma

- Schéma moderne recommandé :
  - Catalogue: `public.modules`
  - Activations: `public.organisation_modules`
- Schéma hérité (compatibilité):
  - `public.modules_registry` et `public.modules_installed` sont maintenus uniquement pour des fonctions legacy. Les seeds fournis privilégient automatiquement le schéma moderne quand il est présent.

## Nettoyage

Pour réinitialiser complètement la base de données :

```bash
# Arrêter Supabase
supabase stop

# Supprimer le volume Docker
docker volume rm supabase_db_oasis

# Redémarrer (cela réappliquera toutes les migrations)
supabase start
```

Puis relancer les étapes 1 à 3 ci-dessus.

## Dépannage

### Erreur "Missing demo auth users"
Les utilisateurs demo n'existent pas dans `auth.users`. Retourner à l'étape 1.

### Erreur "duplicate key value violates unique constraint"
Normal si vous réexécutez le script. Les `ON CONFLICT` gèrent ces cas.

### Erreur "table does not exist"
Les migrations n'ont pas été appliquées. Exécuter :
```bash
supabase db reset
```

### Modules non activés
Vérifier que la table `organisation_modules` existe et que les modules sont dans la table `modules` :
```sql
SELECT COUNT(*) FROM public.modules;
SELECT COUNT(*) FROM public.organisation_modules WHERE org_id = '00000000-0000-0000-0000-000000000001';
```

## Connexion à l'application

Une fois le seed terminé, vous pouvez vous connecter à l'application Flutter avec :

- **Email** : `demo1@oasis.app` ou `demo2@oasis.app`
- **Mot de passe** : `demo123456`

Les utilisateurs auront accès à tous les modules et pourront tester toutes les fonctionnalités !
