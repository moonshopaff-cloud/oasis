#!/usr/bin/env python3
"""
OASIS ERROR HANDLER 2026 - GESTIONNAIRE ERREURS UNIVERSEL
========================================================
Gestion complète erreurs FastAPI avec logging UTF-8
Compatible asyncio + Windows + Linux
"""

import asyncio
import logging
import traceback
import json
from datetime import datetime
from typing import Dict, Any, Optional, Union
from fastapi import FastAPI, Request, HTTPException
from fastapi.responses import JSONResponse
from fastapi.exceptions import RequestValidationError
from starlette.exceptions import HTTPException as StarletteHTTPException
import uvicorn

# Configuration logging UTF-8
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('oasis_errors_2026.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger("oasis_error_handler")

class OasisErrorHandler:
    """Gestionnaire d'erreurs universel Oasis 2026"""
    
    def __init__(self, app: FastAPI):
        self.app = app
        self.error_stats = {
            "total_errors": 0,
            "http_errors": 0,
            "validation_errors": 0,
            "internal_errors": 0,
            "asyncio_errors": 0,
            "last_error": None
        }
        
        # Installer les handlers
        self._install_handlers()
        
        logger.info("🛡️ Gestionnaire erreurs Oasis 2026 installé")
    
    def _install_handlers(self):
        """Installer tous les gestionnaires d'erreurs"""
        
        # Erreurs HTTP génériques
        @self.app.exception_handler(StarletteHTTPException)
        async def http_exception_handler(request: Request, exc: StarletteHTTPException):
            return await self._handle_http_error(request, exc)
        
        # Erreurs de validation
        @self.app.exception_handler(RequestValidationError)
        async def validation_exception_handler(request: Request, exc: RequestValidationError):
            return await self._handle_validation_error(request, exc)
        
        # Erreurs internes génériques
        @self.app.exception_handler(Exception)
        async def general_exception_handler(request: Request, exc: Exception):
            return await self._handle_internal_error(request, exc)
        
        # Middleware pour capturer erreurs asyncio
        @self.app.middleware("http")
        async def error_handling_middleware(request: Request, call_next):
            try:
                response = await call_next(request)
                return response
            except asyncio.CancelledError:
                return await self._handle_asyncio_error(request, "Request cancelled")
            except asyncio.TimeoutError:
                return await self._handle_asyncio_error(request, "Request timeout")
            except Exception as e:
                return await self._handle_internal_error(request, e)
    
    async def _handle_http_error(self, request: Request, exc: StarletteHTTPException) -> JSONResponse:
        """Gérer erreurs HTTP"""
        self.error_stats["http_errors"] += 1
        self.error_stats["total_errors"] += 1
        self.error_stats["last_error"] = datetime.now()
        
        error_detail = {
            "error": "HTTP_ERROR",
            "status_code": exc.status_code,
            "detail": exc.detail,
            "path": str(request.url.path),
            "method": request.method,
            "timestamp": datetime.now().isoformat(),
            "request_id": getattr(request.state, "request_id", "unknown")
        }
        
        # Log selon criticité
        if exc.status_code >= 500:
            logger.error(f"🚨 Erreur HTTP {exc.status_code}: {exc.detail} - {request.url.path}")
        else:
            logger.warning(f"⚠️ Erreur HTTP {exc.status_code}: {exc.detail} - {request.url.path}")
        
        return JSONResponse(
            status_code=exc.status_code,
            content=error_detail
        )
    
    async def _handle_validation_error(self, request: Request, exc: RequestValidationError) -> JSONResponse:
        """Gérer erreurs de validation"""
        self.error_stats["validation_errors"] += 1
        self.error_stats["total_errors"] += 1
        self.error_stats["last_error"] = datetime.now()
        
        # Formater erreurs de validation
        validation_errors = []
        for error in exc.errors():
            validation_errors.append({
                "field": " -> ".join(str(x) for x in error["loc"]),
                "message": error["msg"],
                "type": error["type"],
                "input": error.get("input")
            })
        
        error_detail = {
            "error": "VALIDATION_ERROR",
            "status_code": 422,
            "detail": "Erreur de validation des données",
            "validation_errors": validation_errors,
            "path": str(request.url.path),
            "method": request.method,
            "timestamp": datetime.now().isoformat(),
            "request_id": getattr(request.state, "request_id", "unknown")
        }
        
        logger.warning(f"📝 Erreur validation: {len(validation_errors)} champs - {request.url.path}")
        
        return JSONResponse(
            status_code=422,
            content=error_detail
        )
    
    async def _handle_internal_error(self, request: Request, exc: Exception) -> JSONResponse:
        """Gérer erreurs internes"""
        self.error_stats["internal_errors"] += 1
        self.error_stats["total_errors"] += 1
        self.error_stats["last_error"] = datetime.now()
        
        # Capturer stack trace
        tb_str = traceback.format_exc()
        
        error_detail = {
            "error": "INTERNAL_ERROR",
            "status_code": 500,
            "detail": "Erreur interne du serveur",
            "exception_type": type(exc).__name__,
            "exception_message": str(exc),
            "path": str(request.url.path),
            "method": request.method,
            "timestamp": datetime.now().isoformat(),
            "request_id": getattr(request.state, "request_id", "unknown")
        }
        
        logger.error(f"💥 Erreur interne: {type(exc).__name__}: {exc} - {request.url.path}")
        logger.error(f"Stack trace:\n{tb_str}")
        
        return JSONResponse(
            status_code=500,
            content=error_detail
        )
    
    async def _handle_asyncio_error(self, request: Request, error_msg: str) -> JSONResponse:
        """Gérer erreurs asyncio"""
        self.error_stats["asyncio_errors"] += 1
        self.error_stats["total_errors"] += 1
        self.error_stats["last_error"] = datetime.now()
        
        error_detail = {
            "error": "ASYNCIO_ERROR",
            "status_code": 408,
            "detail": error_msg,
            "path": str(request.url.path),
            "method": request.method,
            "timestamp": datetime.now().isoformat(),
            "request_id": getattr(request.state, "request_id", "unknown")
        }
        
        logger.warning(f"⏱️ Erreur asyncio: {error_msg} - {request.url.path}")
        
        return JSONResponse(
            status_code=408,
            content=error_detail
        )
    
    def get_error_stats(self) -> Dict[str, Any]:
        """Obtenir statistiques d'erreurs"""
        return {
            **self.error_stats,
            "last_error": self.error_stats["last_error"].isoformat() if self.error_stats["last_error"] else None
        }
    
    async def add_request_id_middleware(self):
        """Ajouter middleware pour tracking des requêtes"""
        import uuid
        
        @self.app.middleware("http")
        async def add_request_id(request: Request, call_next):
            request.state.request_id = str(uuid.uuid4())[:8]
            response = await call_next(request)
            response.headers["X-Request-ID"] = request.state.request_id
            return response

def setup_error_handling(app: FastAPI) -> OasisErrorHandler:
    """Configurer gestion d'erreurs complète"""
    handler = OasisErrorHandler(app)
    
    # Ajouter middleware request ID
    asyncio.create_task(handler.add_request_id_middleware())
    
    # Route pour statistiques erreurs
    @app.get("/api/errors/stats")
    async def get_error_statistics():
        """Obtenir statistiques d'erreurs"""
        return handler.get_error_stats()
    
    # Route santé avec vérification erreurs
    @app.get("/health/detailed")
    async def detailed_health_check():
        """Vérification santé détaillée"""
        stats = handler.get_error_stats()
        
        # Calculer score santé
        health_score = 100
        if stats["total_errors"] > 100:
            health_score -= 20
        if stats["internal_errors"] > 10:
            health_score -= 30
        if stats["asyncio_errors"] > 5:
            health_score -= 20
        
        status = "healthy"
        if health_score < 70:
            status = "degraded"
        if health_score < 50:
            status = "critical"
        
        return {
            "status": status,
            "health_score": max(0, health_score),
            "error_stats": stats,
            "timestamp": datetime.now().isoformat(),
            "service": "oasis_2026"
        }
    
    return handler

# Test du gestionnaire d'erreurs
if __name__ == "__main__":
    from fastapi import FastAPI
    
    app = FastAPI(title="Test Error Handler")
    error_handler = setup_error_handling(app)
    
    @app.get("/test/error")
    async def test_error():
        raise Exception("Test erreur interne")
    
    @app.get("/test/http")
    async def test_http_error():
        raise HTTPException(status_code=404, detail="Resource not found")
    
    @app.get("/test/validation")
    async def test_validation(number: int):
        return {"number": number}
    
    @app.get("/test/timeout")
    async def test_timeout():
        await asyncio.sleep(10)
        return {"status": "done"}
    
    print("🧪 Test serveur erreurs sur http://localhost:8000")
    print("Routes test:")
    print("  /test/error - Erreur interne")
    print("  /test/http - Erreur HTTP")
    print("  /test/validation?number=abc - Erreur validation")
    print("  /api/errors/stats - Statistiques")
    print("  /health/detailed - Santé détaillée")
    
    uvicorn.run(app, host="127.0.0.1", port=8000)