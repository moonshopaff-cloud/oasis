"""
Script de test rapide pour le service IA
Usage: python test_service.py
"""
import requests
import json

BASE_URL = "http://localhost:8085"

def test_health():
    """Test l'endpoint de santé"""
    print("🔍 Test de l'endpoint /api/health...")
    try:
        response = requests.get(f"{BASE_URL}/api/health")
        print(f"✅ Status: {response.status_code}")
        print(f"📝 Response: {response.json()}")
        return response.status_code == 200
    except Exception as e:
        print(f"❌ Erreur: {e}")
        return False

def test_generate():
    """Test l'endpoint de génération"""
    print("\n🔍 Test de l'endpoint /api/generate...")
    try:
        data = {
            "prompt": "Dis bonjour en français",
            "system": "Tu es un assistant IA utile.",
            "max_tokens": 50
        }
        response = requests.post(f"{BASE_URL}/api/generate", json=data)
        print(f"✅ Status: {response.status_code}")
        result = response.json()
        print(f"📝 Response: {result.get('completion', 'N/A')[:100]}...")
        return response.status_code == 200
    except Exception as e:
        print(f"❌ Erreur: {e}")
        return False

def test_license_modules():
    """Test l'endpoint des modules de licence"""
    print("\n🔍 Test de l'endpoint /api/license/modules...")
    try:
        response = requests.get(f"{BASE_URL}/api/license/modules")
        print(f"✅ Status: {response.status_code}")
        result = response.json()
        print(f"📝 Modules disponibles: {len(result.get('modules', []))}")
        return response.status_code == 200
    except Exception as e:
        print(f"❌ Erreur: {e}")
        return False

def main():
    print("🚀 Test du service IA Oasis\n")
    print("=" * 50)

    results = []
    results.append(("Health Check", test_health()))
    results.append(("Generate", test_generate()))
    results.append(("License Modules", test_license_modules()))

    print("\n" + "=" * 50)
    print("📊 Résumé des tests:\n")

    for name, passed in results:
        status = "✅ PASS" if passed else "❌ FAIL"
        print(f"  {status} - {name}")

    total_passed = sum(1 for _, passed in results if passed)
    print(f"\n🎯 Score: {total_passed}/{len(results)} tests réussis")

    if total_passed == len(results):
        print("\n🎉 Tous les tests sont passés ! Le service IA fonctionne correctement.")
    else:
        print("\n⚠️  Certains tests ont échoué. Vérifiez que le service est démarré avec:")
        print("   cd ai_service")
        print("   uvicorn app:app --port 8085")

if __name__ == "__main__":
    main()
