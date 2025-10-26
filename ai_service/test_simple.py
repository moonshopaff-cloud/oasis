#!/usr/bin/env python3
"""
Service IA Oasis - Version test ultra-simplifiée
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="Oasis AI Test Service")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {"message": "Oasis AI Service - Test OK"}

@app.get("/api/health")
async def health():
    return {
        "status": "ok",
        "version": "1.0.0",
        "mode": "test"
    }

@app.post("/api/generate")
async def generate(data: dict):
    prompt = data.get("prompt", "test")
    return {
        "response": f"Réponse simulée pour: {prompt}",
        "model": "mock"
    }

@app.post("/api/summarize")
async def summarize(data: dict):
    text = data.get("text", "")
    return {
        "summary": f"Résumé de: {text[:50]}...",
        "length": len(text)
    }

@app.post("/api/classify")
async def classify(data: dict):
    return {
        "category": "Facturation",
        "confidence": 0.85
    }

@app.post("/api/extract")
async def extract(data: dict):
    return {
        "extracted_entities": {
            "nom": ["Jean Dupont"],
            "email": ["jean@example.com"]
        }
    }

@app.post("/api/rag/query")
async def rag_query(data: dict):
    return {
        "answer": "Réponse RAG simulée",
        "sources": ["doc1.pdf"]
    }

@app.get("/api/watchdog/status")
async def watchdog_status():
    return {
        "status": "healthy",
        "uptime": "24h"
    }

@app.post("/api/agents/insight_engine")
async def insight_engine(data: dict):
    return {
        "insights": ["Tendance positive"],
        "confidence": 0.78
    }

@app.post("/api/agents/client_retention")
async def client_retention(data: dict):
    return {
        "risk_score": 0.25,
        "recommendations": ["Contact client"]
    }

@app.post("/api/license/generate")
async def license_generate(data: dict):
    return {
        "license_key": "OASIS-TEST-2025",
        "valid_until": "2025-12-31"
    }

if __name__ == "__main__":
    import uvicorn
    print("🚀 Service IA Oasis - Mode Test Simple")
    print("📡 Disponible sur http://127.0.0.1:8085")
    uvicorn.run(app, host="127.0.0.1", port=8085)