# 🚀 Guide de démarrage rapide - Oasis

## ✅ Configuration effectuée

Toutes les étapes suivantes ont été complétées automatiquement :

1. ✅ Création des dossiers manquants (`ai_service/models`, `ai_service/data`)
2. ✅ Correction des scripts PowerShell
3. ✅ Configuration du fichier `.env` pour le développement local
4. ✅ Installation des dépendances Flutter
5. ✅ Installation des dépendances Python
6. ✅ Démarrage de Supabase en cours...

## 🎯 Prochaines étapes

### 1. Vérifier que Supabase est démarré

```bash
supabase status
```

Vous devriez voir tous les services en cours d'exécution. Les URLs importantes :
- **API URL**: http://localhost:54321
- **DB URL**: postgresql://postgres:postgres@localhost:54322/postgres
- **Studio URL**: http://localhost:54323
- **Inbucket URL**: http://localhost:54324

### 2. Appliquer les migrations et données de démonstration

```bash
# Appliquer toutes les migrations
supabase db reset

# OU utiliser le script preflight
powershell -ExecutionPolicy Bypass -File .\scripts\preflight_and_seed.ps1
```

### 3. Démarrer le service IA

Le service IA est configuré en mode **mock** par défaut (pas besoin de modèle).

```bash
cd ai_service
uvicorn app:app --host 0.0.0.0 --port 8085
```

Vérifier le service : http://localhost:8085/api/health

### 4. Lancer l'application Flutter

```bash
cd frontend_flutter
flutter run -d chrome --dart-define=SUPABASE_URL=http://localhost:54321 --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0 --dart-define=OASIS_AI_BASE_URL=http://localhost:8085
```

## 🔐 Comptes de démonstration

Après avoir appliqué les migrations et seeds, vous aurez accès à :

- **Email**: demo1@oasis.app / **Password**: demo123456
- **Email**: demo2@oasis.app / **Password**: demo123456

## 📊 Accès aux outils

- **Supabase Studio**: http://localhost:54323
  - Interface graphique pour gérer la base de données
  - Voir les tables, exécuter des requêtes SQL, gérer l'authentification

- **Inbucket (Email)**: http://localhost:54324
  - Intercepteur d'emails pour le développement local
  - Voir tous les emails envoyés par l'application

- **API Health Check**: http://localhost:8085/api/health
  - Vérifier l'état du service IA

## 🐳 Alternative : Utiliser Docker Compose

Pour tout démarrer en une commande :

```bash
docker-compose up -d
```

Cela démarre le service IA dans un conteneur Docker.

## 🛠️ Commandes utiles

### Supabase

```bash
# Démarrer
supabase start

# Arrêter
supabase stop

# Réinitialiser la DB
supabase db reset

# Voir les logs
supabase db logs

# Accéder au shell PostgreSQL
supabase db connect
```

### Service IA

```bash
# Lancer en développement
cd ai_service
uvicorn app:app --reload --port 8085

# Installer les dépendances optionnelles (LLM réel)
pip install -r requirements.optional.txt

# Ajouter un modèle GGUF (optionnel)
# Placer le fichier dans ai_service/models/model.gguf
# Puis démarrer sans OASIS_AI_LLM_MOCK=1
```

### Flutter

```bash
# Mettre à jour les dépendances
flutter pub get

# Nettoyer le cache
flutter clean

# Générer le code (freezed, json_serializable)
flutter pub run build_runner build --delete-conflicting-outputs

# Lancer sur Chrome
flutter run -d chrome

# Lancer sur Windows
flutter run -d windows
```

## 🔧 Dépannage

### Supabase ne démarre pas
```bash
# Vérifier Docker
docker ps

# Vérifier les logs Supabase
supabase start --debug

# Nettoyer et redémarrer
supabase stop
supabase start
```

### Le service IA ne démarre pas
```bash
# Vérifier Python
python --version  # Doit être 3.11+

# Réinstaller les dépendances
pip install --force-reinstall -r requirements.txt
```

### Flutter : erreurs de dépendances
```bash
cd frontend_flutter
flutter clean
flutter pub get
```

## 📝 Variables d'environnement

Le fichier `.env` contient toutes les variables configurées pour le développement local.

**Important**: Ne JAMAIS commit le fichier `.env` dans Git !

## 🎨 Structure du projet

```
oasis/
├── ai_service/          # Service IA Python (FastAPI)
│   ├── models/          # Modèles GGUF (optionnel)
│   ├── data/            # Données RAG
│   └── services/        # Services (LLM, RAG, Watchdog)
├── frontend_flutter/    # Application Flutter
│   ├── lib/             # Code source Dart
│   └── supabase/        # Migrations locales
├── supabase/            # Configuration Supabase
│   ├── migrations/      # Migrations SQL
│   ├── functions/       # Edge Functions
│   └── seeds/           # Données de démonstration
├── scripts/             # Scripts PowerShell
└── .env                 # Variables d'environnement (local)
```

## 🎉 C'est prêt !

Votre environnement de développement Oasis est maintenant configuré et prêt à l'emploi !

Pour toute question ou problème, consultez :
- `CORRECTIONS_APPLIED.md` - Liste des corrections appliquées
- `README.md` - Documentation générale du projet
