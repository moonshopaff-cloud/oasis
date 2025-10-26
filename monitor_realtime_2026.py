#!/usr/bin/env python3
"""
MONITORING TEMPS RÉEL OASIS 2026
================================
Surveillance continue du système en production
- Métriques système (CPU, RAM, Disque)
- Santé services
- Performance API
- Alertes automatiques
- Dashboard temps réel
"""

import asyncio
import aiohttp
import psutil
import json
import time
import sys
from datetime import datetime, timedelta
from pathlib import Path
from typing import Dict, List, Any, Optional
from dataclasses import dataclass, asdict
import logging

# Configuration logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('monitor_realtime_2026.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger("monitor_realtime")

@dataclass
class SystemHealth:
    """État de santé système"""
    timestamp: str
    cpu_percent: float
    memory_percent: float
    memory_used_mb: float
    memory_available_mb: float
    disk_percent: float
    disk_free_gb: float
    load_average: Optional[List[float]]
    uptime_seconds: float

@dataclass
class ServiceHealth:
    """État de santé service"""
    name: str
    url: str
    status: int
    response_time_ms: float
    healthy: bool
    error: Optional[str]
    last_check: str

@dataclass
class AlertMetrics:
    """Métriques d'alerte"""
    cpu_threshold: float = 80.0
    memory_threshold: float = 85.0
    disk_threshold: float = 90.0
    response_time_threshold: float = 2000.0  # ms
    error_rate_threshold: float = 5.0  # %

class OasisMonitorRealtime:
    """Monitoring temps réel Oasis 2026"""
    
    def __init__(self, check_interval: int = 30):
        self.check_interval = check_interval
        self.base_url = "http://localhost:8085"
        self.running = False
        self.start_time = datetime.now()
        
        # Métriques
        self.system_history: List[SystemHealth] = []
        self.service_history: List[List[ServiceHealth]] = []
        self.alerts: List[Dict[str, Any]] = []
        
        # Configuration alertes
        self.alert_config = AlertMetrics()
        
        # Services à surveiller
        self.services = [
            {"name": "AI Service", "url": "/health"},
            {"name": "Memory Engine", "url": "/api/memory/status"},
            {"name": "Autopilot V2", "url": "/api/autopilot/status"},
            {"name": "Event Bus", "url": "/api/event_bus/status"},
        ]
        
        # Statistiques
        self.stats = {
            "total_checks": 0,
            "total_errors": 0,
            "uptime_start": self.start_time.isoformat(),
            "last_alert": None
        }
        
        logger.info("📊 Monitor temps réel Oasis 2026 initialisé")
    
    def get_system_health(self) -> SystemHealth:
        """Récupérer état système"""
        try:
            # Métriques CPU
            cpu_percent = psutil.cpu_percent(interval=1)
            
            # Métriques mémoire
            memory = psutil.virtual_memory()
            memory_percent = memory.percent
            memory_used_mb = memory.used / 1024 / 1024
            memory_available_mb = memory.available / 1024 / 1024
            
            # Métriques disque
            disk = psutil.disk_usage('/')
            disk_percent = disk.percent
            disk_free_gb = disk.free / 1024 / 1024 / 1024
            
            # Load average (Linux/Mac)
            load_average = None
            try:
                load_average = list(psutil.getloadavg())
            except AttributeError:
                pass
            
            # Uptime
            uptime_seconds = time.time() - psutil.boot_time()
            
            return SystemHealth(
                timestamp=datetime.now().isoformat(),
                cpu_percent=cpu_percent,
                memory_percent=memory_percent,
                memory_used_mb=memory_used_mb,
                memory_available_mb=memory_available_mb,
                disk_percent=disk_percent,
                disk_free_gb=disk_free_gb,
                load_average=load_average,
                uptime_seconds=uptime_seconds
            )
            
        except Exception as e:
            logger.error(f"❌ Erreur métriques système: {e}")
            return None
    
    async def check_service_health(self, service: Dict[str, str]) -> ServiceHealth:
        """Vérifier santé d'un service"""
        start_time = time.time()
        
        try:
            async with aiohttp.ClientSession() as session:
                async with session.get(
                    f"{self.base_url}{service['url']}",
                    timeout=10
                ) as response:
                    
                    response_time_ms = (time.time() - start_time) * 1000
                    
                    return ServiceHealth(
                        name=service['name'],
                        url=service['url'],
                        status=response.status,
                        response_time_ms=response_time_ms,
                        healthy=response.status == 200,
                        error=None,
                        last_check=datetime.now().isoformat()
                    )
                    
        except Exception as e:
            response_time_ms = (time.time() - start_time) * 1000
            
            return ServiceHealth(
                name=service['name'],
                url=service['url'],
                status=0,
                response_time_ms=response_time_ms,
                healthy=False,
                error=str(e),
                last_check=datetime.now().isoformat()
            )
    
    async def check_all_services(self) -> List[ServiceHealth]:
        """Vérifier tous les services"""
        tasks = [
            self.check_service_health(service) 
            for service in self.services
        ]
        
        return await asyncio.gather(*tasks)
    
    def analyze_alerts(self, system: SystemHealth, services: List[ServiceHealth]):
        """Analyser et générer alertes"""
        alerts = []
        
        # Alertes système
        if system:
            if system.cpu_percent > self.alert_config.cpu_threshold:
                alerts.append({
                    "type": "system",
                    "level": "warning",
                    "metric": "cpu",
                    "value": system.cpu_percent,
                    "threshold": self.alert_config.cpu_threshold,
                    "message": f"CPU élevé: {system.cpu_percent:.1f}%"
                })
            
            if system.memory_percent > self.alert_config.memory_threshold:
                alerts.append({
                    "type": "system",
                    "level": "warning", 
                    "metric": "memory",
                    "value": system.memory_percent,
                    "threshold": self.alert_config.memory_threshold,
                    "message": f"Mémoire élevée: {system.memory_percent:.1f}%"
                })
            
            if system.disk_percent > self.alert_config.disk_threshold:
                alerts.append({
                    "type": "system",
                    "level": "critical",
                    "metric": "disk",
                    "value": system.disk_percent,
                    "threshold": self.alert_config.disk_threshold,
                    "message": f"Disque plein: {system.disk_percent:.1f}%"
                })
        
        # Alertes services
        for service in services:
            if not service.healthy:
                alerts.append({
                    "type": "service",
                    "level": "critical",
                    "service": service.name,
                    "message": f"{service.name} indisponible: {service.error or 'Status ' + str(service.status)}"
                })
            
            elif service.response_time_ms > self.alert_config.response_time_threshold:
                alerts.append({
                    "type": "service",
                    "level": "warning",
                    "service": service.name,
                    "metric": "response_time",
                    "value": service.response_time_ms,
                    "threshold": self.alert_config.response_time_threshold,
                    "message": f"{service.name} lent: {service.response_time_ms:.0f}ms"
                })
        
        # Ajouter timestamp aux alertes
        for alert in alerts:
            alert["timestamp"] = datetime.now().isoformat()
        
        return alerts
    
    def save_metrics(self, system: SystemHealth, services: List[ServiceHealth]):
        """Sauvegarder métriques"""
        try:
            # Ajouter à l'historique
            if system:
                self.system_history.append(system)
            self.service_history.append(services)
            
            # Limiter historique (garder 24h de données à 30s interval = 2880 points)
            max_history = 2880
            if len(self.system_history) > max_history:
                self.system_history = self.system_history[-max_history:]
            if len(self.service_history) > max_history:
                self.service_history = self.service_history[-max_history:]
            
            # Sauvegarder dans fichier
            metrics_file = Path("metrics_realtime_2026.json")
            
            metrics_data = {
                "timestamp": datetime.now().isoformat(),
                "stats": self.stats,
                "current": {
                    "system": asdict(system) if system else None,
                    "services": [asdict(s) for s in services]
                },
                "recent_alerts": self.alerts[-10:],  # 10 dernières alertes
                "uptime_minutes": (datetime.now() - self.start_time).total_seconds() / 60
            }
            
            with open(metrics_file, 'w', encoding='utf-8') as f:
                json.dump(metrics_data, f, indent=2, ensure_ascii=False)
                
        except Exception as e:
            logger.error(f"❌ Erreur sauvegarde métriques: {e}")
    
    def display_dashboard(self, system: SystemHealth, services: List[ServiceHealth], alerts: List[Dict[str, Any]]):
        """Afficher dashboard temps réel"""
        
        # Nettoyer écran
        if sys.platform == "win32":
            import os
            os.system('cls')
        else:
            print('\033[2J\033[H')
        
        # Header
        print("=" * 80)
        print("🔥 OASIS 2026 - MONITORING TEMPS RÉEL")
        print("=" * 80)
        
        uptime = datetime.now() - self.start_time
        print(f"⏱️  Uptime: {str(uptime).split('.')[0]}")
        print(f"🔄 Vérifications: {self.stats['total_checks']}")
        print(f"❌ Erreurs: {self.stats['total_errors']}")
        print(f"🕐 Dernière vérification: {datetime.now().strftime('%H:%M:%S')}")
        print()
        
        # Système
        print("🖥️  SYSTÈME")
        print("-" * 40)
        if system:
            cpu_icon = "🔥" if system.cpu_percent > 80 else "⚡"
            mem_icon = "🔥" if system.memory_percent > 85 else "💾"
            disk_icon = "🔥" if system.disk_percent > 90 else "💿"
            
            print(f"{cpu_icon} CPU: {system.cpu_percent:5.1f}%")
            print(f"{mem_icon} RAM: {system.memory_percent:5.1f}% ({system.memory_used_mb:,.0f} MB utilisés)")
            print(f"{disk_icon} Disque: {system.disk_percent:5.1f}% ({system.disk_free_gb:.1f} GB libres)")
            
            if system.load_average:
                print(f"📊 Load Avg: {', '.join(f'{l:.2f}' for l in system.load_average)}")
        else:
            print("❌ Métriques système indisponibles")
        print()
        
        # Services
        print("🚀 SERVICES")
        print("-" * 40)
        for service in services:
            status_icon = "✅" if service.healthy else "❌"
            response_icon = "🐌" if service.response_time_ms > 1000 else "⚡"
            
            print(f"{status_icon} {service.name:<15} {response_icon} {service.response_time_ms:6.0f}ms")
            
            if service.error:
                print(f"   ↳ {service.error}")
        print()
        
        # Alertes
        if alerts:
            print("🚨 ALERTES ACTIVES")
            print("-" * 40)
            for alert in alerts[-5:]:  # 5 dernières alertes
                level_icon = "🔥" if alert["level"] == "critical" else "⚠️"
                time_str = datetime.fromisoformat(alert["timestamp"]).strftime('%H:%M:%S')
                print(f"{level_icon} {time_str} - {alert['message']}")
            print()
        
        # Performance trends
        if len(self.system_history) > 10:
            recent_cpu = [s.cpu_percent for s in self.system_history[-10:]]
            recent_mem = [s.memory_percent for s in self.system_history[-10:]]
            
            cpu_trend = "📈" if recent_cpu[-1] > recent_cpu[0] else "📉"
            mem_trend = "📈" if recent_mem[-1] > recent_mem[0] else "📉"
            
            print("📊 TENDANCES (10 dernières minutes)")
            print("-" * 40)
            print(f"CPU {cpu_trend} Moy: {sum(recent_cpu)/len(recent_cpu):.1f}% | Min: {min(recent_cpu):.1f}% | Max: {max(recent_cpu):.1f}%")
            print(f"RAM {mem_trend} Moy: {sum(recent_mem)/len(recent_mem):.1f}% | Min: {min(recent_mem):.1f}% | Max: {max(recent_mem):.1f}%")
            print()
        
        print("=" * 80)
        print(f"Prochaine vérification dans {self.check_interval}s... (Ctrl+C pour arrêter)")
        print("=" * 80)
    
    async def monitoring_loop(self):
        """Boucle principale de monitoring"""
        logger.info("🚀 Démarrage monitoring temps réel...")
        self.running = True
        
        try:
            while self.running:
                # Métriques système
                system_health = self.get_system_health()
                
                # Métriques services
                service_health = await self.check_all_services()
                
                # Analyser alertes
                new_alerts = self.analyze_alerts(system_health, service_health)
                
                # Ajouter nouvelles alertes
                self.alerts.extend(new_alerts)
                
                # Mettre à jour statistiques
                self.stats["total_checks"] += 1
                self.stats["total_errors"] += len([s for s in service_health if not s.healthy])
                
                if new_alerts:
                    self.stats["last_alert"] = datetime.now().isoformat()
                    
                    # Logger alertes critiques
                    for alert in new_alerts:
                        if alert["level"] == "critical":
                            logger.error(f"🚨 ALERTE CRITIQUE: {alert['message']}")
                        else:
                            logger.warning(f"⚠️ Alerte: {alert['message']}")
                
                # Sauvegarder métriques
                self.save_metrics(system_health, service_health)
                
                # Afficher dashboard
                self.display_dashboard(system_health, service_health, new_alerts)
                
                # Attendre prochain cycle
                await asyncio.sleep(self.check_interval)
                
        except KeyboardInterrupt:
            logger.info("🛑 Arrêt monitoring demandé par utilisateur")
        except Exception as e:
            logger.error(f"💥 Erreur monitoring: {e}")
        finally:
            self.running = False
    
    async def generate_report(self):
        """Générer rapport de session"""
        logger.info("📄 Génération rapport session...")
        
        session_duration = datetime.now() - self.start_time
        
        # Statistiques système
        system_stats = {}
        if self.system_history:
            cpu_values = [s.cpu_percent for s in self.system_history]
            mem_values = [s.memory_percent for s in self.system_history]
            
            system_stats = {
                "cpu": {
                    "avg": sum(cpu_values) / len(cpu_values),
                    "min": min(cpu_values),
                    "max": max(cpu_values)
                },
                "memory": {
                    "avg": sum(mem_values) / len(mem_values),
                    "min": min(mem_values),
                    "max": max(mem_values)
                }
            }
        
        # Statistiques services
        service_stats = {}
        if self.service_history:
            for service_name in [s['name'] for s in self.services]:
                response_times = []
                error_count = 0
                
                for check in self.service_history:
                    for service in check:
                        if service.name == service_name:
                            response_times.append(service.response_time_ms)
                            if not service.healthy:
                                error_count += 1
                
                if response_times:
                    service_stats[service_name] = {
                        "avg_response_time": sum(response_times) / len(response_times),
                        "min_response_time": min(response_times),
                        "max_response_time": max(response_times),
                        "error_count": error_count,
                        "availability": ((len(response_times) - error_count) / len(response_times)) * 100
                    }
        
        # Rapport final
        report = {
            "session": {
                "start_time": self.start_time.isoformat(),
                "end_time": datetime.now().isoformat(),
                "duration_minutes": session_duration.total_seconds() / 60,
                "total_checks": self.stats["total_checks"],
                "total_errors": self.stats["total_errors"]
            },
            "system_statistics": system_stats,
            "service_statistics": service_stats,
            "alerts_summary": {
                "total_alerts": len(self.alerts),
                "critical_alerts": len([a for a in self.alerts if a["level"] == "critical"]),
                "warning_alerts": len([a for a in self.alerts if a["level"] == "warning"])
            },
            "all_alerts": self.alerts
        }
        
        # Sauvegarder rapport
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        report_file = Path(f"monitoring_report_{timestamp}.json")
        
        with open(report_file, 'w', encoding='utf-8') as f:
            json.dump(report, f, indent=2, ensure_ascii=False)
        
        logger.info(f"📄 Rapport sauvegardé: {report_file}")
        
        # Afficher résumé
        print("\n" + "=" * 60)
        print("📊 RÉSUMÉ SESSION MONITORING")
        print("=" * 60)
        print(f"⏱️  Durée: {str(session_duration).split('.')[0]}")
        print(f"🔄 Vérifications: {self.stats['total_checks']}")
        print(f"❌ Erreurs totales: {self.stats['total_errors']}")
        print(f"🚨 Alertes: {len(self.alerts)} (dont {len([a for a in self.alerts if a['level'] == 'critical'])} critiques)")
        
        if system_stats:
            print(f"🖥️  CPU moyen: {system_stats['cpu']['avg']:.1f}%")
            print(f"💾 RAM moyenne: {system_stats['memory']['avg']:.1f}%")
        
        for service_name, stats in service_stats.items():
            print(f"🚀 {service_name}: {stats['availability']:.1f}% disponibilité")
        
        print("=" * 60)

async def main():
    """Fonction principale"""
    print("📊 MONITORING TEMPS RÉEL OASIS 2026")
    print("=" * 50)
    
    # Paramètres
    check_interval = 30  # secondes
    if len(sys.argv) > 1:
        try:
            check_interval = int(sys.argv[1])
        except ValueError:
            print("❌ Intervalle invalide, utilisation de 30s par défaut")
    
    print(f"⏱️  Intervalle de vérification: {check_interval}s")
    print("🎯 URL cible: http://localhost:8085")
    print("=" * 50)
    
    # Vérifier service disponible
    try:
        async with aiohttp.ClientSession() as session:
            async with session.get("http://localhost:8085/health", timeout=5) as response:
                if response.status != 200:
                    print("❌ Service Oasis non accessible")
                    return False
    except Exception:
        print("❌ Service Oasis non accessible")
        print("   Lancez d'abord: python ai_service/app_stable_2026.py")
        return False
    
    # Démarrer monitoring
    monitor = OasisMonitorRealtime(check_interval)
    
    try:
        await monitor.monitoring_loop()
    finally:
        await monitor.generate_report()
    
    return True

if __name__ == "__main__":
    try:
        success = asyncio.run(main())
        exit_code = 0 if success else 1
        sys.exit(exit_code)
    except KeyboardInterrupt:
        print("\n👋 Monitoring arrêté")
        sys.exit(0)