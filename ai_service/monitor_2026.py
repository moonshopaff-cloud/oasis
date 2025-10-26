#!/usr/bin/env python3
"""
OASIS MONITOR 2026 - SUPERVISION SYSTÈME
========================================
Monitoring temps réel avec logs UTF-8, uptime, métriques
Compatible Windows + Linux
"""

import asyncio
import json
import psutil
import time
import logging
from datetime import datetime, timedelta
from pathlib import Path
from typing import Dict, List, Any, Optional
from dataclasses import dataclass, asdict
import aiofiles
import platform

# Configuration logs UTF-8
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('monitor_2026.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger("oasis_monitor")

@dataclass
class SystemMetrics:
    """Métriques système"""
    timestamp: datetime
    cpu_percent: float
    memory_percent: float
    disk_percent: float
    network_sent: int
    network_recv: int
    process_count: int
    load_average: Optional[List[float]]
    uptime: float

@dataclass
class ServiceStatus:
    """Statut d'un service"""
    name: str
    status: str  # running, stopped, error
    pid: Optional[int]
    port: Optional[int]
    uptime: float
    memory_mb: float
    cpu_percent: float
    last_check: datetime
    error_count: int
    last_error: Optional[str]

@dataclass
class OasisHealth:
    """Santé globale Oasis"""
    status: str  # healthy, degraded, critical
    uptime: float
    services_count: int
    services_healthy: int
    memory_total_mb: float
    cpu_avg_percent: float
    errors_last_hour: int
    response_time_ms: float
    last_update: datetime

class OasisMonitor:
    """Moniteur système Oasis 2026"""
    
    def __init__(self, data_dir: str = "monitor_data"):
        self.data_dir = Path(data_dir)
        self.data_dir.mkdir(exist_ok=True)
        
        self.start_time = time.time()
        self.services: Dict[str, ServiceStatus] = {}
        self.metrics_history: List[SystemMetrics] = []
        self.alerts: List[Dict[str, Any]] = []
        
        # Configuration monitoring
        self.check_interval = 10  # secondes
        self.max_history = 1000  # points de données
        self.alert_thresholds = {
            "cpu_critical": 90.0,
            "memory_critical": 85.0,
            "disk_critical": 95.0,
            "response_time_critical": 5000,  # ms
            "error_rate_critical": 10  # erreurs/heure
        }
        
        self.is_running = False
        self._monitor_task: Optional[asyncio.Task] = None
        
        logger.info(f"Monitor Oasis 2026 initialisé - Plateforme: {platform.system()}")
    
    async def start(self):
        """Démarrer le monitoring"""
        if self.is_running:
            return
            
        self.is_running = True
        self._monitor_task = asyncio.create_task(self._monitor_loop())
        logger.info("🚀 Monitor Oasis démarré")
    
    async def stop(self):
        """Arrêter le monitoring"""
        self.is_running = False
        if self._monitor_task:
            self._monitor_task.cancel()
            try:
                await self._monitor_task
            except asyncio.CancelledError:
                pass
        logger.info("⏹️ Monitor Oasis arrêté")
    
    async def _monitor_loop(self):
        """Boucle principale de monitoring"""
        while self.is_running:
            try:
                # Collecter métriques système
                metrics = await self._collect_system_metrics()
                self.metrics_history.append(metrics)
                
                # Nettoyer historique
                if len(self.metrics_history) > self.max_history:
                    self.metrics_history = self.metrics_history[-self.max_history:]
                
                # Vérifier services
                await self._check_services()
                
                # Analyser alertes
                await self._analyze_alerts(metrics)
                
                # Sauvegarder données
                await self._save_monitoring_data()
                
                await asyncio.sleep(self.check_interval)
                
            except Exception as e:
                logger.error(f"Erreur monitoring: {e}")
                await asyncio.sleep(self.check_interval)
    
    async def _collect_system_metrics(self) -> SystemMetrics:
        """Collecter métriques système"""
        
        # Métriques CPU et mémoire
        cpu_percent = psutil.cpu_percent(interval=1)
        memory = psutil.virtual_memory()
        disk = psutil.disk_usage('/')
        
        # Métriques réseau
        network = psutil.net_io_counters()
        
        # Nombre de processus
        process_count = len(psutil.pids())
        
        # Load average (Linux uniquement)
        load_avg = None
        try:
            if platform.system() == "Linux":
                load_avg = list(psutil.getloadavg())
        except AttributeError:
            pass
        
        # Uptime système
        uptime = time.time() - psutil.boot_time()
        
        return SystemMetrics(
            timestamp=datetime.now(),
            cpu_percent=cpu_percent,
            memory_percent=memory.percent,
            disk_percent=disk.percent,
            network_sent=network.bytes_sent,
            network_recv=network.bytes_recv,
            process_count=process_count,
            load_average=load_avg,
            uptime=uptime
        )
    
    async def register_service(self, name: str, port: Optional[int] = None, 
                             pid: Optional[int] = None):
        """Enregistrer un service à monitorer"""
        self.services[name] = ServiceStatus(
            name=name,
            status="unknown",
            pid=pid,
            port=port,
            uptime=0.0,
            memory_mb=0.0,
            cpu_percent=0.0,
            last_check=datetime.now(),
            error_count=0,
            last_error=None
        )
        logger.info(f"Service enregistré: {name} (port:{port}, pid:{pid})")
    
    async def _check_services(self):
        """Vérifier l'état des services"""
        for service_name, service in self.services.items():
            try:
                if service.pid:
                    # Vérifier processus par PID
                    if psutil.pid_exists(service.pid):
                        proc = psutil.Process(service.pid)
                        service.status = "running"
                        service.memory_mb = proc.memory_info().rss / 1024 / 1024
                        service.cpu_percent = proc.cpu_percent()
                        service.uptime = time.time() - proc.create_time()
                    else:
                        service.status = "stopped"
                        service.pid = None
                
                elif service.port:
                    # Vérifier service par port
                    connections = psutil.net_connections()
                    port_active = any(
                        conn.laddr.port == service.port and conn.status == 'LISTEN'
                        for conn in connections if conn.laddr
                    )
                    service.status = "running" if port_active else "stopped"
                
                service.last_check = datetime.now()
                
            except Exception as e:
                service.status = "error"
                service.error_count += 1
                service.last_error = str(e)
                logger.warning(f"Erreur vérification service {service_name}: {e}")
    
    async def _analyze_alerts(self, metrics: SystemMetrics):
        """Analyser et générer des alertes"""
        alerts = []
        
        # Alerte CPU
        if metrics.cpu_percent > self.alert_thresholds["cpu_critical"]:
            alerts.append({
                "type": "cpu_critical",
                "message": f"CPU critique: {metrics.cpu_percent:.1f}%",
                "severity": "critical",
                "timestamp": datetime.now(),
                "value": metrics.cpu_percent
            })
        
        # Alerte Mémoire
        if metrics.memory_percent > self.alert_thresholds["memory_critical"]:
            alerts.append({
                "type": "memory_critical", 
                "message": f"Mémoire critique: {metrics.memory_percent:.1f}%",
                "severity": "critical",
                "timestamp": datetime.now(),
                "value": metrics.memory_percent
            })
        
        # Alerte Disque
        if metrics.disk_percent > self.alert_thresholds["disk_critical"]:
            alerts.append({
                "type": "disk_critical",
                "message": f"Disque critique: {metrics.disk_percent:.1f}%",
                "severity": "critical", 
                "timestamp": datetime.now(),
                "value": metrics.disk_percent
            })
        
        # Services arrêtés
        stopped_services = [s.name for s in self.services.values() if s.status == "stopped"]
        if stopped_services:
            alerts.append({
                "type": "services_down",
                "message": f"Services arrêtés: {', '.join(stopped_services)}",
                "severity": "warning",
                "timestamp": datetime.now(),
                "services": stopped_services
            })
        
        # Ajouter nouvelles alertes
        self.alerts.extend(alerts)
        
        # Nettoyer anciennes alertes (garder dernières 24h)
        cutoff = datetime.now() - timedelta(hours=24)
        self.alerts = [a for a in self.alerts if a["timestamp"] > cutoff]
        
        # Logger alertes critiques
        for alert in alerts:
            if alert["severity"] == "critical":
                logger.error(f"🚨 ALERTE CRITIQUE: {alert['message']}")
            else:
                logger.warning(f"⚠️ ALERTE: {alert['message']}")
    
    async def _save_monitoring_data(self):
        """Sauvegarder données de monitoring"""
        try:
            # Sauvegarder métriques récentes
            metrics_file = self.data_dir / "metrics.json"
            recent_metrics = self.metrics_history[-100:]  # 100 derniers points
            
            async with aiofiles.open(metrics_file, 'w', encoding='utf-8') as f:
                await f.write(json.dumps([asdict(m) for m in recent_metrics], 
                                       default=str, indent=2))
            
            # Sauvegarder statut services
            services_file = self.data_dir / "services.json"
            async with aiofiles.open(services_file, 'w', encoding='utf-8') as f:
                await f.write(json.dumps({name: asdict(service) 
                                        for name, service in self.services.items()}, 
                                       default=str, indent=2))
            
            # Sauvegarder alertes
            alerts_file = self.data_dir / "alerts.json" 
            async with aiofiles.open(alerts_file, 'w', encoding='utf-8') as f:
                await f.write(json.dumps(self.alerts, default=str, indent=2))
                
        except Exception as e:
            logger.error(f"Erreur sauvegarde monitoring: {e}")
    
    def get_health_status(self) -> OasisHealth:
        """Obtenir statut de santé global"""
        if not self.metrics_history:
            return OasisHealth(
                status="unknown",
                uptime=0,
                services_count=0,
                services_healthy=0,
                memory_total_mb=0,
                cpu_avg_percent=0,
                errors_last_hour=0,
                response_time_ms=0,
                last_update=datetime.now()
            )
        
        # Dernières métriques
        latest = self.metrics_history[-1]
        
        # Calculer moyennes
        recent_metrics = self.metrics_history[-60:]  # 10 minutes
        cpu_avg = sum(m.cpu_percent for m in recent_metrics) / len(recent_metrics)
        
        # Compter services sains
        services_healthy = sum(1 for s in self.services.values() if s.status == "running")
        
        # Compter erreurs dernière heure
        cutoff = datetime.now() - timedelta(hours=1)
        errors_last_hour = sum(1 for a in self.alerts 
                             if a["timestamp"] > cutoff and a["severity"] == "critical")
        
        # Déterminer statut global
        if errors_last_hour > 5 or latest.cpu_percent > 90 or latest.memory_percent > 90:
            status = "critical"
        elif errors_last_hour > 0 or latest.cpu_percent > 70 or latest.memory_percent > 70:
            status = "degraded"  
        else:
            status = "healthy"
        
        return OasisHealth(
            status=status,
            uptime=time.time() - self.start_time,
            services_count=len(self.services),
            services_healthy=services_healthy,
            memory_total_mb=psutil.virtual_memory().total / 1024 / 1024,
            cpu_avg_percent=cpu_avg,
            errors_last_hour=errors_last_hour,
            response_time_ms=0,  # À implémenter
            last_update=datetime.now()
        )
    
    async def get_dashboard_data(self) -> Dict[str, Any]:
        """Données pour dashboard de monitoring"""
        health = self.get_health_status()
        
        return {
            "health": asdict(health),
            "services": {name: asdict(service) for name, service in self.services.items()},
            "recent_metrics": [asdict(m) for m in self.metrics_history[-20:]],
            "active_alerts": [a for a in self.alerts if 
                            a["timestamp"] > datetime.now() - timedelta(hours=1)],
            "system_info": {
                "platform": platform.system(),
                "architecture": platform.architecture()[0],
                "processor": platform.processor(),
                "python_version": platform.python_version()
            }
        }

# Instance globale
oasis_monitor = OasisMonitor()

# Fonctions utilitaires
async def start_monitoring():
    """Démarrer monitoring global"""
    await oasis_monitor.start()

async def stop_monitoring():
    """Arrêter monitoring global"""
    await oasis_monitor.stop()

async def register_ai_service(port: int = 8085):
    """Enregistrer service IA"""
    await oasis_monitor.register_service("ai_service", port=port)

async def register_event_bus():
    """Enregistrer Event Bus"""
    await oasis_monitor.register_service("event_bus")

if __name__ == "__main__":
    async def test_monitor():
        print("🔍 Test Monitor Oasis 2026")
        
        await oasis_monitor.start()
        await register_ai_service(8085)
        await register_event_bus()
        
        # Tester pendant 30 secondes
        await asyncio.sleep(30)
        
        # Afficher dashboard
        dashboard = await oasis_monitor.get_dashboard_data()
        print(f"📊 Santé: {dashboard['health']['status']}")
        print(f"📈 Services: {dashboard['health']['services_healthy']}/{dashboard['health']['services_count']}")
        
        await oasis_monitor.stop()
        print("✅ Test terminé")
    
    asyncio.run(test_monitor())