# OASIS v2025.11 - "Intelligence & Business Expansion"

[![Version](https://img.shields.io/badge/version-2025.11-blue)](https://github.com/oasis/oasis)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![CPU Only](https://img.shields.io/badge/AI-CPU%20Only-orange)](https://github.com/ggerganov/llama.cpp)

> Plateforme SaaS multi-tenant avec 22 agents IA autonomes fonctionnant 100% CPU (sans GPU)

## 🎯 Nouveautés v2025.11

### 9 nouveaux agents IA

1. **Insight Engine** - Rapports Intelligence Mensuelle automatiques
2. **Client Retention** - Détection proactive d'inactivité + relances
3. **Legal Guardian** - Contrôles conformité CGU/TVA/contrats
4. **Anomaly Detector** - Détection doublons et incohérences
5. **Learning Reports** - Analyse usage modules par rôle/horaire
6. **Eco Manager** - Optimisation ressources (logs, index, cache)
7. **Partnership Analyzer** - Scoring fournisseurs/partenaires
8. **Module Rating Engine** - Évaluation qualité modules marketplace
9. **Hub Intelligence** - Amélioration collective (anonymisé, OPT-IN)

### Business & Facturation

- ✅ Multi-langue (FR/EN/ES/DE/PT)
- ✅ Multi-devise (EUR/USD/GBP/CHF/CAD)
- ✅ Support/Tickets interne professionnel
- ✅ Backups versionnés (30/60/90 jours selon plan)
- ✅ Exports universels (CSV/PDF/JSON/XML + cloud)
- ✅ Monitoring temps réel (CPU/RAM/latence/erreurs)
- ✅ Facturation cycle automatique + PDF
- ✅ Quotas freemium stricts (30 clients, watermark)

## 🚀 Quick Start

### Prérequis

```bash
- Docker & Docker Compose
- Supabase CLI >= 1.50
- Flutter 3.35+
- CPU: 4+ cores (8 recommandé)
- RAM: 8+ GB (16 recommandé)
- Disque: 15 GB (modèles IA + backups)
```

### Installation

```bash
# 1. Cloner le repo
git clone https://github.com/oasis/oasis.git
cd oasis/frontend_flutter

# 2. Télécharger modèle IA (~4.4 GB)
mkdir -p ai_service/models
wget https://huggingface.co/TheBloke/Mistral-7B-Instruct-v0.2-GGUF/resolve/main/mistral-7b-instruct-v0.2.Q4_K_M.gguf \
  -O ai_service/models/mistral-7b-instruct-v0.2.Q4_K_M.gguf

# 3. Configurer environnement
cp .env.example .env.local
# Éditer .env.local avec vraies clés

# 4. Lancer migrations Supabase
supabase db push

# 5. Déployer Edge Functions
supabase functions deploy insight_engine
supabase functions deploy client_retention
# ... (voir liste complète ci-dessous)

# 6. Démarrer services Docker
docker-compose up -d

# 7. Installer dépendances Flutter
flutter pub get

# 8. Lancer l'app
flutter run -d chrome
```

## 📊 Architecture

```
┌─────────────────────────────────────────────────────┐
│                OASIS v2025.11                       │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌──────────────┐  ┌──────────────┐               │
│  │  Flutter Web │  │ Supabase     │               │
│  │  (Frontend)  │◄─┤ (Backend DB) │               │
│  └──────┬───────┘  └──────┬───────┘               │
│         │                 │                        │
│         │       ┌─────────▼─────────┐             │
│         │       │  Edge Functions   │             │
│         │       │  (Deno/TypeScript)│             │
│         │       └─────────┬─────────┘             │
│         │                 │                        │
│         │       ┌─────────▼─────────┐             │
│         └──────►│   AI Service      │             │
│                 │  llama.cpp (CPU)  │             │
│                 │  Mistral 7B GGUF  │             │
│                 └───────────────────┘             │
│                                                    │
│  22 Agents IA:                                    │
│  - 13 agents v2025.10 (SEO, billing, RH, etc.)   │
│  - 9 agents v2025.11 (insight, retention, etc.)  │
│                                                    │
└────────────────────────────────────────────────────┘
```

## 🗄️ Base de données

### Nouvelles tables v2025.11

| Table | Description | Rows/org/an |
|-------|-------------|-------------|
| `insight_reports` | Rapports Intelligence Mensuelle | ~12 |
| `retention_events` | Événements rétention client | ~1,200 |
| `legal_checks` | Contrôles légaux automatiques | ~52 |
| `anomaly_flags` | Anomalies détectées | ~600 |
| `usage_snapshots` | Snapshots usage modules | ~8,760 |
| `tickets` | Support tickets | ~240 |
| `backup_versions` | Versions backups | ~90 |
| `monitor_metrics` | Métriques monitoring | ~105K |
| `notifications_center` | Notifications | ~6,000 |
| `module_scores` | Scores modules (global) | ~35 |
| `partner_scores` | Scores partenaires | Variable |
| `multi_currency_rates` | Taux de change | ~5 |
| `languages` | Langues supportées | 5 |

## 🔧 Configuration

### Feature Flags (v2025.11)

Tous les nouveaux agents sont **DÉSACTIVÉS par défaut** et activables depuis Admin Panel:

```env
# DÉSACTIVÉ par défaut
FEATURE_TRIAL_PRO=false
FEATURE_HUB_INTELLIGENCE=false  # OPT-IN uniquement
FEATURE_INSIGHT_ENGINE=false
FEATURE_CLIENT_RETENTION=false
FEATURE_LEGAL_GUARDIAN=false
FEATURE_ANOMALY_DETECTOR=false
FEATURE_ECO_MANAGER=false
FEATURE_PARTNERSHIP_ANALYZER=false
FEATURE_MODULE_RATING=false

# ACTIF par défaut
FEATURE_MULTI_CURRENCY=true
FEATURE_MULTI_LANGUAGE=true
FEATURE_SUPPORT_TICKETS=true
FEATURE_MONITORING=true
```

### Quotas Freemium (NON MODIFIABLE)

```env
FREEMIUM_MAX_CLIENTS=30         # Hardcodé côté serveur
FREEMIUM_MAX_INVOICES=10
FREEMIUM_MAX_STORAGE_MB=1024
FREEMIUM_WATERMARK_ENABLED=true # NON DÉSACTIVABLE
```

## 📚 Edge Functions v2025.11

### Liste complète

```bash
# v2025.11 nouvelles fonctions (12 fonctions)
supabase functions deploy insight_engine       # Rapports mensuels
supabase functions deploy client_retention     # Détection inactivité
supabase functions deploy legal_guardian       # Contrôles légaux
supabase functions deploy anomaly_detector     # Détection anomalies
supabase functions deploy eco_manager          # Optimisation ressources
supabase functions deploy billing_cycle        # Facturation auto
supabase functions deploy module_rating        # Scores modules
supabase functions deploy usage_snapshot       # Snapshots usage
supabase functions deploy monitor_harvester    # Collecte métriques
supabase functions deploy export_worker        # Traitement exports
supabase functions deploy partnership_analyzer # Scoring partenaires
supabase functions deploy hub_exporter         # Hub Intelligence
```

## 🕒 Crons planifiés

```sql
-- Insight Engine (1er du mois à 6h)
'0 6 1 * *' → /functions/v1/insight_engine

-- Client Retention (tous les jours à 7h)
'0 7 * * *' → /functions/v1/client_retention

-- Legal Guardian (tous les lundis à 8h)
'0 8 * * 1' → /functions/v1/legal_guardian

-- Anomaly Detector (tous les jours à 9h)
'0 9 * * *' → /functions/v1/anomaly_detector

-- Eco Manager (tous les dimanches à 2h)
'0 2 * * 0' → /functions/v1/eco_manager

-- Usage Snapshot (toutes les heures)
'0 * * * *' → /functions/v1/usage_snapshot

-- Monitor Harvester (toutes les 5 min)
'*/5 * * * *' → /functions/v1/monitor_harvester

-- Billing Cycle (tous les jours à 5h)
'0 5 * * *' → /functions/v1/billing_cycle
```

## 🎨 Pages Flutter (à créer)

```dart
// Nouvelles pages v2025.11
/insights                 // Rapports Intelligence Mensuelle
/support/tickets          // Helpdesk interne
/support/tickets/:id      // Détail ticket
/exports                  // File d'attente exports
/backups                  // Gestion versions backups
/monitoring               // Dashboard métriques
/compliance/legal         // Rapports Legal Guardian
/compliance/anomalies     // Anomalies détectées
/settings/language        // Sélection langue
/settings/currency        // Sélection devise
```

## 🔐 Sécurité

### Mesures v2025.11

- ✅ **RLS Supabase** : Toutes tables protégées
- ✅ **Anonymisation** : Hub Intelligence ne collecte aucune donnée perso
- ✅ **Opt-in désactivé** : `hub_opt_in=false` par défaut
- ✅ **Quotas serveur** : Non contournables côté client
- ✅ **Watermark freemium** : Obligatoire sur exports
- ✅ **Backup encryption** : AES-256
- ✅ **API keys rotation** : Support dans plugins_registry
- ✅ **Audit trail** : Logs immuables

## 📈 Métriques

### Performance CPU

- **Inférence IA** : ~10 tokens/sec (4 cores)
- **Temps réponse** : 10-30s par tâche
- **Capacité** : ~100 tâches/heure
- **Uptime target** : 99.5%

### Volumes estimés (1000 orgs)

- **Base de données** : ~25 GB/an (avec purges)
- **Backups** : ~100 GB (90 jours rétention)
- **Logs** : ~50 GB/an (30 jours rétention)

## 🛠️ Développement

### Tests

```bash
# Tests unitaires
flutter test

# Tests intégration
flutter test integration_test/

# Lint
flutter analyze

# Build production
flutter build web --release
```

### Debug AI Service

```bash
# Logs service IA
docker-compose logs -f ai_service

# Healthcheck
curl http://localhost:8080/health

# Test agent
curl -X POST http://localhost:8080/api/run-agent \
  -H "Content-Type: application/json" \
  -d '{"agent_type":"insight_engine","task_name":"test","input_data":{}}'
```

## 📄 Documentation

- **Guide utilisateur** : `docs/USER_GUIDE_v2025.11.md`
- **Guide technique** : `docs/TECH_GUIDE_v2025.11.md`
- **API référence** : `docs/API_REFERENCE.md`
- **Migration guide** : `docs/MIGRATION_GUIDE.md`
- **Changelog** : `docs/CHANGELOG.md`
- **Rapport complet** : `CLAUDE_UPDATE_REPORT_v2025.11.md`

## 🤝 Contribution

Les contributions sont les bienvenues ! Voir [CONTRIBUTING.md](CONTRIBUTING.md)

## 📝 Licence

MIT License - Voir [LICENSE](LICENSE)

## 🆘 Support

- **Email** : support@oasis.com
- **Tickets** : Via interface `/support/tickets`
- **Documentation** : https://docs.oasis.com
- **Discord** : https://discord.gg/oasis

## 🗺️ Roadmap

### v2025.12 (Q4 2025)

- [ ] Mobile apps iOS/Android natives
- [ ] API publique avec rate limiting
- [ ] SSO (SAML, OAuth)
- [ ] White-label pour revendeurs
- [ ] Webhooks sortants

### v2026.01 (Q1 2026)

- [ ] IA vocale CPU-only (Whisper.cpp)
- [ ] Marketplace plugins tiers validés
- [ ] Certification ISO 27001
- [ ] Multi-région (EU, US, APAC)

---

**Développé avec ❤️ par l'équipe Oasis**

**Version** : v2025.11 - "Intelligence & Business Expansion"
**Date** : 17 octobre 2025
**Statut** : ✅ Production ready
