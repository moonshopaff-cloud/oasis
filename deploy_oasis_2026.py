#!/usr/bin/env python3
"""
DÉPLOIEMENT AUTOMATISÉ OASIS 2026
=================================
Script complet de déploiement production
- Build automatique
- Tests de validation
- Déploiement local/cloud
- Monitoring post-déploiement
"""

import os
import sys
import subprocess
import asyncio
import json
import shutil
import time
from pathlib import Path
from datetime import datetime
from typing import Dict, List, Any, Optional
import logging

# Configuration logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('deploy_oasis_2026.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger("deploy_oasis")

class OasisDeployer:
    """Déployeur automatisé Oasis 2026"""
    
    def __init__(self, deployment_type: str = "local"):
        self.deployment_type = deployment_type  # local, docker, cloud
        self.project_root = Path(".").resolve()
        self.deploy_dir = self.project_root / "deployment"
        self.backup_dir = self.project_root / "backup"
        
        # Configuration déploiement
        self.config = {
            "name": "OASIS 2026 Futuriste Souverain",
            "version": "2.0.0",
            "environment": "production",
            "services": [
                {"name": "memory_engine", "port": 8081, "required": True},
                {"name": "event_bus", "port": 8082, "required": True},
                {"name": "autopilot_v2", "port": 8083, "required": True},
                {"name": "ai_service", "port": 8085, "required": True}
            ],
            "health_check": {
                "timeout": 60,
                "retry_count": 5,
                "retry_delay": 10
            },
            "backup": {
                "enabled": True,
                "retain_days": 30
            }
        }
        
        self.deployment_id = datetime.now().strftime("%Y%m%d_%H%M%S")
        logger.info(f"🚀 Déployeur Oasis 2026 initialisé - Type: {deployment_type}")
    
    def create_backup(self) -> bool:
        """Créer sauvegarde avant déploiement"""
        logger.info("💾 Création sauvegarde...")
        
        try:
            # Créer répertoire backup
            backup_path = self.backup_dir / f"backup_{self.deployment_id}"
            backup_path.mkdir(parents=True, exist_ok=True)
            
            # Fichiers à sauvegarder
            backup_items = [
                "ai_service",
                "services", 
                "supabase/migrations",
                "modules_oasis_2026.json",
                "docker-compose.yml"
            ]
            
            # Données à sauvegarder
            data_items = [
                "data/memory.db",
                "logs",
                "config"
            ]
            
            # Sauvegarder code
            for item in backup_items:
                item_path = self.project_root / item
                if item_path.exists():
                    if item_path.is_dir():
                        shutil.copytree(
                            item_path, 
                            backup_path / item,
                            dirs_exist_ok=True
                        )
                    else:
                        shutil.copy2(item_path, backup_path / item)
            
            # Sauvegarder données
            for item in data_items:
                item_path = self.project_root / item
                if item_path.exists():
                    if item_path.is_dir():
                        shutil.copytree(
                            item_path,
                            backup_path / item,
                            dirs_exist_ok=True
                        )
                    else:
                        backup_path.parent.mkdir(exist_ok=True)
                        shutil.copy2(item_path, backup_path / item)
            
            # Métadonnées backup
            backup_info = {
                "deployment_id": self.deployment_id,
                "created": datetime.now().isoformat(),
                "type": self.deployment_type,
                "version": self.config["version"],
                "size_mb": self.calculate_dir_size(backup_path)
            }
            
            with open(backup_path / "backup_info.json", 'w') as f:
                json.dump(backup_info, f, indent=2)
            
            logger.info(f"✅ Sauvegarde créée: {backup_path.name} ({backup_info['size_mb']} MB)")
            return True
            
        except Exception as e:
            logger.error(f"❌ Erreur sauvegarde: {e}")
            return False
    
    def calculate_dir_size(self, path: Path) -> float:
        """Calculer taille répertoire en MB"""
        total_size = 0
        try:
            for file_path in path.rglob("*"):
                if file_path.is_file():
                    total_size += file_path.stat().st_size
        except Exception:
            pass
        return round(total_size / 1024 / 1024, 2)
    
    def stop_existing_services(self) -> bool:
        """Arrêter services existants"""
        logger.info("🛑 Arrêt services existants...")
        
        try:
            # Ports à vérifier
            ports_to_check = [8081, 8082, 8083, 8085]
            
            for port in ports_to_check:
                try:
                    if os.name == 'nt':  # Windows
                        # Trouver processus utilisant le port
                        result = subprocess.run([
                            "netstat", "-ano", "|", "findstr", f":{port}"
                        ], shell=True, capture_output=True, text=True)
                        
                        if result.stdout:
                            # Extraire PID et tuer processus
                            lines = result.stdout.strip().split('\n')
                            for line in lines:
                                if f":{port}" in line and "LISTENING" in line:
                                    parts = line.split()
                                    if parts:
                                        pid = parts[-1]
                                        subprocess.run([
                                            "taskkill", "/F", "/PID", pid
                                        ], capture_output=True)
                    else:  # Linux/Mac
                        subprocess.run([
                            "pkill", "-f", f":{port}"
                        ], capture_output=True)
                        
                except Exception:
                    continue
            
            # Attendre arrêt
            time.sleep(3)
            logger.info("✅ Services arrêtés")
            return True
            
        except Exception as e:
            logger.error(f"❌ Erreur arrêt services: {e}")
            return False
    
    def build_application(self) -> bool:
        """Builder application"""
        logger.info("🏗️ Build application...")
        
        try:
            # Lancer build script
            build_script = self.project_root / "build_oasis_2026.py"
            
            if not build_script.exists():
                logger.error("❌ Script build introuvable")
                return False
            
            result = subprocess.run([
                sys.executable, str(build_script)
            ], capture_output=True, text=True)
            
            if result.returncode == 0:
                logger.info("✅ Build réussi")
                return True
            else:
                logger.error(f"❌ Erreur build: {result.stderr}")
                return False
                
        except Exception as e:
            logger.error(f"❌ Erreur build: {e}")
            return False
    
    def deploy_local(self) -> bool:
        """Déploiement local"""
        logger.info("📦 Déploiement local...")
        
        try:
            # Copier build vers déploiement
            build_dir = self.project_root / "build"
            if not build_dir.exists():
                logger.error("❌ Répertoire build introuvable")
                return False
            
            # Créer répertoire déploiement
            deploy_path = self.deploy_dir / f"oasis_{self.deployment_id}"
            deploy_path.mkdir(parents=True, exist_ok=True)
            
            # Copier build
            shutil.copytree(build_dir, deploy_path / "app", dirs_exist_ok=True)
            
            # Créer lien symbolique vers déploiement actuel
            current_link = self.deploy_dir / "current"
            if current_link.exists():
                current_link.unlink()
            
            if os.name != 'nt':  # Linux/Mac
                current_link.symlink_to(deploy_path)
            else:  # Windows - copier au lieu de lien symbolique
                if (self.deploy_dir / "current").exists():
                    shutil.rmtree(self.deploy_dir / "current")
                shutil.copytree(deploy_path, self.deploy_dir / "current")
            
            logger.info("✅ Déploiement local réussi")
            return True
            
        except Exception as e:
            logger.error(f"❌ Erreur déploiement local: {e}")
            return False
    
    def deploy_docker(self) -> bool:
        """Déploiement Docker"""
        logger.info("🐳 Déploiement Docker...")
        
        try:
            # Vérifier Docker disponible
            result = subprocess.run(["docker", "--version"], capture_output=True)
            if result.returncode != 0:
                logger.error("❌ Docker non disponible")
                return False
            
            # Build image Docker
            dockerfile_path = self.project_root / "build" / "Dockerfile"
            if not dockerfile_path.exists():
                logger.error("❌ Dockerfile introuvable")
                return False
            
            # Construire image
            subprocess.run([
                "docker", "build", 
                "-t", f"oasis-2026:{self.config['version']}", 
                "-f", str(dockerfile_path),
                str(self.project_root / "build")
            ], check=True)
            
            # Arrêter conteneur existant
            subprocess.run([
                "docker", "stop", "oasis-2026"
            ], capture_output=True)
            
            subprocess.run([
                "docker", "rm", "oasis-2026"
            ], capture_output=True)
            
            # Lancer nouveau conteneur
            subprocess.run([
                "docker", "run", "-d",
                "--name", "oasis-2026",
                "-p", "8085:8085",
                "-v", f"{self.project_root}/data:/app/data",
                "-v", f"{self.project_root}/logs:/app/logs",
                f"oasis-2026:{self.config['version']}"
            ], check=True)
            
            logger.info("✅ Déploiement Docker réussi")
            return True
            
        except Exception as e:
            logger.error(f"❌ Erreur déploiement Docker: {e}")
            return False
    
    def start_services(self) -> bool:
        """Démarrer services"""
        logger.info("🚀 Démarrage services...")
        
        try:
            if self.deployment_type == "docker":
                # Services gérés par Docker
                return True
            
            # Déploiement local - démarrer services individuellement
            deploy_path = self.deploy_dir / "current" / "app"
            
            if not deploy_path.exists():
                logger.error("❌ Application déployée introuvable")
                return False
            
            # Changer vers répertoire déploiement
            os.chdir(deploy_path)
            
            # Démarrer services en arrière-plan
            services_started = []
            
            try:
                # Memory Engine
                subprocess.Popen([
                    sys.executable, "-m", "services.memory_engine_2026"
                ], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                services_started.append("memory_engine")
                time.sleep(2)
                
                # Event Bus
                subprocess.Popen([
                    sys.executable, "-m", "services.event_bus_2026"
                ], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                services_started.append("event_bus")
                time.sleep(2)
                
                # Autopilot V2
                subprocess.Popen([
                    sys.executable, "-m", "services.autopilot_v2_2026"
                ], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                services_started.append("autopilot_v2")
                time.sleep(2)
                
                # AI Service (principal)
                os.chdir(deploy_path / "src" / "ai_service")
                subprocess.Popen([
                    sys.executable, "app_stable_2026.py"
                ], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                services_started.append("ai_service")
                
                logger.info(f"✅ Services démarrés: {', '.join(services_started)}")
                return True
                
            except Exception as e:
                logger.error(f"❌ Erreur démarrage services: {e}")
                return False
            
        except Exception as e:
            logger.error(f"❌ Erreur démarrage: {e}")
            return False
    
    async def health_check(self) -> bool:
        """Vérification santé services"""
        logger.info("🏥 Vérification santé services...")
        
        try:
            import aiohttp
            
            # Endpoints à vérifier
            endpoints = [
                "http://localhost:8085/health",
                "http://localhost:8085/api/memory/status",
                "http://localhost:8085/api/autopilot/status",
                "http://localhost:8085/api/event_bus/status"
            ]
            
            # Attendre démarrage
            for attempt in range(self.config["health_check"]["retry_count"]):
                logger.info(f"🔍 Tentative {attempt + 1}/{self.config['health_check']['retry_count']}")
                
                all_healthy = True
                
                async with aiohttp.ClientSession() as session:
                    for endpoint in endpoints:
                        try:
                            async with session.get(
                                endpoint, 
                                timeout=self.config["health_check"]["timeout"]
                            ) as response:
                                
                                if response.status != 200:
                                    all_healthy = False
                                    logger.warning(f"⚠️ {endpoint} -> {response.status}")
                                else:
                                    logger.debug(f"✅ {endpoint} -> OK")
                                    
                        except Exception as e:
                            all_healthy = False
                            logger.warning(f"⚠️ {endpoint} -> Erreur: {e}")
                
                if all_healthy:
                    logger.info("✅ Tous les services sont sains")
                    return True
                
                if attempt < self.config["health_check"]["retry_count"] - 1:
                    logger.info(f"⏳ Attente {self.config['health_check']['retry_delay']}s...")
                    await asyncio.sleep(self.config["health_check"]["retry_delay"])
            
            logger.error("❌ Services non sains après toutes les tentatives")
            return False
            
        except Exception as e:
            logger.error(f"❌ Erreur health check: {e}")
            return False
    
    async def run_production_tests(self) -> bool:
        """Exécuter tests production"""
        logger.info("🧪 Tests production...")
        
        try:
            # Lancer script de test
            test_script = self.project_root / "test_production_2026.py"
            
            if not test_script.exists():
                logger.warning("⚠️ Script test production introuvable")
                return True  # Continuer sans tests
            
            # Exécuter tests
            result = await asyncio.create_subprocess_exec(
                sys.executable, str(test_script),
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.PIPE
            )
            
            stdout, stderr = await result.communicate()
            
            if result.returncode == 0:
                logger.info("✅ Tests production passés")
                return True
            else:
                logger.error(f"❌ Tests production échoués: {stderr.decode()}")
                return False
                
        except Exception as e:
            logger.error(f"❌ Erreur tests production: {e}")
            return False
    
    def generate_deployment_report(self, success: bool, steps_completed: List[str]) -> Dict[str, Any]:
        """Générer rapport de déploiement"""
        
        report = {
            "deployment": {
                "id": self.deployment_id,
                "type": self.deployment_type,
                "version": self.config["version"],
                "environment": self.config["environment"],
                "timestamp": datetime.now().isoformat(),
                "success": success
            },
            "steps": {
                "completed": steps_completed,
                "total": 8  # Nombre total d'étapes
            },
            "services": self.config["services"],
            "deployment_path": str(self.deploy_dir),
            "backup_created": True,
            "logs": {
                "deployment": f"deploy_oasis_2026.log",
                "application": "logs/oasis.log"
            }
        }
        
        # Sauvegarder rapport
        report_file = self.deploy_dir / f"deployment_report_{self.deployment_id}.json"
        with open(report_file, 'w', encoding='utf-8') as f:
            json.dump(report, f, indent=2, ensure_ascii=False)
        
        return report
    
    async def deploy_complete(self) -> bool:
        """Déploiement complet"""
        logger.info("🚀 DÉBUT DÉPLOIEMENT OASIS 2026")
        print("=" * 60)
        
        steps_completed = []
        
        try:
            # Étapes de déploiement
            deployment_steps = [
                ("Création sauvegarde", self.create_backup),
                ("Arrêt services existants", self.stop_existing_services),
                ("Build application", self.build_application),
                ("Déploiement", self.deploy_local if self.deployment_type == "local" else self.deploy_docker),
                ("Démarrage services", self.start_services),
                ("Vérification santé", self.health_check),
                ("Tests production", self.run_production_tests),
            ]
            
            # Exécuter étapes
            for step_name, step_func in deployment_steps:
                logger.info(f"📋 {step_name}...")
                
                if asyncio.iscoroutinefunction(step_func):
                    result = await step_func()
                else:
                    result = step_func()
                
                if result:
                    steps_completed.append(step_name)
                    logger.info(f"✅ {step_name} réussi")
                else:
                    logger.error(f"❌ Échec: {step_name}")
                    break
            
            # Vérifier succès complet
            success = len(steps_completed) == len(deployment_steps)
            
            # Générer rapport
            report = self.generate_deployment_report(success, steps_completed)
            
            # Affichage final
            print("=" * 60)
            print("📊 RAPPORT DÉPLOIEMENT OASIS 2026")
            print("=" * 60)
            print(f"🆔 ID Déploiement: {self.deployment_id}")
            print(f"📦 Type: {self.deployment_type}")
            print(f"✅ Étapes réussies: {len(steps_completed)}/{len(deployment_steps)}")
            print(f"📁 Emplacement: {self.deploy_dir}")
            print("=" * 60)
            
            if success:
                print("🎉 DÉPLOIEMENT OASIS 2026 RÉUSSI!")
                print("🌐 Interface: http://localhost:8085")
                print("📚 Documentation: http://localhost:8085/docs")
                print("🏥 Santé: http://localhost:8085/health")
            else:
                print("⚠️ DÉPLOIEMENT INCOMPLET")
                print("📋 Vérifiez les logs pour plus de détails")
            
            print("=" * 60)
            
            return success
            
        except Exception as e:
            logger.error(f"💥 Erreur déploiement: {e}")
            self.generate_deployment_report(False, steps_completed)
            return False

async def main():
    """Fonction principale"""
    print("🚀 DÉPLOIEMENT AUTOMATISÉ OASIS 2026")
    print("=" * 50)
    
    # Type de déploiement
    deployment_type = "local"
    if len(sys.argv) > 1:
        deployment_type = sys.argv[1]
    
    if deployment_type not in ["local", "docker"]:
        print("❌ Type déploiement invalide. Utiliser: local ou docker")
        return False
    
    print(f"📦 Type de déploiement: {deployment_type}")
    print("=" * 50)
    
    # Exécuter déploiement
    deployer = OasisDeployer(deployment_type)
    success = await deployer.deploy_complete()
    
    return success

if __name__ == "__main__":
    success = asyncio.run(main())
    exit_code = 0 if success else 1
    sys.exit(exit_code)