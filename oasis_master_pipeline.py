#!/usr/bin/env python3
"""
OASIS 2026 MASTER PRODUCTION PIPELINE
====================================
Pipeline complet de déploiement, validation et surveillance
Orchestrateur maître pour production complète

Étapes:
1. 🏗️ Build automatique complet
2. 🧪 Tests de validation production  
3. 🚀 Déploiement automatisé
4. 🏥 Vérification santé post-déploiement
5. 📊 Monitoring temps réel (optionnel)
6. 🔧 Maintenance préventive (optionnel)
"""

import os
import sys
import asyncio
import subprocess
import time
import json
from datetime import datetime
from pathlib import Path
from typing import Dict, Any, Optional
import logging

# Configuration logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('oasis_master_pipeline.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger("master_pipeline")

class OasisMasterPipeline:
    """Pipeline maître de production Oasis 2026"""
    
    def __init__(self, deployment_type: str = "local", auto_monitor: bool = False, auto_maintenance: bool = False):
        self.deployment_type = deployment_type
        self.auto_monitor = auto_monitor
        self.auto_maintenance = auto_maintenance
        self.project_root = Path(".").resolve()
        self.pipeline_id = datetime.now().strftime("%Y%m%d_%H%M%S")
        
        # Configuration pipeline
        self.config = {
            "pipeline_id": self.pipeline_id,
            "deployment_type": deployment_type,
            "version": "2.0.0",
            "environment": "production",
            "auto_monitor": auto_monitor,
            "auto_maintenance": auto_maintenance,
            "timeouts": {
                "build": 300,      # 5 minutes
                "test": 600,       # 10 minutes  
                "deploy": 300,     # 5 minutes
                "health_check": 120 # 2 minutes
            }
        }
        
        # État pipeline
        self.pipeline_state = {
            "start_time": datetime.now().isoformat(),
            "current_step": None,
            "steps_completed": [],
            "steps_failed": [],
            "total_duration": 0,
            "success": False
        }
        
        # Scripts du pipeline
        self.scripts = {
            "build": "build_oasis_2026.py",
            "test": "test_production_2026.py", 
            "deploy": "deploy_oasis_2026.py",
            "monitor": "monitor_realtime_2026.py",
            "maintenance": "maintenance_2026.py"
        }
        
        logger.info(f"🚀 Pipeline Master Oasis 2026 - ID: {self.pipeline_id}")
        logger.info(f"📦 Type déploiement: {deployment_type}")
        logger.info(f"📊 Monitoring auto: {auto_monitor}")
        logger.info(f"🔧 Maintenance auto: {auto_maintenance}")
    
    def validate_environment(self) -> bool:
        """Valider environnement pour pipeline"""
        logger.info("🔍 Validation environnement pipeline...")
        
        try:
            # Vérifier Python
            python_version = sys.version_info
            if python_version.major < 3 or (python_version.major == 3 and python_version.minor < 8):
                logger.error("❌ Python 3.8+ requis")
                return False
            
            # Vérifier scripts présents
            missing_scripts = []
            for script_name, script_file in self.scripts.items():
                script_path = self.project_root / script_file
                if not script_path.exists():
                    missing_scripts.append(script_file)
            
            if missing_scripts:
                logger.error(f"❌ Scripts manquants: {', '.join(missing_scripts)}")
                return False
            
            # Vérifier répertoires
            required_dirs = ["ai_service", "services"]
            for dir_name in required_dirs:
                if not (self.project_root / dir_name).exists():
                    logger.error(f"❌ Répertoire manquant: {dir_name}")
                    return False
            
            # Vérifier Docker si nécessaire
            if self.deployment_type == "docker":
                try:
                    result = subprocess.run(["docker", "--version"], capture_output=True, timeout=10)
                    if result.returncode != 0:
                        logger.error("❌ Docker non disponible")
                        return False
                except Exception:
                    logger.error("❌ Docker non trouvé")
                    return False
            
            logger.info("✅ Environnement validé")
            return True
            
        except Exception as e:
            logger.error(f"❌ Erreur validation environnement: {e}")
            return False
    
    async def run_script_async(self, script_name: str, args: list = None, timeout: int = 300) -> Dict[str, Any]:
        """Exécuter script de façon asynchrone"""
        script_file = self.scripts[script_name]
        script_path = self.project_root / script_file
        
        if not script_path.exists():
            return {"success": False, "error": f"Script {script_file} introuvable"}
        
        # Préparer commande
        cmd = [sys.executable, str(script_path)]
        if args:
            cmd.extend(args)
        
        try:
            # Exécuter script
            process = await asyncio.create_subprocess_exec(
                *cmd,
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.PIPE,
                cwd=self.project_root
            )
            
            # Attendre avec timeout
            try:
                stdout, stderr = await asyncio.wait_for(
                    process.communicate(), 
                    timeout=timeout
                )
            except asyncio.TimeoutError:
                process.kill()
                return {
                    "success": False,
                    "error": f"Timeout ({timeout}s) atteint pour {script_name}",
                    "timeout": True
                }
            
            # Résultat
            return {
                "success": process.returncode == 0,
                "returncode": process.returncode,
                "stdout": stdout.decode('utf-8', errors='ignore'),
                "stderr": stderr.decode('utf-8', errors='ignore'),
                "timeout": False
            }
            
        except Exception as e:
            return {"success": False, "error": str(e), "timeout": False}
    
    def update_pipeline_state(self, step_name: str, success: bool, details: Dict[str, Any] = None):
        """Mettre à jour état pipeline"""
        self.pipeline_state["current_step"] = step_name
        
        if success:
            self.pipeline_state["steps_completed"].append({
                "step": step_name,
                "timestamp": datetime.now().isoformat(),
                "details": details or {}
            })
        else:
            self.pipeline_state["steps_failed"].append({
                "step": step_name,
                "timestamp": datetime.now().isoformat(),
                "details": details or {}
            })
    
    async def step_build(self) -> bool:
        """Étape 1: Build"""
        logger.info("🏗️ ÉTAPE 1: BUILD APPLICATION")
        print("=" * 50)
        
        result = await self.run_script_async(
            "build", 
            timeout=self.config["timeouts"]["build"]
        )
        
        if result["success"]:
            logger.info("✅ Build réussi")
            self.update_pipeline_state("build", True, {"duration": "build_completed"})
            return True
        else:
            logger.error(f"❌ Build échoué: {result.get('error', 'Erreur inconnue')}")
            if result.get("stderr"):
                logger.error(f"Stderr: {result['stderr']}")
            self.update_pipeline_state("build", False, {"error": result.get("error")})
            return False
    
    async def step_test(self) -> bool:
        """Étape 2: Tests production"""
        logger.info("🧪 ÉTAPE 2: TESTS PRODUCTION")
        print("=" * 50)
        
        # Vérifier si service tourne déjà
        service_running = await self.check_service_running()
        
        if not service_running:
            logger.info("🚀 Démarrage service pour tests...")
            # Démarrer service temporaire pour tests
            await self.start_service_for_tests()
            await asyncio.sleep(10)  # Attendre démarrage
        
        result = await self.run_script_async(
            "test",
            timeout=self.config["timeouts"]["test"]
        )
        
        if result["success"]:
            logger.info("✅ Tests production réussis")
            self.update_pipeline_state("test", True)
            return True
        else:
            logger.error(f"❌ Tests production échoués: {result.get('error', 'Erreur inconnue')}")
            self.update_pipeline_state("test", False, {"error": result.get("error")})
            return False
    
    async def check_service_running(self) -> bool:
        """Vérifier si service Oasis tourne"""
        try:
            import aiohttp
            async with aiohttp.ClientSession() as session:
                async with session.get("http://localhost:8085/health", timeout=5) as response:
                    return response.status == 200
        except Exception:
            return False
    
    async def start_service_for_tests(self):
        """Démarrer service temporaire pour tests"""
        try:
            ai_service_path = self.project_root / "ai_service" / "app_stable_2026.py"
            if ai_service_path.exists():
                # Démarrer en arrière-plan
                subprocess.Popen([
                    sys.executable, str(ai_service_path)
                ], cwd=ai_service_path.parent, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        except Exception as e:
            logger.warning(f"⚠️ Erreur démarrage service temporaire: {e}")
    
    async def step_deploy(self) -> bool:
        """Étape 3: Déploiement"""
        logger.info("🚀 ÉTAPE 3: DÉPLOIEMENT")
        print("=" * 50)
        
        result = await self.run_script_async(
            "deploy",
            args=[self.deployment_type],
            timeout=self.config["timeouts"]["deploy"]
        )
        
        if result["success"]:
            logger.info("✅ Déploiement réussi")
            self.update_pipeline_state("deploy", True)
            return True
        else:
            logger.error(f"❌ Déploiement échoué: {result.get('error', 'Erreur inconnue')}")
            self.update_pipeline_state("deploy", False, {"error": result.get("error")})
            return False
    
    async def step_health_check(self) -> bool:
        """Étape 4: Vérification santé post-déploiement"""
        logger.info("🏥 ÉTAPE 4: VÉRIFICATION SANTÉ")
        print("=" * 50)
        
        # Attendre stabilisation
        logger.info("⏳ Attente stabilisation services (30s)...")
        await asyncio.sleep(30)
        
        # Vérifier santé services
        max_attempts = 5
        for attempt in range(max_attempts):
            logger.info(f"🔍 Tentative {attempt + 1}/{max_attempts}")
            
            healthy = await self.check_all_services_health()
            
            if healthy:
                logger.info("✅ Tous les services sont sains")
                self.update_pipeline_state("health_check", True)
                return True
            
            if attempt < max_attempts - 1:
                logger.info("⏳ Attente 15s avant nouvelle tentative...")
                await asyncio.sleep(15)
        
        logger.error("❌ Services non sains après toutes les tentatives")
        self.update_pipeline_state("health_check", False)
        return False
    
    async def check_all_services_health(self) -> bool:
        """Vérifier santé de tous les services"""
        try:
            import aiohttp
            
            endpoints = [
                "http://localhost:8085/health",
                "http://localhost:8085/api/memory/status",
                "http://localhost:8085/api/autopilot/status",
                "http://localhost:8085/api/event_bus/status"
            ]
            
            async with aiohttp.ClientSession() as session:
                for endpoint in endpoints:
                    try:
                        async with session.get(endpoint, timeout=10) as response:
                            if response.status != 200:
                                logger.warning(f"⚠️ {endpoint} -> {response.status}")
                                return False
                    except Exception as e:
                        logger.warning(f"⚠️ {endpoint} -> Erreur: {e}")
                        return False
            
            return True
            
        except Exception as e:
            logger.error(f"❌ Erreur vérification santé: {e}")
            return False
    
    async def step_monitor(self):
        """Étape 5: Monitoring (optionnel)"""
        if not self.auto_monitor:
            logger.info("📊 Monitoring automatique désactivé")
            return
        
        logger.info("📊 ÉTAPE 5: MONITORING TEMPS RÉEL")
        print("=" * 50)
        logger.info("🎯 Démarrage monitoring en arrière-plan...")
        
        # Démarrer monitoring en arrière-plan
        try:
            subprocess.Popen([
                sys.executable, str(self.project_root / self.scripts["monitor"])
            ], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            
            logger.info("✅ Monitoring démarré")
            self.update_pipeline_state("monitor", True)
            
        except Exception as e:
            logger.error(f"❌ Erreur démarrage monitoring: {e}")
            self.update_pipeline_state("monitor", False, {"error": str(e)})
    
    async def step_maintenance(self):
        """Étape 6: Maintenance (optionnel)"""
        if not self.auto_maintenance:
            logger.info("🔧 Maintenance automatique désactivée")
            return
        
        logger.info("🔧 ÉTAPE 6: MAINTENANCE PRÉVENTIVE")
        print("=" * 50)
        
        result = await self.run_script_async("maintenance", timeout=180)
        
        if result["success"]:
            logger.info("✅ Maintenance réussie")
            self.update_pipeline_state("maintenance", True)
        else:
            logger.error(f"❌ Maintenance échouée: {result.get('error', 'Erreur inconnue')}")
            self.update_pipeline_state("maintenance", False, {"error": result.get("error")})
    
    def generate_pipeline_report(self) -> Dict[str, Any]:
        """Générer rapport final du pipeline"""
        end_time = datetime.now()
        start_time = datetime.fromisoformat(self.pipeline_state["start_time"])
        total_duration = (end_time - start_time).total_seconds()
        
        self.pipeline_state["end_time"] = end_time.isoformat()
        self.pipeline_state["total_duration"] = total_duration
        
        # Déterminer succès global
        critical_steps = ["build", "test", "deploy", "health_check"]
        completed_critical = [step["step"] for step in self.pipeline_state["steps_completed"]]
        critical_success = all(step in completed_critical for step in critical_steps)
        
        self.pipeline_state["success"] = critical_success
        
        # Rapport complet
        report = {
            "pipeline": {
                "id": self.pipeline_id,
                "version": self.config["version"],
                "deployment_type": self.deployment_type,
                "timestamp": end_time.isoformat(),
                "duration_minutes": total_duration / 60,
                "success": critical_success
            },
            "configuration": self.config,
            "state": self.pipeline_state,
            "urls": {
                "application": "http://localhost:8085",
                "documentation": "http://localhost:8085/docs",
                "health": "http://localhost:8085/health",
                "monitoring": "http://localhost:8085/monitor"
            },
            "next_steps": self.generate_next_steps()
        }
        
        # Sauvegarder rapport
        report_file = self.project_root / f"pipeline_report_{self.pipeline_id}.json"
        with open(report_file, 'w', encoding='utf-8') as f:
            json.dump(report, f, indent=2, ensure_ascii=False)
        
        return report
    
    def generate_next_steps(self) -> list:
        """Générer étapes suivantes recommandées"""
        next_steps = []
        
        if self.pipeline_state["success"]:
            next_steps.extend([
                "✅ Système déployé avec succès",
                "🌐 Accédez à l'interface: http://localhost:8085",
                "📚 Consultez la documentation: http://localhost:8085/docs",
                "🏥 Surveillez la santé: http://localhost:8085/health"
            ])
            
            if not self.auto_monitor:
                next_steps.append("📊 Considérez activer le monitoring: python monitor_realtime_2026.py")
            
            if not self.auto_maintenance:
                next_steps.append("🔧 Planifiez la maintenance: python maintenance_2026.py")
        else:
            next_steps.extend([
                "❌ Déploiement incomplet - vérifiez les logs",
                "🔍 Consultez les erreurs dans le rapport détaillé",
                "🔧 Corrigez les problèmes et relancez le pipeline"
            ])
        
        return next_steps
    
    def display_final_summary(self, report: Dict[str, Any]):
        """Afficher résumé final"""
        print("\n" + "=" * 80)
        print("🚀 OASIS 2026 - RÉSUMÉ PIPELINE PRODUCTION")
        print("=" * 80)
        
        pipeline_info = report["pipeline"]
        state = report["state"]
        
        print(f"🆔 Pipeline ID: {pipeline_info['id']}")
        print(f"📦 Type déploiement: {pipeline_info['deployment_type']}")
        print(f"⏱️  Durée totale: {pipeline_info['duration_minutes']:.1f} minutes")
        print(f"✅ Étapes réussies: {len(state['steps_completed'])}")
        print(f"❌ Étapes échouées: {len(state['steps_failed'])}")
        
        print("\n📋 ÉTAPES COMPLÉTÉES:")
        for step in state["steps_completed"]:
            print(f"   ✅ {step['step']} - {step['timestamp']}")
        
        if state["steps_failed"]:
            print("\n❌ ÉTAPES ÉCHOUÉES:")
            for step in state["steps_failed"]:
                print(f"   ❌ {step['step']} - {step['timestamp']}")
        
        print("\n🎯 PROCHAINES ÉTAPES:")
        for step in report["next_steps"]:
            print(f"   {step}")
        
        print("\n" + "=" * 80)
        
        if pipeline_info["success"]:
            print("🎉 PIPELINE OASIS 2026 TERMINÉ AVEC SUCCÈS!")
            print("🚀 Votre système est prêt pour la production!")
        else:
            print("⚠️ PIPELINE INCOMPLET - INTERVENTION REQUISE")
        
        print("=" * 80)
    
    async def run_complete_pipeline(self) -> bool:
        """Exécuter pipeline complet"""
        logger.info("🚀 DÉBUT PIPELINE COMPLET OASIS 2026")
        print("=" * 80)
        print("🚀 OASIS 2026 FUTURISTE SOUVERAIN")
        print("   Pipeline de Production Automatisé")
        print("=" * 80)
        
        try:
            # Validation environnement
            if not self.validate_environment():
                logger.error("❌ Validation environnement échouée")
                return False
            
            # Étapes principales
            pipeline_steps = [
                ("Build", self.step_build),
                ("Tests Production", self.step_test),
                ("Déploiement", self.step_deploy),
                ("Vérification Santé", self.step_health_check),
                ("Monitoring", self.step_monitor),
                ("Maintenance", self.step_maintenance)
            ]
            
            # Exécuter étapes
            for step_name, step_func in pipeline_steps:
                logger.info(f"🎯 Démarrage: {step_name}")
                
                if asyncio.iscoroutinefunction(step_func):
                    success = await step_func()
                else:
                    success = step_func()
                
                # Étapes critiques doivent réussir
                critical_steps = ["Build", "Tests Production", "Déploiement", "Vérification Santé"]
                
                if step_name in critical_steps and not success:
                    logger.error(f"💥 Étape critique échouée: {step_name}")
                    break
                
                if success:
                    logger.info(f"✅ {step_name} terminé avec succès")
                else:
                    logger.warning(f"⚠️ {step_name} terminé avec erreurs (non critique)")
            
            # Générer rapport final
            report = self.generate_pipeline_report()
            self.display_final_summary(report)
            
            return report["pipeline"]["success"]
            
        except Exception as e:
            logger.error(f"💥 Erreur pipeline: {e}")
            return False

async def main():
    """Fonction principale"""
    print("🚀 OASIS 2026 MASTER PRODUCTION PIPELINE")
    print("=" * 60)
    
    # Arguments ligne de commande
    deployment_type = "local"
    auto_monitor = False
    auto_maintenance = False
    
    if len(sys.argv) > 1:
        if sys.argv[1] in ["local", "docker"]:
            deployment_type = sys.argv[1]
        if "monitor" in sys.argv:
            auto_monitor = True
        if "maintenance" in sys.argv:
            auto_maintenance = True
    
    print(f"📦 Type de déploiement: {deployment_type}")
    print(f"📊 Monitoring automatique: {'Activé' if auto_monitor else 'Désactivé'}")
    print(f"🔧 Maintenance automatique: {'Activée' if auto_maintenance else 'Désactivée'}")
    print("=" * 60)
    
    # Exécuter pipeline
    pipeline = OasisMasterPipeline(deployment_type, auto_monitor, auto_maintenance)
    success = await pipeline.run_complete_pipeline()
    
    return success

if __name__ == "__main__":
    try:
        success = asyncio.run(main())
        exit_code = 0 if success else 1
        sys.exit(exit_code)
    except KeyboardInterrupt:
        print("\n👋 Pipeline interrompu par l'utilisateur")
        sys.exit(1)
    except Exception as e:
        print(f"\n💥 Erreur fatale pipeline: {e}")
        sys.exit(1)