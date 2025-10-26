# Service IA Oasis v2025.10

Service d'intelligence artificielle CPU-only utilisant llama.cpp pour exécuter les 13 agents IA autonomes d'Oasis.

## Architecture

- **LLM**: Mistral 7B Instruct (quantifié Q4_K_M pour CPU)
- **Embeddings**: all-MiniLM-L6-v2 (quantifié q4_0)
- **Runtime**: llama.cpp (optimisé CPU)
- **API**: FastAPI + Uvicorn

## Modèles requis

Téléchargez les modèles GGUF et placez-les dans `ai_service/models/`:

### Modèle principal (LLM)
```bash
# Mistral 7B Instruct v0.2 Q4_K_M (~4.4 GB)
wget https://huggingface.co/TheBloke/Mistral-7B-Instruct-v0.2-GGUF/resolve/main/mistral-7b-instruct-v0.2.Q4_K_M.gguf \
  -O ai_service/models/mistral-7b-instruct-v0.2.Q4_K_M.gguf
```

### Modèle d'embeddings (optionnel)
```bash
# all-MiniLM-L6-v2 quantified (~25 MB)
wget https://huggingface.co/leliuga/all-MiniLM-L6-v2-GGUF/resolve/main/all-MiniLM-L6-v2-q4_0.gguf \
  -O ai_service/models/all-MiniLM-L6-v2-q4_0.gguf
```

## Configuration

Variables d'environnement (dans `.env` ou `docker-compose.yml`):

```env
MODEL_PATH=/models/mistral-7b-instruct-v0.2.Q4_K_M.gguf
EMBEDDINGS_MODEL_PATH=/models/all-MiniLM-L6-v2-q4_0.gguf
HOST=0.0.0.0
PORT=8080
THREADS=4              # Nombre de threads CPU à utiliser
CONTEXT_SIZE=4096      # Taille du contexte (en tokens)
LOG_LEVEL=info
```

## Les 13 agents IA

1. **billing_guardian** - Surveillance facturation et relances
2. **inventory_planner** - Planification inventaire et réapprovisionnement
3. **logistics_router** - Optimisation des itinéraires de livraison
4. **rh_manager** - Gestion RH (absences, congés, planning)
5. **compliance_dpo** - Conformité RGPD et DPO
6. **security_sentry** - Surveillance sécurité et détection d'intrusions
7. **marketing_ai** - Optimisation campagnes marketing
8. **backup_guardian** - Gestion et vérification des sauvegardes
9. **meta_admin** - Surveillance système et métriques
10. **strategic_advisor** - Analyse KPIs et recommandations stratégiques
11. **auto_maintainer** - Maintenance automatique et nettoyage
12. **forecast_analyst** - Prévisions et analyses prédictives
13. **seo_agent** - Optimisation SEO autonome

## API Endpoints

### Health Check
```bash
GET /health
```

### Exécuter un agent
```bash
POST /api/run-agent
Content-Type: application/json

{
  "agent_type": "billing_guardian",
  "task_name": "daily_unpaid_invoices_check",
  "input_data": {
    "check_overdue": true,
    "send_reminders": true
  }
}
```

### Optimiser une page SEO
```bash
POST /api/seo/optimize
Content-Type: application/json

{
  "url": "https://example.com/page",
  "title": "Mon titre",
  "content": "Contenu de la page..."
}
```

### Générer un article de blog
```bash
POST /api/seo/generate-article
Content-Type: application/json

{
  "topic": "Les avantages du cloud computing"
}
```

## Démarrage

### Avec Docker Compose (recommandé)
```bash
docker-compose up -d ai_service
```

### En local
```bash
cd ai_service
pip install -r requirements.txt
python server.py
```

## Performance CPU

Configuration recommandée:
- **CPU**: 4 cores minimum (8 recommandés)
- **RAM**: 8 GB minimum (16 GB recommandés)
- **Disque**: 10 GB pour les modèles

Performances estimées (CPU 4 cores):
- Inférence: ~5-10 tokens/seconde
- Temps de réponse: 10-30 secondes par tâche
- Capacité: ~100 tâches/heure

## Optimisations

Pour améliorer les performances CPU:

1. **Augmenter les threads**: `THREADS=8`
2. **Réduire le contexte**: `CONTEXT_SIZE=2048`
3. **Utiliser un modèle plus petit**: Mistral 7B Q2_K (~2.5 GB)
4. **Compiler avec optimisations**: `cmake -DLLAMA_NATIVE=ON`

## Logs

Les logs sont stockés dans `ai_service/logs/`:
- `server.log` - Logs du serveur FastAPI
- `llama.log` - Logs de llama.cpp

## Troubleshooting

### Erreur: "Model file not found"
→ Téléchargez les modèles GGUF dans `ai_service/models/`

### Erreur: "llama.cpp timeout"
→ Augmentez le timeout ou réduisez `max_tokens`

### Performance lente
→ Augmentez `THREADS` ou utilisez un modèle quantifié plus agressivement (Q2_K)

## Licence

MIT
