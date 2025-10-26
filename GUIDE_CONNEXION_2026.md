# 🚀 GUIDE DE CONNEXION - OASIS 2026

## 📱 ACCÈS À VOTRE APPLICATION

### ✅ SERVICES ACTIFS VÉRIFIÉS
- **🤖 AI Service**: http://localhost:8085 (Actif)
- **🗄️ PostgreSQL**: Port 5432 (Connecté)
- **📱 Frontend**: Build prêt dans `/build/web/` (31.72 MB)

---

## 🌐 MÉTHODES D'ACCÈS

### 1️⃣ **ACCÈS DIRECT AU BUILD** (Recommandé)
```bash
# Ouvrir le terminal dans le répertoire du build
cd "C:\Users\alija\Documents\projets\oasis\frontend_flutter\build\web"

# Lancer un serveur local simple
python -m http.server 8080

# Ouvrir votre navigateur sur : http://localhost:8080
```

### 2️⃣ **AVEC FLUTTER DEV SERVER**
```bash
# Dans le répertoire Flutter
cd "C:\Users\alija\Documents\projets\oasis\frontend_flutter"

# Vérifier les dépendances
flutter pub get

# Lancer le serveur de développement
flutter run -d chrome --web-port 8080
```

### 3️⃣ **ACCÈS DIRECT FICHIER** 
Ouvrez directement le fichier :
`C:\Users\alija\Documents\projets\oasis\frontend_flutter\build\web\index.html`

---

## 👤 PREMIÈRE CONNEXION

### 🔐 Système d'Authentification
OASIS 2026 utilise **Supabase Auth** pour la gestion des utilisateurs :

1. **Page d'accueil** : Interface de connexion/inscription
2. **Inscription** : Créer un nouveau compte utilisateur  
3. **Connexion** : Utiliser vos identifiants
4. **Dashboard** : Accès aux 32 modules après connexion

### 📋 COMPTE DE TEST (Si configuré)
```
Email: admin@oasis2026.com
Mot de passe: OasisAdmin2026!
```

---

## 🏠 NAVIGATION DANS L'APPLICATION

### 📊 **DASHBOARD PRINCIPAL**
Après connexion, vous accédez au tableau de bord avec :
- **Vue d'ensemble** des 32 modules
- **Statistiques** en temps réel
- **Actions rapides** 
- **Menu de navigation** latéral

### 🗂️ **MODULES DISPONIBLES**

#### 🤝 COLLABORATION
- **Chat Hub** : `/collaboration/chat_hub/dashboard`
- **Drive Oasis** : `/collaboration/drive_oasis/dashboard` 
- **Docs Collaboratifs** : `/collaboration/docs_collaboratifs/dashboard`
- **Agenda Sync** : `/collaboration/agenda_sync/dashboard`

#### 📊 PROJETS  
- **Projects** : `/projets/projects/dashboard`
- **KPI Board IA** : `/projets/kpi_board_ia/dashboard`
- **Workflow Builder** : `/projets/workflow_builder/dashboard`
- **Checklists IA** : `/projets/checklists_ia/dashboard`

#### 📈 MARKETING
- **CRM+Campaigns** : `/marketing/crm_campaigns/dashboard`
- **SEO Agent Pro** : `/marketing/seo_agent_pro/dashboard`
- **Copy Writer IA** : `/marketing/copy_writer_ia/dashboard`
- **Social Automator** : `/marketing/social_automator/dashboard`

#### 👥 RESSOURCES HUMAINES
- **RH Suite** : `/rh/rh_suite/dashboard`
- **Paie Pro** : `/rh/paie_pro/dashboard`
- **Recrutement IA** : `/rh/recrutement_ia/dashboard`
- **Formation Hub** : `/rh/formation_hub/dashboard`

---

## 🤖 TESTER LES AGENTS IA

### 📡 **ENDPOINTS IA DISPONIBLES**
```bash
# Test de génération de texte
POST http://localhost:8085/api/generate
Body: {"prompt": "Bonjour OASIS IA", "max_tokens": 100}

# Test de l'agent Insight Engine  
POST http://localhost:8085/api/agents/insight_engine
Body: {}

# Test de l'agent Legal Guardian
POST http://localhost:8085/api/agents/legal_guardian  
Body: {}

# Statut du système IA
GET http://localhost:8085/api/health
```

### 🧠 **AUTOPILOT V2 & MEMORY ENGINE**
Les agents IA sont intégrés dans chaque module :
- **Suggestions intelligentes** contextuelles
- **Automatisation** des tâches répétitives  
- **Apprentissage** des préférences utilisateur
- **Optimisation** des workflows

---

## 🔧 DÉPANNAGE

### ❌ **PROBLÈMES COURANTS**

#### 1. **Port occupé** 
```bash
# Vérifier les ports utilisés
netstat -an | findstr "8080"

# Utiliser un autre port
python -m http.server 3000
```

#### 2. **Erreurs Flutter**
```bash
# Nettoyer le cache
flutter clean
flutter pub get

# Régénérer le build
flutter build web --release
```

#### 3. **Services non connectés**
```bash
# Vérifier PostgreSQL
Test-NetConnection localhost -Port 5432

# Vérifier AI Service  
Test-NetConnection localhost -Port 8085
```

### 📞 **SUPPORT TECHNIQUE**
- **Documentation** : `/docs/` dans le projet
- **Logs** : Vérifier les consoles navigateur (F12)
- **Configuration** : `frontend_flutter/lib/app_config.dart`

---

## 🎯 **PROCHAINES ÉTAPES**

1. **✅ Accéder à l'application** via http://localhost:8080
2. **👤 Créer/connecter un compte** utilisateur
3. **🏠 Explorer le dashboard** et les 32 modules
4. **🤖 Tester les agents IA** dans chaque module  
5. **📊 Analyser les performances** en temps réel
6. **🔧 Personnaliser** selon vos besoins

---

**🌟 FÉLICITATIONS ! Vous êtes maintenant prêt à explorer OASIS 2026 !**

*Votre plateforme d'automatisation d'entreprise alimentée par l'IA est opérationnelle.*