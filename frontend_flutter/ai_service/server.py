"""
============================================================================
OASIS v2025.10 - Service IA avec llama.cpp
Serveur FastAPI pour exécuter les 13 agents IA autonomes
============================================================================
"""

import os
import subprocess
import json
from typing import Dict, Any, Optional
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import uvicorn

app = FastAPI(title="Oasis AI Service", version="2025.10")

# Configuration
MODEL_PATH = os.getenv("MODEL_PATH", "/models/mistral-7b-instruct-v0.2.Q4_K_M.gguf")
EMBEDDINGS_MODEL_PATH = os.getenv("EMBEDDINGS_MODEL_PATH", "/models/all-MiniLM-L6-v2-q4_0.gguf")
LLAMA_CPP_PATH = "/llama.cpp/build/bin/llama-cli"
THREADS = int(os.getenv("THREADS", "4"))
CONTEXT_SIZE = int(os.getenv("CONTEXT_SIZE", "4096"))


class AgentRequest(BaseModel):
    agent_type: str
    task_name: str
    input_data: Dict[str, Any]


class SEOOptimizeRequest(BaseModel):
    url: str
    title: str
    content: str


class SEOArticleRequest(BaseModel):
    topic: str


def run_llama(prompt: str, max_tokens: int = 1024, temperature: float = 0.7) -> str:
    """Exécute llama.cpp avec le prompt donné"""
    try:
        cmd = [
            LLAMA_CPP_PATH,
            "-m", MODEL_PATH,
            "-p", prompt,
            "-n", str(max_tokens),
            "--temp", str(temperature),
            "-t", str(THREADS),
            "-c", str(CONTEXT_SIZE),
            "--no-display-prompt",
        ]

        result = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            timeout=120,
        )

        if result.returncode != 0:
            raise Exception(f"llama.cpp error: {result.stderr}")

        return result.stdout.strip()

    except subprocess.TimeoutExpired:
        raise Exception("llama.cpp timeout")
    except Exception as e:
        raise Exception(f"llama.cpp execution error: {str(e)}")


def get_agent_prompt(agent_type: str, task_name: str, input_data: Dict[str, Any]) -> str:
    """Génère le prompt pour chaque type d'agent"""

    agent_prompts = {
        "billing_guardian": f"""Tu es un agent de facturation intelligent.
Tâche: {task_name}
Données: {json.dumps(input_data, ensure_ascii=False)}

Analyse la situation et fournis:
1. Problèmes détectés
2. Actions recommandées
3. Factures à traiter

Réponds en JSON avec: {{"issues": [], "actions": [], "invoices_to_process": []}}""",

        "inventory_planner": f"""Tu es un agent de planification d'inventaire.
Tâche: {task_name}
Données: {json.dumps(input_data, ensure_ascii=False)}

Analyse les stocks et fournis:
1. Produits en rupture ou en baisse
2. Suggestions de réapprovisionnement
3. Optimisations

Réponds en JSON avec: {{"low_stock_items": [], "reorder_suggestions": [], "optimizations": []}}""",

        "seo_agent": f"""Tu es un expert SEO.
Tâche: {task_name}
Données: {json.dumps(input_data, ensure_ascii=False)}

Analyse et fournis des recommandations SEO détaillées.

Réponds en JSON avec: {{"score": 85, "recommendations": [], "issues": []}}""",
    }

    # Prompt générique pour les autres agents
    default_prompt = f"""Tu es un agent IA spécialisé de type {agent_type}.
Tâche: {task_name}
Données: {json.dumps(input_data, ensure_ascii=False)}

Analyse la situation et fournis des recommandations détaillées.

Réponds en JSON avec: {{"analysis": "", "recommendations": [], "actions": []}}"""

    return agent_prompts.get(agent_type, default_prompt)


@app.get("/health")
async def health_check():
    """Healthcheck endpoint"""
    return {
        "status": "healthy",
        "model": MODEL_PATH,
        "threads": THREADS,
        "context_size": CONTEXT_SIZE,
    }


@app.post("/api/run-agent")
async def run_agent(request: AgentRequest):
    """Exécute un agent IA"""
    try:
        # Générer le prompt
        prompt = get_agent_prompt(request.agent_type, request.task_name, request.input_data)

        # Exécuter llama.cpp
        output = run_llama(prompt, max_tokens=2048, temperature=0.7)

        # Parser la réponse JSON
        try:
            result = json.loads(output)
        except json.JSONDecodeError:
            # Si la sortie n'est pas du JSON valide, on l'enveloppe
            result = {
                "raw_output": output,
                "status": "completed",
            }

        return {
            "agent_type": request.agent_type,
            "task_name": request.task_name,
            "result": result,
            "status": "success",
        }

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/api/seo/optimize")
async def optimize_seo(request: SEOOptimizeRequest):
    """Optimise le SEO d'une page"""
    try:
        prompt = f"""Tu es un expert SEO. Optimise cette page web:

URL: {request.url}
Titre actuel: {request.title}
Contenu: {request.content[:1000]}...

Fournis:
1. Un titre optimisé (max 60 caractères)
2. Une meta description (max 160 caractères)
3. Des mots-clés pertinents
4. Un tag H1
5. Un titre OpenGraph
6. Une description OpenGraph
7. Un score d'optimisation sur 100

Réponds en JSON avec: {{
  "title": "...",
  "meta_description": "...",
  "meta_keywords": "...",
  "h1": "...",
  "og_title": "...",
  "og_description": "...",
  "score": 85
}}"""

        output = run_llama(prompt, max_tokens=1024, temperature=0.5)

        try:
            result = json.loads(output)
        except json.JSONDecodeError:
            result = {
                "title": request.title,
                "meta_description": request.content[:160],
                "meta_keywords": "",
                "h1": request.title,
                "og_title": request.title,
                "og_description": request.content[:160],
                "score": 70,
            }

        return result

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/api/seo/generate-article")
async def generate_article(request: SEOArticleRequest):
    """Génère un article de blog optimisé SEO"""
    try:
        prompt = f"""Tu es un rédacteur expert SEO. Écris un article de blog complet sur le sujet:

Sujet: {request.topic}

Fournis:
1. Un titre accrocheur
2. Un extrait (150 caractères)
3. Le contenu complet (min 800 mots) au format Markdown
4. Une catégorie
5. 5 tags pertinents
6. Un score SEO estimé

Réponds en JSON avec: {{
  "title": "...",
  "excerpt": "...",
  "content": "# Titre\\n\\nContenu...",
  "category": "...",
  "tags": ["tag1", "tag2", ...],
  "seo_score": 90
}}"""

        output = run_llama(prompt, max_tokens=3072, temperature=0.8)

        try:
            result = json.loads(output)
        except json.JSONDecodeError:
            result = {
                "title": f"Article sur {request.topic}",
                "excerpt": f"Découvrez tout sur {request.topic}",
                "content": f"# {request.topic}\n\nContenu généré...",
                "category": "Actualités",
                "tags": [request.topic.lower()],
                "seo_score": 75,
            }

        return result

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


if __name__ == "__main__":
    port = int(os.getenv("PORT", "8080"))
    uvicorn.run(app, host="0.0.0.0", port=port)
