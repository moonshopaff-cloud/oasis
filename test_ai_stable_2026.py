import requests
import json
import time

def test_ai_service_2026():
    """Test du service AI stable 2026"""
    base_url = "http://127.0.0.1:8085"
    
    print("🧪 Tests du Service AI Stable Oasis 2026")
    print("=" * 50)
    
    # Test 1: Health check
    try:
        print("\n1. Test Health Check...")
        response = requests.get(f"{base_url}/api/health", timeout=5)
        print(f"   Status: {response.status_code}")
        if response.status_code == 200:
            health_data = response.json()
            print(f"   Service: {health_data.get('service')}")
            print(f"   Status: {health_data.get('status')}")
            print(f"   Version: {health_data.get('version')}")
            print(f"   Uptime: {health_data.get('uptime', 0):.2f}s")
            print("   ✅ Health check OK")
        else:
            print(f"   ❌ Health check failed: {response.text}")
    except Exception as e:
        print(f"   ❌ Erreur health check: {e}")
    
    time.sleep(1)
    
    # Test 2: Génération de texte
    try:
        print("\n2. Test Génération de texte...")
        payload = {
            "prompt": "Écris un résumé d'Oasis 2026 en 50 mots",
            "max_tokens": 100,
            "temperature": 0.7
        }
        response = requests.post(f"{base_url}/api/generate", 
                               json=payload, timeout=10)
        print(f"   Status: {response.status_code}")
        if response.status_code == 200:
            data = response.json()
            print(f"   Réponse: {data.get('response', 'N/A')[:100]}...")
            print("   ✅ Génération OK")
        else:
            print(f"   ❌ Génération failed: {response.text}")
    except Exception as e:
        print(f"   ❌ Erreur génération: {e}")
    
    time.sleep(1)
    
    # Test 3: Classification
    try:
        print("\n3. Test Classification...")
        payload = {
            "text": "Cette facture concerne un achat de matériel informatique",
            "categories": ["facture", "devis", "commande", "livraison"]
        }
        response = requests.post(f"{base_url}/api/classify", 
                               json=payload, timeout=10)
        print(f"   Status: {response.status_code}")
        if response.status_code == 200:
            data = response.json()
            print(f"   Catégorie: {data.get('category')}")
            print(f"   Confiance: {data.get('confidence', 0):.2f}")
            print("   ✅ Classification OK")
        else:
            print(f"   ❌ Classification failed: {response.text}")
    except Exception as e:
        print(f"   ❌ Erreur classification: {e}")
    
    time.sleep(1)
    
    # Test 4: Extraction
    try:
        print("\n4. Test Extraction...")
        payload = {
            "text": "Facture N°2024-001 du 24/10/2024 pour Société ABC, montant 1250.50€ HT",
            "extract_type": "invoice_data"
        }
        response = requests.post(f"{base_url}/api/extract", 
                               json=payload, timeout=10)
        print(f"   Status: {response.status_code}")
        if response.status_code == 200:
            data = response.json()
            print(f"   Données extraites: {len(data.get('extracted_data', {}))} champs")
            print("   ✅ Extraction OK")
        else:
            print(f"   ❌ Extraction failed: {response.text}")
    except Exception as e:
        print(f"   ❌ Erreur extraction: {e}")
    
    time.sleep(1)
    
    # Test 5: RAG Query
    try:
        print("\n5. Test RAG Query...")
        payload = {
            "query": "Comment fonctionne Oasis 2026?",
            "context": "knowledge_base"
        }
        response = requests.post(f"{base_url}/api/rag/query", 
                               json=payload, timeout=10)
        print(f"   Status: {response.status_code}")
        if response.status_code == 200:
            data = response.json()
            print(f"   Réponse RAG: {data.get('answer', 'N/A')[:100]}...")
            print("   ✅ RAG Query OK")
        else:
            print(f"   ❌ RAG Query failed: {response.text}")
    except Exception as e:
        print(f"   ❌ Erreur RAG: {e}")
    
    print("\n" + "=" * 50)
    print("🎯 Tests terminés")

if __name__ == "__main__":
    test_ai_service_2026()