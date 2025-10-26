#!/usr/bin/env python3
"""
OASIS AI SERVICE 2026 - STABLE LAUNCHER
======================================
Service IA stable avec gestion d'erreurs robuste et monitoring
"""

import os
import sys
import asyncio
import signal
import logging
import time
from typing import Dict, Any
import uvicorn
from fastapi import FastAPI, HTTPException, Request, BackgroundTasks
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field
from datetime import datetime, timedelta

# Configuration logging UTF-8 sécurisée
try:
    # Handler console avec encodage UTF-8
    console_handler = logging.StreamHandler()
    console_handler.setLevel(logging.INFO)
    
    # Handler fichier avec encodage UTF-8 explicite
    file_handler = logging.FileHandler('oasis_ai_2026.log', mode='a', encoding='utf-8')
    file_handler.setLevel(logging.INFO)
    
    # Format sans emojis pour compatibilité Windows
    formatter = logging.Formatter(
        '%(asctime)s - %(name)s - %(levelname)s - [%(filename)s:%(lineno)d] - %(message)s'
    )
    console_handler.setFormatter(formatter)
    file_handler.setFormatter(formatter)
    
    # Configuration logger
    logger = logging.getLogger("oasis_ai_2026")
    logger.setLevel(logging.INFO)
    logger.addHandler(console_handler)
    logger.addHandler(file_handler)
    
except Exception as e:
    # Fallback basique si problème d'encodage
    logging.basicConfig(level=logging.INFO)
    logger = logging.getLogger("oasis_ai_2026")
    logger.error(f"Probleme configuration logging: {e}")

class HealthMetrics:
    """Métriques de santé du service"""
    def __init__(self):
        self.start_time = datetime.now()
        self.request_count = 0
        self.error_count = 0
        self.last_activity = datetime.now()
        
    def record_request(self):
        self.request_count += 1
        self.last_activity = datetime.now()
        
    def record_error(self):
        self.error_count += 1
        
    def get_metrics(self) -> Dict[str, Any]:
        uptime = datetime.now() - self.start_time
        return {
            "status": "healthy",
            "uptime_seconds": int(uptime.total_seconds()),
            "uptime_human": str(uptime),
            "requests_total": self.request_count,
            "errors_total": self.error_count,
            "error_rate": self.error_count / max(self.request_count, 1),
            "last_activity": self.last_activity.isoformat(),
            "version": "2026.1.0",
            "mode": "stable"
        }

# Instance globale des métriques
health_metrics = HealthMetrics()

# Mock responses pour tests sans dépendances lourdes
class MockAIService:
    """Service IA mock pour tests et développement"""
    
    @staticmethod
    def generate_text(prompt: str, **kwargs) -> str:
        """Génération de texte simulée"""
        responses = [
            f"Réponse IA générée pour votre demande : '{prompt[:50]}...'",
            f"En tant qu'assistant Oasis IA, je recommande : {prompt[:30]}",
            f"Analyse complète de votre requête : {prompt[:40]}..."
        ]
        import random
        return random.choice(responses)
    
    @staticmethod
    def summarize_text(text: str, max_length: int = 200) -> str:
        """Résumé de texte simulé"""
        words = text.split()[:max_length//10]
        return " ".join(words) + "... [Résumé automatique Oasis IA]"
    
    @staticmethod
    def classify_text(text: str, categories: list) -> dict:
        """Classification simulée"""
        import random
        category = random.choice(categories)
        confidence = random.uniform(0.75, 0.95)
        return {
            "category": category,
            "confidence": confidence,
            "all_scores": {cat: random.uniform(0.1, 0.9) for cat in categories}
        }
    
    @staticmethod
    def extract_entities(text: str, entities: list) -> dict:
        """Extraction d'entités simulée"""
        extracted = {}
        for entity in entities:
            if entity.lower() in text.lower():
                extracted[entity] = [f"exemple_{entity}_{i}" for i in range(1, 3)]
            else:
                extracted[entity] = []
        return extracted

# Configuration FastAPI avec gestion robuste
app = FastAPI(
    title="Oasis AI 2026 - Service Stable",
    description="Service IA local stabilisé pour Oasis SaaS",
    version="2026.1.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# CORS permissif pour développement
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Middleware de monitoring robuste
@app.middleware("http")
async def monitoring_middleware(request: Request, call_next):
    """Middleware de monitoring et gestion d'erreurs asynchrone"""
    start_time = time.time()
    health_metrics.record_request()
    
    try:
        response = await call_next(request)
        process_time = time.time() - start_time
        
        # Log des requêtes importantes
        if request.url.path.startswith("/api/"):
            logger.info(f"[{response.status_code}] {request.method} {request.url.path} - {process_time:.3f}s")
        
        response.headers["X-Process-Time"] = str(process_time)
        return response
        
    except Exception as e:
        health_metrics.record_error()
        process_time = time.time() - start_time
        logger.error(f"Erreur middleware: {str(e)} - {request.method} {request.url.path} - {process_time:.3f}s")
        
        # Retour d'erreur structuré
        return JSONResponse(
            status_code=500,
            content={
                "error": "Erreur interne du serveur",
                "details": str(e),
                "path": str(request.url.path),
                "method": request.method,
                "timestamp": datetime.now().isoformat()
            }
        )
    
    try:
        response = await call_next(request)
        process_time = time.time() - start_time
        
        logger.info(f"{request.method} {request.url.path} - {response.status_code} - {process_time:.3f}s")
        
        # Ajouter headers de monitoring
        response.headers["X-Process-Time"] = str(process_time)
        response.headers["X-Service-Version"] = "2026.1.0"
        
        return response
        
    except Exception as e:
        health_metrics.record_error()
        process_time = time.time() - start_time
        
        logger.error(f"ERREUR {request.method} {request.url.path}: {e} - {process_time:.3f}s")
        
        return JSONResponse(
            status_code=500,
            content={
                "error": "Erreur interne du service IA",
                "detail": str(e),
                "timestamp": datetime.now().isoformat(),
                "path": str(request.url.path)
            }
        )

# Models Pydantic
class GenerateRequest(BaseModel):
    prompt: str
    system: str = "Tu es Oasis IA, assistant intelligent pour entreprises."
    max_tokens: int = 512

class SummarizeRequest(BaseModel):
    text: str
    max_length: int = 200

class ClassifyRequest(BaseModel):
    text: str
    categories: list

class ExtractRequest(BaseModel):
    text: str
    entities: list

# Endpoints principaux
@app.get("/")
async def root():
    """Endpoint racine"""
    return {
        "service": "Oasis AI 2026",
        "status": "operational",
        "version": "2026.1.0",
        "docs": "/docs",
        "health": "/api/health"
    }

@app.get("/api/health")
async def health():
    """Health check détaillé"""
    try:
        metrics = health_metrics.get_metrics()
        return metrics
    except Exception as e:
        logger.error(f"Erreur health check: {e}")
        return JSONResponse(
            status_code=503,
            content={"status": "unhealthy", "error": str(e)}
        )

@app.post("/api/generate")
async def generate(request: GenerateRequest, background_tasks: BackgroundTasks):
    """Génération de texte IA"""
    try:
        response = MockAIService.generate_text(
            request.prompt,
            max_tokens=request.max_tokens
        )
        
        return {
            "response": response,
            "model": "oasis-local-mock",
            "tokens": len(response.split()),
            "timestamp": datetime.now().isoformat()
        }
        
    except Exception as e:
        logger.error(f"Erreur génération: {e}")
        raise HTTPException(status_code=500, detail=f"Erreur génération IA: {e}")

@app.post("/api/summarize")
async def summarize(request: SummarizeRequest):
    """Résumé de texte"""
    try:
        summary = MockAIService.summarize_text(
            request.text, 
            request.max_length
        )
        
        return {
            "summary": summary,
            "original_length": len(request.text),
            "summary_length": len(summary),
            "reduction_ratio": len(summary) / len(request.text)
        }
        
    except Exception as e:
        logger.error(f"Erreur résumé: {e}")
        raise HTTPException(status_code=500, detail=f"Erreur résumé: {e}")

@app.post("/api/classify")
async def classify(request: ClassifyRequest):
    """Classification de texte"""
    try:
        result = MockAIService.classify_text(request.text, request.categories)
        return result
        
    except Exception as e:
        logger.error(f"Erreur classification: {e}")
        raise HTTPException(status_code=500, detail=f"Erreur classification: {e}")

@app.post("/api/extract")
async def extract(request: ExtractRequest):
    """Extraction d'entités"""
    try:
        entities = MockAIService.extract_entities(request.text, request.entities)
        return {"extracted_entities": entities}
        
    except Exception as e:
        logger.error(f"Erreur extraction: {e}")
        raise HTTPException(status_code=500, detail=f"Erreur extraction: {e}")

# Endpoints RAG
@app.post("/api/rag/query")
async def rag_query(data: dict):
    """Requête RAG"""
    try:
        question = data.get("question", "")
        return {
            "answer": f"Réponse RAG pour : {question}",
            "sources": ["document1.pdf", "document2.pdf"],
            "confidence": 0.87
        }
    except Exception as e:
        logger.error(f"Erreur RAG query: {e}")
        raise HTTPException(status_code=500, detail=f"Erreur RAG: {e}")

@app.post("/api/rag/add")
async def rag_add(data: dict):
    """Ajout document RAG"""
    try:
        return {
            "status": "added",
            "document_id": f"doc_{int(time.time())}",
            "chunks": 5
        }
    except Exception as e:
        logger.error(f"Erreur RAG add: {e}")
        raise HTTPException(status_code=500, detail=f"Erreur RAG add: {e}")

# Endpoints Agents IA
@app.post("/api/agents/insight_engine")
async def insight_engine(data: dict):
    """Agent Insight Engine"""
    return {
        "insights": ["Tendance croissante des ventes", "Optimisation stocks recommandée"],
        "confidence": 0.82,
        "recommendations": ["Augmenter stock produit A", "Campagne marketing produit B"]
    }

@app.post("/api/agents/client_retention")
async def client_retention(data: dict):
    """Agent rétention client"""
    return {
        "risk_score": 0.28,
        "recommendations": ["Contact personnalisé dans 7 jours", "Offre fidélité"],
        "priority": "medium"
    }

@app.post("/api/agents/legal_guardian")
async def legal_guardian(data: dict):
    """Agent gardien légal"""
    return {
        "compliance_score": 0.94,
        "issues": [],
        "recommendations": ["Conformité RGPD excellente", "Audit sécurité recommandé Q2"]
    }

# Endpoints License
@app.post("/api/license/generate")
async def license_generate(data: dict):
    """Génération licence"""
    return {
        "license_key": f"OASIS-2026-{int(time.time())}",
        "valid_until": "2025-12-31",
        "features": data.get("features", ["ai_core", "rag"])
    }

@app.post("/api/license/validate")
async def license_validate(data: dict):
    """Validation licence"""
    return {
        "valid": True,
        "expires": "2025-12-31",
        "features": ["all"]
    }

# Endpoints Watchdog
@app.get("/api/watchdog/status")
async def watchdog_status():
    """Statut surveillance"""
    return {
        "status": "monitoring",
        "uptime": str(datetime.now() - health_metrics.start_time),
        "last_check": datetime.now().isoformat(),
        "metrics": health_metrics.get_metrics()
    }

@app.post("/api/watchdog/diagnose")
async def watchdog_diagnose(data: dict = None):
    """Diagnostic système"""
    return {
        "report": {
            "status": "healthy",
            "cpu_usage": 15.5,
            "memory_usage": 256,
            "disk_space": "92% free",
            "recommendations": [
                "Système optimal",
                "Performances excellentes",
                "Aucune action requise"
            ],
            "alerts": [],
            "timestamp": datetime.now().isoformat()
        }
    }

# Gestion gracieuse des signaux
def signal_handler(signum, frame):
    """Gestionnaire d'arrêt gracieux"""
    logger.info(f"Signal {signum} reçu, arrêt gracieux...")
    sys.exit(0)

signal.signal(signal.SIGINT, signal_handler)
signal.signal(signal.SIGTERM, signal_handler)

# Fonction de lancement asynchrone
async def run_server_async():
    """Lance le serveur avec configuration asynchrone optimisée"""
    logger.info("Demarrage Oasis AI 2026 - Service Stable")
    logger.info("Endpoints disponibles :")
    logger.info("   - GET  / (racine)")
    logger.info("   - GET  /api/health (sante)")
    logger.info("   - POST /api/generate (generation)")
    logger.info("   - POST /api/summarize (resume)")
    logger.info("   - POST /api/classify (classification)")
    logger.info("   - POST /api/extract (extraction)")
    logger.info("   - POST /api/rag/* (RAG)")
    logger.info("   - POST /api/license/* (licences)")
    logger.info("   - GET  /api/watchdog/* (surveillance)")
    logger.info("   - POST /api/agents/* (agents IA)")
    logger.info("")
    logger.info("Documentation : http://127.0.0.1:8085/docs")
    logger.info("Service pret - Ecoute sur http://127.0.0.1:8085")
    logger.info("")
    
    # Configuration serveur Uvicorn avec gestion asynchrone
    config = uvicorn.Config(
        app=app,
        host="127.0.0.1",
        port=8085,
        log_level="info",
        access_log=True,
        reload=False,
        workers=1,
        loop="asyncio",
        timeout_keep_alive=30,
        timeout_graceful_shutdown=10
    )
    
    server = uvicorn.Server(config)
    await server.serve()

def run_server():
    """Point d'entrée synchrone pour lancement asynchrone"""
    try:
        asyncio.run(run_server_async())
    except KeyboardInterrupt:
        logger.info("Arret demande par utilisateur")
    except Exception as e:
        logger.error(f"Erreur critique serveur: {e}")
        sys.exit(1)

if __name__ == "__main__":
    run_server()