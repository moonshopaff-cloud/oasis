#!/usr/bin/env python3
"""
Service IA Oasis - Version simplifiée pour tests
Mode Mock uniquement pour éviter les dépendances lourdes
"""
import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional

# Configuration en mode développement
os.environ.setdefault("OASIS_AI_LLM_MOCK", "1")
os.environ.setdefault("OASIS_AI_LICENSE_SECRET", "dev_secret")

app = FastAPI(
    title="Oasis AI Service (Test Mode)",
    description="Service IA Oasis en mode test/mock",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Models
class HealthResponse(BaseModel):
    status: str
    version: str
    mode: str

class GenerateRequest(BaseModel):
    prompt: str
    system: Optional[str] = "Tu es un assistant IA professionnel."
    max_tokens: Optional[int] = 512

class GenerateResponse(BaseModel):
    response: str
    model: str = "mock"

class SummarizeRequest(BaseModel):
    text: str
    max_length: Optional[int] = 200

class ClassifyRequest(BaseModel):
    text: str
    categories: List[str]

class ExtractRequest(BaseModel):
    text: str
    entities: List[str]

class WatchdogReport(BaseModel):
    status: str
    timestamp: str
    metrics: dict
    recommendations: List[str]

# Routes de base
@app.get("/")
async def root():
    return {"message": "Oasis AI Service - Mode Test"}

@app.get("/api/health", response_model=HealthResponse)
async def health():
    return HealthResponse(
        status="ok",
        version="1.0.0",
        mode="mock"
    )

@app.post("/api/generate", response_model=GenerateResponse)
async def generate(request: GenerateRequest):
    # Simulation d'une réponse IA
    mock_responses = [
        f"Voici une réponse générée pour votre demande : '{request.prompt[:50]}...'",
        f"En tant qu'assistant IA, je peux vous aider avec : {request.prompt[:30]}",
        f"Réponse simulée basée sur le prompt : {request.prompt[:40]}..."
    ]
    
    import random
    response = random.choice(mock_responses)
    
    return GenerateResponse(response=response)

@app.post("/api/summarize")
async def summarize(request: SummarizeRequest):
    # Simulation de résumé
    words = request.text.split()[:50]  # Prendre les 50 premiers mots
    summary = " ".join(words) + "... [Résumé généré automatiquement]"
    
    return {
        "summary": summary,
        "original_length": len(request.text),
        "summary_length": len(summary),
        "reduction_ratio": 0.3
    }

@app.post("/api/classify")
async def classify(request: ClassifyRequest):
    # Simulation de classification
    import random
    category = random.choice(request.categories)
    confidence = random.uniform(0.7, 0.95)
    
    return {
        "category": category,
        "confidence": confidence,
        "all_scores": {cat: random.uniform(0.1, 0.9) for cat in request.categories}
    }

@app.post("/api/extract")
async def extract(request: ExtractRequest):
    # Simulation d'extraction d'entités
    extracted = {}
    for entity in request.entities:
        # Simuler des entités trouvées
        if entity.lower() in request.text.lower():
            extracted[entity] = [f"exemple_{entity}_{i}" for i in range(1, 3)]
        else:
            extracted[entity] = []
    
    return {"extracted_entities": extracted}

# Routes RAG (mock)
@app.post("/api/rag/query")
async def rag_query(query: dict):
    return {
        "answer": f"Réponse RAG simulée pour : {query.get('question', 'question inconnue')}",
        "sources": ["document1.pdf", "document2.pdf"],
        "confidence": 0.85
    }

@app.post("/api/rag/add")
async def rag_add(document: dict):
    return {
        "status": "added",
        "document_id": "mock_doc_123",
        "chunks": 5
    }

# Routes License (mock)
@app.post("/api/license/generate")
async def license_generate(request: dict):
    return {
        "license_key": "OASIS-MOCK-2025-ABCD-EFGH",
        "valid_until": "2025-12-31",
        "features": ["ai_core", "rag", "watchdog"]
    }

@app.post("/api/license/validate")
async def license_validate(request: dict):
    return {
        "valid": True,
        "expires": "2025-12-31",
        "features": ["all"]
    }

# Routes Watchdog (mock)
@app.get("/api/watchdog/status")
async def watchdog_status():
    return {
        "status": "healthy",
        "uptime": "24h",
        "last_check": "2025-10-23T10:00:00Z"
    }

@app.post("/api/watchdog/diagnose")
async def watchdog_diagnose(request: dict = None):
    return {
        "report": {
            "status": "healthy",
            "cpu_usage": 25.5,
            "memory_usage": 512,
            "disk_space": "85% free",
            "recommendations": [
                "Système en bon état",
                "Aucune action requise",
                "Surveillance continue active"
            ],
            "alerts": [],
            "timestamp": "2025-10-23T10:00:00Z"
        }
    }

# Routes agents IA (mock)
@app.post("/api/agents/insight_engine")
async def insight_engine(data: dict):
    return {
        "insights": ["Tendance à la hausse", "Pic d'activité prévu"],
        "confidence": 0.78
    }

@app.post("/api/agents/client_retention")
async def client_retention(data: dict):
    return {
        "risk_score": 0.25,
        "recommendations": ["Contact personnalisé", "Offre promotionnelle"],
        "priority": "medium"
    }

@app.post("/api/agents/legal_guardian")
async def legal_guardian(data: dict):
    return {
        "compliance_score": 0.95,
        "issues": [],
        "recommendations": ["Conformité RGPD OK"]
    }

if __name__ == "__main__":
    import uvicorn
    print("🚀 Démarrage du service IA Oasis (Mode Test)")
    print("📡 Endpoints disponibles :")
    print("   - GET  /api/health")
    print("   - POST /api/generate")
    print("   - POST /api/summarize")
    print("   - POST /api/classify")
    print("   - POST /api/extract")
    print("   - POST /api/rag/*")
    print("   - POST /api/license/*")
    print("   - GET  /api/watchdog/*")
    print("   - POST /api/agents/*")
    print("")
    uvicorn.run("app_simple:app", host="127.0.0.1", port=8085, reload=True)