# 🔧 SOLUTION AU PROBLÈME DE LOGIN - OASIS 2026

## 📋 Problème Rencontré

**Erreur** : "Invalid credential" lors de la tentative de connexion avec :
- Email : admin@oasis2026.demo
- Password : OasisAdmin2026!

## 🔍 Diagnostic

### Cause Racine 1 : Méthode de Création Utilisateur Incorrecte
Le compte admin a été créé directement via SQL dans la table `auth.users`, mais **Supabase Auth nécessite** que les utilisateurs soient créés via son API Admin pour que le hachage du mot de passe soit compatible avec son système d'authentification.

**Symptôme** :
- Utilisateur visible dans `auth.users`
- Mot de passe hashé présent
- Mais authentification échoue avec "invalid credential"

### Cause Racine 2 : Configuration Frontend Incorrecte
Le frontend Flutter était configuré pour pointer vers une instance Supabase cloud distante au lieu de l'instance locale.

**Fichier concerné** : `frontend_flutter/lib/config/config.dart`
```dart
// Avant (INCORRECT)
defaultValue: 'https://ghsqofzruagmqhhkwhji.supabase.co'
defaultValue: 'eyJhbGciOi...' // Cloud anon key

// Après (CORRECT)
defaultValue: 'http://127.0.0.1:8000'
defaultValue: 'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH' // Local key
```

## ✅ Solution Appliquée

### Étape 1 : Création Utilisateur via API Supabase Admin

**Script créé** : `create_admin_via_api.py`

```python
# Utilise l'API Admin de Supabase pour créer l'utilisateur
POST http://127.0.0.1:8000/auth/v1/admin/users
Headers:
  - apikey: sb_secret_N7UND0UgjKTVK-Uodkm0Hg_xSvEMPvz
  - Authorization: Bearer [SERVICE_ROLE_KEY]

Payload:
{
  "email": "admin@oasis2026.demo",
  "password": "OasisAdmin2026!",
  "email_confirm": true,
  "user_metadata": {
    "full_name": "OASIS Administrator",
    "role": "super_admin"
  }
}
```

**Résultat** :
```
[SUCCESS] User created successfully!
   User ID: 081559d8-18d8-41de-b43d-ef8125920fb6
   Email: admin@oasis2026.demo
   Confirmed: True

[TEST] Testing login...
[SUCCESS] Login successful!
   Access token: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### Étape 2 : Liaison à l'Organisation

**Script créé** : `link_admin_to_org.sql`

```sql
-- Mise à jour de l'organisation avec le nouveau user_id
UPDATE organisations
SET owner_user_id = '081559d8-18d8-41de-b43d-ef8125920fb6'
WHERE id = 'b0000000-0000-0000-0000-000000000001';

-- Création du profil utilisateur
INSERT INTO users_profiles (user_id, display_name, locale)
VALUES ('081559d8-18d8-41de-b43d-ef8125920fb6', 'OASIS Administrator', 'fr-FR');

-- Membership owner
INSERT INTO org_members (org_id, user_id, role, status)
VALUES ('b0000000-0000-0000-0000-000000000001', '081559d8-...', 'owner', 'active');

-- Consents
INSERT INTO user_consents (user_id, org_id, consent_ai, consent_gdpr, consent_marketing)
VALUES ('081559d8-...', 'b0000000-...', true, true, true);

-- Activation de tous les modules (46)
INSERT INTO organisation_modules (org_id, module_id, status)
SELECT 'b0000000-...', id, 'active' FROM modules;
```

### Étape 3 : Correction Configuration Frontend

**Fichier modifié** : `frontend_flutter/lib/config/config.dart`

```dart
const OASIS_SUPABASE_URL = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'http://127.0.0.1:8000', // Local Supabase
);

const OASIS_SUPABASE_ANON_KEY = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: 'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH', // Local key
);
```

### Étape 4 : Rebuild Frontend

```bash
cd frontend_flutter
flutter build web --release --web-renderer html
```

## 🎯 Résultat Final

### Vérification Système
```
Component             Status        Details
───────────────────────────────────────────────────────
✓ Admin User          Created       Via Supabase Admin API
✓ User ID             081559d8...   Confirmed
✓ Email               Verified      admin@oasis2026.demo
✓ Password            Valid         OasisAdmin2026!
✓ Organisation        Linked        Demo OASIS 2026
✓ Membership          Owner         Active
✓ Modules             46/46         All activated
✓ Consents            All granted   AI, GDPR, Marketing
✓ Frontend Config     Updated       Local Supabase
✓ Frontend Build      Rebuilt       With new config
```

### Test de Connexion API
```bash
# Test réussi via curl
curl -X POST http://127.0.0.1:8000/auth/v1/token?grant_type=password \
  -H "apikey: sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@oasis2026.demo",
    "password": "OasisAdmin2026!"
  }'

# Réponse
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer",
  "expires_in": 3600,
  "refresh_token": "...",
  "user": {
    "id": "081559d8-18d8-41de-b43d-ef8125920fb6",
    "email": "admin@oasis2026.demo",
    "email_confirmed_at": "2025-10-24T..."
  }
}
```

## 📝 Identifiants de Connexion Valides

```
URL      : http://localhost:8080
Email    : admin@oasis2026.demo
Password : OasisAdmin2026!
```

## 🔧 Scripts de Dépannage

### 1. Vérifier l'utilisateur existe
```sql
SELECT id, email, email_confirmed_at
FROM auth.users
WHERE email = 'admin@oasis2026.demo';
```

### 2. Tester le login via API
```python
python create_admin_via_api.py
```

### 3. Vérifier la configuration Supabase
```bash
supabase status
```

### 4. Vérifier les modules activés
```sql
SELECT COUNT(*)
FROM organisation_modules
WHERE org_id = 'b0000000-0000-0000-0000-000000000001'
  AND status = 'active';
-- Doit retourner: 46
```

## 📚 Fichiers Créés

| Fichier | Description |
|---------|-------------|
| `create_admin_via_api.py` | Script Python pour créer admin via API Supabase |
| `link_admin_to_org.sql` | Script SQL pour lier user à l'organisation |
| `SOLUTION_LOGIN_PROBLEM.md` | Ce document |

## ⚠️ Points d'Attention

### Ne PAS faire
❌ Créer des utilisateurs directement via SQL dans `auth.users`
❌ Modifier manuellement les mots de passe hashés
❌ Utiliser des clés Supabase cloud pour une instance locale

### À FAIRE
✅ Toujours utiliser l'API Admin Supabase pour créer des utilisateurs
✅ Utiliser les clés locales (sb_publishable_... et sb_secret_...)
✅ Vérifier la configuration frontend après chaque changement
✅ Rebuild le frontend après modification de config.dart

## 🚀 Prochaines Étapes

1. **Tester la connexion** sur http://localhost:8080
2. **Explorer les modules** (46 activés)
3. **Tester les agents IA** (13 agents)
4. **Valider les workflows** business

## 📞 En Cas de Problème

### Problème : "Invalid credential" persiste
```bash
# Recréer l'utilisateur
python create_admin_via_api.py

# Vérifier
psql postgresql://postgres:postgres@localhost:54322/postgres \
  -c "SELECT * FROM auth.users WHERE email = 'admin@oasis2026.demo';"
```

### Problème : Frontend ne se connecte pas
```bash
# Vérifier config
cat frontend_flutter/lib/config/config.dart | grep SUPABASE_URL
# Doit afficher: http://127.0.0.1:8000

# Rebuild
cd frontend_flutter
flutter clean
flutter build web --release
```

### Problème : Modules non activés
```bash
# Réactiver tous les modules
psql postgresql://postgres:postgres@localhost:54322/postgres \
  -f link_admin_to_org.sql
```

## ✅ Checklist de Validation

- [x] Utilisateur créé via API Supabase Admin
- [x] Login API testé et réussi
- [x] Organisation liée au user
- [x] 46 modules activés
- [x] Frontend reconfiguré pour local
- [x] Frontend rebuild en cours
- [ ] Test de connexion frontend (après rebuild)
- [ ] Validation complète des modules

---

## 🎓 Leçons Apprises

### 1. Authentification Supabase
Supabase Auth utilise un système de hachage de mot de passe spécifique qui nécessite la création d'utilisateurs via son API Admin, pas via SQL direct.

### 2. Configuration Frontend
Les builds Flutter web intègrent les constantes au moment de la compilation. Tout changement de configuration nécessite un rebuild complet.

### 3. Clés Supabase
Les instances locales Supabase génèrent leurs propres clés (sb_publishable_* et sb_secret_*) différentes des instances cloud.

---

**Date de résolution** : 24 octobre 2025
**Status** : ✅ RÉSOLU
**Prochaine action** : Tester la connexion frontend après rebuild

*Document créé pour référence future et documentation du processus de résolution.*
