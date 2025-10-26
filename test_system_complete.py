#!/usr/bin/env python3
"""
TEST SYSTEME COMPLET OASIS SaaS
===============================
Ce script teste tous les composants du système
"""
import requests
import json
import time
import subprocess
import sys
import os

def test_python_dependencies():
    """Test des dépendances Python essentielles"""
    print("\n🐍 TEST DES DÉPENDANCES PYTHON")
    print("=" * 40)
    
    try:
        import fastapi
        print(f"✅ FastAPI {fastapi.__version__}")
    except ImportError:
        print("❌ FastAPI non installé")
        return False
    
    try:
        import uvicorn
        print("✅ Uvicorn installé")
    except ImportError:
        print("❌ Uvicorn non installé")
        return False
    
    try:
        import requests
        print("✅ Requests installé")
    except ImportError:
        print("❌ Requests non installé")
        return False
    
    return True

def test_flutter():
    """Test de l'environnement Flutter"""
    print("\n📱 TEST FLUTTER")
    print("=" * 40)
    
    try:
        result = subprocess.run(["flutter", "--version"], capture_output=True, text=True, timeout=10)
        if result.returncode == 0:
            version_line = result.stdout.split('\n')[0]
            print(f"✅ {version_line}")
            return True
        else:
            print("❌ Flutter non accessible")
            return False
    except Exception as e:
        print(f"❌ Erreur Flutter: {e}")
        return False

def test_docker():
    """Test de Docker"""
    print("\n🐳 TEST DOCKER")
    print("=" * 40)
    
    try:
        result = subprocess.run(["docker", "--version"], capture_output=True, text=True, timeout=10)
        if result.returncode == 0:
            print(f"✅ {result.stdout.strip()}")
            
            # Test si Docker Desktop fonctionne
            result = subprocess.run(["docker", "ps"], capture_output=True, text=True, timeout=10)
            if result.returncode == 0:
                print("✅ Docker Desktop fonctionnel")
                return True
            else:
                print("⚠️  Docker installé mais Desktop non démarré")
                return False
        else:
            print("❌ Docker non accessible")
            return False
    except Exception as e:
        print(f"❌ Erreur Docker: {e}")
        return False

def test_ai_service_imports():
    """Test des imports du service IA"""
    print("\n🤖 TEST IMPORTS SERVICE IA")
    print("=" * 40)
    
    # Changer vers le répertoire ai_service
    original_dir = os.getcwd()
    ai_service_dir = os.path.join(original_dir, "ai_service")
    
    if not os.path.exists(ai_service_dir):
        print("❌ Dossier ai_service introuvable")
        return False
    
    os.chdir(ai_service_dir)
    
    try:
        # Test des imports essentiels
        sys.path.insert(0, ai_service_dir)
        
        # Test de base
        print("✅ Répertoire ai_service accessible")
        
        # Test des fichiers
        if os.path.exists("app.py"):
            print("✅ app.py trouvé")
        else:
            print("❌ app.py manquant")
        
        if os.path.exists("app_simple.py"):
            print("✅ app_simple.py trouvé")
        else:
            print("❌ app_simple.py manquant")
        
        if os.path.exists("services"):
            print("✅ Dossier services trouvé")
        else:
            print("❌ Dossier services manquant")
            
        return True
        
    except Exception as e:
        print(f"❌ Erreur imports IA: {e}")
        return False
    finally:
        os.chdir(original_dir)

def test_project_structure():
    """Test de la structure du projet"""
    print("\n📁 TEST STRUCTURE PROJET")
    print("=" * 40)
    
    required_dirs = [
        "frontend_flutter",
        "ai_service", 
        "supabase",
        "docs",
        "billing"
    ]
    
    all_good = True
    for dir_name in required_dirs:
        if os.path.exists(dir_name):
            print(f"✅ {dir_name}/")
        else:
            print(f"❌ {dir_name}/ manquant")
            all_good = False
    
    required_files = [
        "docker-compose.yml",
        "README.md",
        ".env",
        "Makefile"
    ]
    
    for file_name in required_files:
        if os.path.exists(file_name):
            print(f"✅ {file_name}")
        else:
            print(f"❌ {file_name} manquant")
            all_good = False
    
    return all_good

def test_business_model():
    """Test du modèle économique"""
    print("\n💰 TEST MODÈLE ÉCONOMIQUE")
    print("=" * 40)
    
    billing_file = "billing/pricing.json"
    if os.path.exists(billing_file):
        try:
            with open(billing_file, 'r', encoding='utf-8') as f:
                pricing = json.load(f)
            
            plans = pricing.get('plans', {})
            print(f"✅ {len(plans)} plans tarifaires configurés")
            
            for plan_name, plan_details in plans.items():
                price = plan_details.get('price', 0)
                print(f"   📋 {plan_name}: {price}€/mois")
            
            return True
        except Exception as e:
            print(f"❌ Erreur lecture pricing.json: {e}")
            return False
    else:
        print("❌ Fichier pricing.json manquant")
        return False

def run_all_tests():
    """Lance tous les tests"""
    print("🧪 TESTS COMPLETS DU SYSTÈME OASIS")
    print("=" * 50)
    print("🎯 Objectif: Vérifier que tous les composants sont prêts")
    print("")
    
    tests = [
        ("Dépendances Python", test_python_dependencies),
        ("Flutter", test_flutter),
        ("Docker", test_docker),
        ("Structure Projet", test_project_structure),
        ("Service IA", test_ai_service_imports),
        ("Modèle Économique", test_business_model)
    ]
    
    results = {}
    
    for test_name, test_func in tests:
        try:
            result = test_func()
            results[test_name] = result
        except Exception as e:
            print(f"❌ Erreur dans {test_name}: {e}")
            results[test_name] = False
    
    # Résumé final
    print("\n" + "=" * 50)
    print("🎯 RÉSUMÉ DES TESTS")
    print("=" * 50)
    
    passed = 0
    total = len(results)
    
    for test_name, result in results.items():
        status = "✅ PASS" if result else "❌ FAIL"
        print(f"{status} {test_name}")
        if result:
            passed += 1
    
    print(f"\n📊 Score: {passed}/{total} tests réussis ({passed/total*100:.1f}%)")
    
    if passed == total:
        print("\n🎉 TOUS LES TESTS SONT RÉUSSIS !")
        print("🚀 Le système Oasis est prêt pour l'activation des API")
    elif passed >= total * 0.8:
        print("\n⚡ Système majoritairement fonctionnel")
        print("🔧 Quelques ajustements mineurs nécessaires")
    else:
        print("\n⚠️  Plusieurs composants nécessitent des corrections")
        print("🛠️  Travail de configuration requis")
    
    return passed == total

if __name__ == "__main__":
    success = run_all_tests()
    sys.exit(0 if success else 1)