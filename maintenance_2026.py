#!/usr/bin/env python3
"""
MAINTENANCE AUTOMATISÉE OASIS 2026
==================================
Maintenance préventive et curative automatisée
- Nettoyage logs et fichiers temporaires
- Optimisation base de données Memory Engine
- Vérification intégrité système
- Redémarrage services si nécessaire
- Backup automatique
- Mise à jour statistiques
"""

import os
import sys
import shutil
import sqlite3
import asyncio
import aiohttp
import psutil
import json
import time
import zipfile
from pathlib import Path
from datetime import datetime, timedelta
from typing import Dict, List, Any, Optional
import logging

# Configuration logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('maintenance_2026.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger("maintenance")

class OasisMaintenance:
    """Système de maintenance automatisée Oasis 2026"""
    
    def __init__(self, project_root: str = "."):
        self.project_root = Path(project_root).resolve()
        self.maintenance_id = datetime.now().strftime("%Y%m%d_%H%M%S")
        
        # Configuration maintenance
        self.config = {
            "cleanup": {
                "log_retention_days": 30,
                "temp_file_retention_days": 7,
                "backup_retention_days": 90,
                "max_log_size_mb": 50
            },
            "database": {
                "vacuum_threshold_mb": 100,
                "analyze_interval_hours": 24,
                "backup_before_optimize": True
            },
            "services": {
                "restart_if_memory_mb": 512,
                "restart_if_cpu_percent": 90,
                "health_check_timeout": 30
            },
            "backup": {
                "auto_backup": True,
                "compress": True,
                "encryption": False
            }
        }
        
        # Statistiques maintenance
        self.stats = {
            "start_time": datetime.now().isoformat(),
            "tasks_completed": [],
            "tasks_failed": [],
            "files_cleaned": 0,
            "space_freed_mb": 0,
            "services_restarted": [],
            "errors": []
        }
        
        logger.info(f"🔧 Maintenance Oasis 2026 initialisée - ID: {self.maintenance_id}")
    
    def calculate_file_size(self, file_path: Path) -> float:
        """Calculer taille fichier en MB"""
        try:
            return file_path.stat().st_size / 1024 / 1024
        except:
            return 0
    
    def calculate_dir_size(self, dir_path: Path) -> float:
        """Calculer taille répertoire en MB"""
        total_size = 0
        try:
            for file_path in dir_path.rglob("*"):
                if file_path.is_file():
                    total_size += file_path.stat().st_size
        except:
            pass
        return total_size / 1024 / 1024
    
    def cleanup_logs(self) -> Dict[str, Any]:
        """Nettoyer logs anciens"""
        logger.info("🧹 Nettoyage logs...")
        
        result = {
            "task": "cleanup_logs",
            "files_removed": 0,
            "space_freed_mb": 0,
            "errors": []
        }
        
        try:
            # Répertoires de logs
            log_dirs = [
                self.project_root / "logs",
                self.project_root / "ai_service" / "logs",
                self.project_root
            ]
            
            retention_date = datetime.now() - timedelta(days=self.config["cleanup"]["log_retention_days"])
            max_size_bytes = self.config["cleanup"]["max_log_size_mb"] * 1024 * 1024
            
            for log_dir in log_dirs:
                if not log_dir.exists():
                    continue
                
                # Patterns de fichiers logs
                log_patterns = ["*.log", "*.log.*", "test_*.json", "*_report_*.json"]
                
                for pattern in log_patterns:
                    for log_file in log_dir.glob(pattern):
                        try:
                            file_stat = log_file.stat()
                            file_date = datetime.fromtimestamp(file_stat.st_mtime)
                            file_size_mb = file_stat.st_size / 1024 / 1024
                            
                            # Supprimer si trop ancien OU trop gros
                            should_remove = (
                                file_date < retention_date or
                                file_stat.st_size > max_size_bytes
                            )
                            
                            if should_remove:
                                result["space_freed_mb"] += file_size_mb
                                log_file.unlink()
                                result["files_removed"] += 1
                                logger.debug(f"Supprimé: {log_file.name} ({file_size_mb:.1f}MB)")
                                
                        except Exception as e:
                            result["errors"].append(f"Erreur suppression {log_file}: {e}")
            
            logger.info(f"✅ Logs nettoyés: {result['files_removed']} fichiers, {result['space_freed_mb']:.1f}MB libérés")
            
        except Exception as e:
            result["errors"].append(f"Erreur générale nettoyage logs: {e}")
            logger.error(f"❌ Erreur nettoyage logs: {e}")
        
        return result
    
    def cleanup_temp_files(self) -> Dict[str, Any]:
        """Nettoyer fichiers temporaires"""
        logger.info("🧹 Nettoyage fichiers temporaires...")
        
        result = {
            "task": "cleanup_temp_files",
            "files_removed": 0,
            "space_freed_mb": 0,
            "errors": []
        }
        
        try:
            # Répertoires temporaires
            temp_dirs = [
                self.project_root / "temp",
                self.project_root / "__pycache__",
                self.project_root / ".pytest_cache",
                self.project_root / "ai_service" / "__pycache__",
                self.project_root / "services" / "__pycache__"
            ]
            
            # Patterns fichiers temporaires
            temp_patterns = [
                "*.tmp", "*.temp", "*.cache", "*.pyc", "*.pyo",
                ".DS_Store", "Thumbs.db", "*.swp", "*.swo"
            ]
            
            retention_date = datetime.now() - timedelta(days=self.config["cleanup"]["temp_file_retention_days"])
            
            # Nettoyer répertoires temporaires
            for temp_dir in temp_dirs:
                if temp_dir.exists():
                    try:
                        size_before = self.calculate_dir_size(temp_dir)
                        shutil.rmtree(temp_dir)
                        result["space_freed_mb"] += size_before
                        result["files_removed"] += 1
                        logger.debug(f"Répertoire supprimé: {temp_dir.name}")
                    except Exception as e:
                        result["errors"].append(f"Erreur suppression {temp_dir}: {e}")
            
            # Nettoyer fichiers temporaires
            for pattern in temp_patterns:
                for temp_file in self.project_root.rglob(pattern):
                    try:
                        if temp_file.is_file():
                            file_stat = temp_file.stat()
                            file_date = datetime.fromtimestamp(file_stat.st_mtime)
                            
                            if file_date < retention_date:
                                file_size_mb = file_stat.st_size / 1024 / 1024
                                result["space_freed_mb"] += file_size_mb
                                temp_file.unlink()
                                result["files_removed"] += 1
                                
                    except Exception as e:
                        result["errors"].append(f"Erreur suppression {temp_file}: {e}")
            
            logger.info(f"✅ Fichiers temporaires nettoyés: {result['files_removed']} éléments, {result['space_freed_mb']:.1f}MB libérés")
            
        except Exception as e:
            result["errors"].append(f"Erreur générale nettoyage temp: {e}")
            logger.error(f"❌ Erreur nettoyage temporaires: {e}")
        
        return result
    
    def optimize_memory_database(self) -> Dict[str, Any]:
        """Optimiser base de données Memory Engine"""
        logger.info("🗃️ Optimisation base de données...")
        
        result = {
            "task": "optimize_database",
            "database_found": False,
            "size_before_mb": 0,
            "size_after_mb": 0,
            "space_saved_mb": 0,
            "operations": [],
            "errors": []
        }
        
        try:
            # Localiser base de données
            db_paths = [
                self.project_root / "data" / "memory.db",
                self.project_root / "memory.db",
                self.project_root / "ai_service" / "data" / "memory.db"
            ]
            
            db_path = None
            for path in db_paths:
                if path.exists():
                    db_path = path
                    break
            
            if not db_path:
                result["errors"].append("Base de données Memory Engine introuvable")
                return result
            
            result["database_found"] = True
            result["size_before_mb"] = self.calculate_file_size(db_path)
            
            # Backup si configuré
            if self.config["database"]["backup_before_optimize"]:
                backup_path = db_path.parent / f"memory_backup_{self.maintenance_id}.db"
                shutil.copy2(db_path, backup_path)
                result["operations"].append(f"Backup créé: {backup_path.name}")
            
            # Connexion à la base
            conn = sqlite3.connect(str(db_path))
            cursor = conn.cursor()
            
            # Analyser tables
            cursor.execute("SELECT name FROM sqlite_master WHERE type='table'")
            tables = [row[0] for row in cursor.fetchall()]
            result["operations"].append(f"Tables trouvées: {', '.join(tables)}")
            
            # VACUUM si la base est assez grosse
            if result["size_before_mb"] > self.config["database"]["vacuum_threshold_mb"]:
                logger.info("Exécution VACUUM...")
                cursor.execute("VACUUM")
                result["operations"].append("VACUUM exécuté")
            
            # ANALYZE pour optimiser les requêtes
            logger.info("Exécution ANALYZE...")
            cursor.execute("ANALYZE")
            result["operations"].append("ANALYZE exécuté")
            
            # Statistiques supplémentaires
            for table in tables:
                try:
                    cursor.execute(f"SELECT COUNT(*) FROM {table}")
                    count = cursor.fetchone()[0]
                    result["operations"].append(f"Table {table}: {count} enregistrements")
                except Exception as e:
                    result["errors"].append(f"Erreur statistiques {table}: {e}")
            
            # Nettoyage anciens enregistrements (si applicable)
            if "memories" in tables:
                try:
                    # Supprimer memories > 90 jours
                    cutoff_date = (datetime.now() - timedelta(days=90)).isoformat()
                    cursor.execute("DELETE FROM memories WHERE created_at < ?", (cutoff_date,))
                    deleted = cursor.rowcount
                    if deleted > 0:
                        result["operations"].append(f"Anciens enregistrements supprimés: {deleted}")
                except Exception as e:
                    result["errors"].append(f"Erreur nettoyage anciens enregistrements: {e}")
            
            conn.commit()
            conn.close()
            
            # Taille après optimisation
            result["size_after_mb"] = self.calculate_file_size(db_path)
            result["space_saved_mb"] = result["size_before_mb"] - result["size_after_mb"]
            
            logger.info(f"✅ Base optimisée: {result['size_before_mb']:.1f}MB -> {result['size_after_mb']:.1f}MB (économie: {result['space_saved_mb']:.1f}MB)")
            
        except Exception as e:
            result["errors"].append(f"Erreur optimisation base: {e}")
            logger.error(f"❌ Erreur optimisation base: {e}")
        
        return result
    
    async def check_services_health(self) -> Dict[str, Any]:
        """Vérifier santé des services"""
        logger.info("🏥 Vérification santé services...")
        
        result = {
            "task": "check_services_health",
            "services_checked": 0,
            "services_healthy": 0,
            "services_unhealthy": 0,
            "service_details": [],
            "restart_needed": [],
            "errors": []
        }
        
        try:
            services = [
                {"name": "AI Service", "url": "http://localhost:8085/health"},
                {"name": "Memory Engine", "url": "http://localhost:8085/api/memory/status"},
                {"name": "Autopilot V2", "url": "http://localhost:8085/api/autopilot/status"},
                {"name": "Event Bus", "url": "http://localhost:8085/api/event_bus/status"}
            ]
            
            async with aiohttp.ClientSession() as session:
                for service in services:
                    service_result = {
                        "name": service["name"],
                        "healthy": False,
                        "response_time_ms": 0,
                        "error": None
                    }
                    
                    try:
                        start_time = time.time()
                        
                        async with session.get(
                            service["url"],
                            timeout=self.config["services"]["health_check_timeout"]
                        ) as response:
                            
                            service_result["response_time_ms"] = (time.time() - start_time) * 1000
                            service_result["healthy"] = response.status == 200
                            
                            if response.status == 200:
                                result["services_healthy"] += 1
                            else:
                                result["services_unhealthy"] += 1
                                service_result["error"] = f"HTTP {response.status}"
                                
                    except Exception as e:
                        result["services_unhealthy"] += 1
                        service_result["error"] = str(e)
                    
                    result["service_details"].append(service_result)
                    result["services_checked"] += 1
            
            # Vérifier utilisation ressources pour redémarrage
            try:
                memory_usage = psutil.virtual_memory()
                cpu_percent = psutil.cpu_percent(interval=1)
                
                memory_mb = memory_usage.used / 1024 / 1024
                
                if (memory_mb > self.config["services"]["restart_if_memory_mb"] or
                    cpu_percent > self.config["services"]["restart_if_cpu_percent"]):
                    
                    result["restart_needed"].append({
                        "reason": "high_resource_usage",
                        "memory_mb": memory_mb,
                        "cpu_percent": cpu_percent
                    })
                    
            except Exception as e:
                result["errors"].append(f"Erreur vérification ressources: {e}")
            
            logger.info(f"✅ Santé services: {result['services_healthy']}/{result['services_checked']} services sains")
            
        except Exception as e:
            result["errors"].append(f"Erreur vérification services: {e}")
            logger.error(f"❌ Erreur vérification services: {e}")
        
        return result
    
    def create_backup(self) -> Dict[str, Any]:
        """Créer backup automatique"""
        logger.info("💾 Création backup automatique...")
        
        result = {
            "task": "create_backup",
            "backup_created": False,
            "backup_path": None,
            "backup_size_mb": 0,
            "files_included": 0,
            "errors": []
        }
        
        try:
            if not self.config["backup"]["auto_backup"]:
                result["errors"].append("Backup automatique désactivé")
                return result
            
            # Répertoire backup
            backup_dir = self.project_root / "backups"
            backup_dir.mkdir(exist_ok=True)
            
            # Nom backup
            backup_name = f"oasis_maintenance_backup_{self.maintenance_id}"
            
            if self.config["backup"]["compress"]:
                backup_path = backup_dir / f"{backup_name}.zip"
                
                # Créer ZIP
                with zipfile.ZipFile(backup_path, 'w', zipfile.ZIP_DEFLATED) as zipf:
                    # Fichiers à inclure
                    backup_items = [
                        "data/memory.db",
                        "config",
                        "modules_oasis_2026.json",
                        "ai_service/config.yaml"
                    ]
                    
                    for item in backup_items:
                        item_path = self.project_root / item
                        if item_path.exists():
                            if item_path.is_file():
                                zipf.write(item_path, item)
                                result["files_included"] += 1
                            else:
                                for file_path in item_path.rglob("*"):
                                    if file_path.is_file():
                                        rel_path = file_path.relative_to(self.project_root)
                                        zipf.write(file_path, rel_path)
                                        result["files_included"] += 1
                
            else:
                backup_path = backup_dir / backup_name
                backup_path.mkdir(exist_ok=True)
                
                # Copie simple
                backup_items = ["data", "config", "modules_oasis_2026.json"]
                
                for item in backup_items:
                    item_path = self.project_root / item
                    if item_path.exists():
                        dest_path = backup_path / item
                        if item_path.is_file():
                            shutil.copy2(item_path, dest_path)
                            result["files_included"] += 1
                        else:
                            shutil.copytree(item_path, dest_path, dirs_exist_ok=True)
                            result["files_included"] += len(list(dest_path.rglob("*")))
            
            # Statistiques backup
            if backup_path.exists():
                result["backup_created"] = True
                result["backup_path"] = str(backup_path)
                
                if backup_path.is_file():
                    result["backup_size_mb"] = self.calculate_file_size(backup_path)
                else:
                    result["backup_size_mb"] = self.calculate_dir_size(backup_path)
                
                logger.info(f"✅ Backup créé: {backup_path.name} ({result['backup_size_mb']:.1f}MB, {result['files_included']} fichiers)")
                
                # Nettoyer anciens backups
                self.cleanup_old_backups(backup_dir)
            
        except Exception as e:
            result["errors"].append(f"Erreur création backup: {e}")
            logger.error(f"❌ Erreur backup: {e}")
        
        return result
    
    def cleanup_old_backups(self, backup_dir: Path):
        """Nettoyer anciens backups"""
        try:
            retention_date = datetime.now() - timedelta(days=self.config["cleanup"]["backup_retention_days"])
            
            for backup_file in backup_dir.glob("oasis_*"):
                try:
                    file_stat = backup_file.stat()
                    file_date = datetime.fromtimestamp(file_stat.st_mtime)
                    
                    if file_date < retention_date:
                        if backup_file.is_file():
                            backup_file.unlink()
                        else:
                            shutil.rmtree(backup_file)
                        logger.debug(f"Ancien backup supprimé: {backup_file.name}")
                        
                except Exception as e:
                    logger.error(f"Erreur suppression ancien backup {backup_file}: {e}")
                    
        except Exception as e:
            logger.error(f"Erreur nettoyage anciens backups: {e}")
    
    def update_system_statistics(self) -> Dict[str, Any]:
        """Mettre à jour statistiques système"""
        logger.info("📊 Mise à jour statistiques système...")
        
        result = {
            "task": "update_statistics",
            "stats_updated": False,
            "system_info": {},
            "errors": []
        }
        
        try:
            # Collecter métriques système
            stats = {
                "maintenance": {
                    "last_run": datetime.now().isoformat(),
                    "maintenance_id": self.maintenance_id,
                    "version": "2.0.0"
                },
                "system": {
                    "cpu_count": psutil.cpu_count(),
                    "memory_total_gb": psutil.virtual_memory().total / 1024 / 1024 / 1024,
                    "disk_total_gb": psutil.disk_usage('/').total / 1024 / 1024 / 1024,
                    "platform": sys.platform,
                    "python_version": sys.version
                },
                "project": {
                    "project_size_mb": self.calculate_dir_size(self.project_root),
                    "data_dir_size_mb": self.calculate_dir_size(self.project_root / "data") if (self.project_root / "data").exists() else 0,
                    "logs_dir_size_mb": self.calculate_dir_size(self.project_root / "logs") if (self.project_root / "logs").exists() else 0
                }
            }
            
            # Sauvegarder statistiques
            stats_file = self.project_root / "system_stats.json"
            with open(stats_file, 'w', encoding='utf-8') as f:
                json.dump(stats, f, indent=2, ensure_ascii=False)
            
            result["stats_updated"] = True
            result["system_info"] = stats
            
            logger.info("✅ Statistiques système mises à jour")
            
        except Exception as e:
            result["errors"].append(f"Erreur mise à jour statistiques: {e}")
            logger.error(f"❌ Erreur statistiques: {e}")
        
        return result
    
    async def run_full_maintenance(self) -> Dict[str, Any]:
        """Exécuter maintenance complète"""
        logger.info("🔧 DÉBUT MAINTENANCE COMPLÈTE OASIS 2026")
        print("=" * 60)
        
        # Tâches de maintenance
        maintenance_tasks = [
            ("Nettoyage logs", self.cleanup_logs),
            ("Nettoyage fichiers temporaires", self.cleanup_temp_files),
            ("Optimisation base de données", self.optimize_memory_database),
            ("Vérification santé services", self.check_services_health),
            ("Création backup", self.create_backup),
            ("Mise à jour statistiques", self.update_system_statistics)
        ]
        
        # Résultats
        maintenance_results = []
        
        try:
            for task_name, task_func in maintenance_tasks:
                logger.info(f"📋 {task_name}...")
                
                start_time = time.time()
                
                if asyncio.iscoroutinefunction(task_func):
                    task_result = await task_func()
                else:
                    task_result = task_func()
                
                task_duration = time.time() - start_time
                task_result["duration_seconds"] = task_duration
                
                maintenance_results.append(task_result)
                
                # Mettre à jour statistiques
                if task_result.get("errors"):
                    self.stats["tasks_failed"].append(task_name)
                    self.stats["errors"].extend(task_result["errors"])
                else:
                    self.stats["tasks_completed"].append(task_name)
                
                # Compteurs spéciaux
                if "files_removed" in task_result:
                    self.stats["files_cleaned"] += task_result["files_removed"]
                
                if "space_freed_mb" in task_result:
                    self.stats["space_freed_mb"] += task_result["space_freed_mb"]
                
                if "space_saved_mb" in task_result:
                    self.stats["space_freed_mb"] += task_result["space_saved_mb"]
                
                status = "✅" if not task_result.get("errors") else "⚠️"
                logger.info(f"{status} {task_name} terminé ({task_duration:.1f}s)")
            
            # Finaliser statistiques
            self.stats["end_time"] = datetime.now().isoformat()
            self.stats["total_duration_seconds"] = (
                datetime.fromisoformat(self.stats["end_time"]) - 
                datetime.fromisoformat(self.stats["start_time"])
            ).total_seconds()
            
            # Rapport final
            final_report = {
                "maintenance_id": self.maintenance_id,
                "summary": self.stats,
                "task_results": maintenance_results,
                "recommendations": self.generate_recommendations(maintenance_results)
            }
            
            # Sauvegarder rapport
            report_file = self.project_root / f"maintenance_report_{self.maintenance_id}.json"
            with open(report_file, 'w', encoding='utf-8') as f:
                json.dump(final_report, f, indent=2, ensure_ascii=False)
            
            # Affichage résultats
            self.display_maintenance_summary(final_report)
            
            return final_report
            
        except Exception as e:
            logger.error(f"💥 Erreur maintenance: {e}")
            self.stats["errors"].append(f"Erreur générale: {e}")
            return {"error": str(e), "stats": self.stats}
    
    def generate_recommendations(self, results: List[Dict[str, Any]]) -> List[str]:
        """Générer recommandations basées sur les résultats"""
        recommendations = []
        
        # Analyser résultats pour recommandations
        for result in results:
            task = result.get("task", "")
            
            if task == "check_services_health":
                if result.get("services_unhealthy", 0) > 0:
                    recommendations.append("Services défaillants détectés - redémarrage recommandé")
                
                if result.get("restart_needed"):
                    recommendations.append("Utilisation ressources élevée - redémarrage services recommandé")
            
            elif task == "optimize_database":
                if result.get("size_before_mb", 0) > 200:
                    recommendations.append("Base de données volumineuse - considérer archivage données anciennes")
            
            elif task == "cleanup_logs":
                if result.get("space_freed_mb", 0) > 100:
                    recommendations.append("Accumulation importante de logs - ajuster fréquence maintenance")
        
        # Recommandations générales
        if self.stats["space_freed_mb"] > 500:
            recommendations.append("Espace disque significatif libéré - maintenance efficace")
        
        if len(self.stats["errors"]) > 5:
            recommendations.append("Plusieurs erreurs détectées - vérification manuelle recommandée")
        
        return recommendations or ["Système en bon état - maintenance préventive réussie"]
    
    def display_maintenance_summary(self, report: Dict[str, Any]):
        """Afficher résumé maintenance"""
        print("=" * 60)
        print("📊 RÉSUMÉ MAINTENANCE OASIS 2026")
        print("=" * 60)
        
        stats = report["summary"]
        
        print(f"🆔 ID Maintenance: {self.maintenance_id}")
        print(f"⏱️  Durée: {stats['total_duration_seconds']:.1f}s")
        print(f"✅ Tâches réussies: {len(stats['tasks_completed'])}")
        print(f"❌ Tâches échouées: {len(stats['tasks_failed'])}")
        print(f"🧹 Fichiers nettoyés: {stats['files_cleaned']}")
        print(f"💾 Espace libéré: {stats['space_freed_mb']:.1f}MB")
        
        if stats["errors"]:
            print(f"⚠️  Erreurs: {len(stats['errors'])}")
        
        print()
        print("🎯 RECOMMANDATIONS:")
        for rec in report["recommendations"]:
            print(f"   • {rec}")
        
        print("=" * 60)
        
        if len(stats["tasks_failed"]) == 0:
            print("🎉 MAINTENANCE RÉUSSIE!")
        else:
            print("⚠️ MAINTENANCE AVEC ERREURS")
        
        print("=" * 60)

async def main():
    """Fonction principale"""
    print("🔧 MAINTENANCE AUTOMATISÉE OASIS 2026")
    print("=" * 50)
    
    # Exécuter maintenance
    maintenance = OasisMaintenance()
    report = await maintenance.run_full_maintenance()
    
    # Code de sortie basé sur succès
    success = "error" not in report and len(report.get("summary", {}).get("tasks_failed", [])) == 0
    return success

if __name__ == "__main__":
    try:
        success = asyncio.run(main())
        exit_code = 0 if success else 1
        sys.exit(exit_code)
    except KeyboardInterrupt:
        print("\n👋 Maintenance interrompue")
        sys.exit(1)