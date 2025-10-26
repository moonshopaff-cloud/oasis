#!/usr/bin/env python3
"""
Tests complets du service IA Oasis
"""
import requests
import json
import time

def test_ai_service():
    """Test complet du service IA"""
    
    base_url = "http://127.0.0.1:8085"
    
    print("🧪 TESTS COMPLETS DU SERVICE IA OASIS")
    print("=" * 50)
    
    # Test 1: Health Check
    print("\n1️⃣ Test Health Check...")
    try:
        response = requests.get(f"{base_url}/api/health", timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Health OK - Status: {data.get('status')} - Mode: {data.get('mode')}")
        else:
            print(f"❌ Health FAIL - Code: {response.status_code}")
    except Exception as e:
        print(f"❌ Health ERROR: {e}")
    
    # Test 2: Génération de texte
    print("\n2️⃣ Test Génération de texte...")
    try:
        payload = {
            "prompt": "Explique-moi les avantages d'Oasis SaaS",
            "max_tokens": 100
        }
        response = requests.post(f"{base_url}/api/generate", json=payload, timeout=10)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Génération OK - Réponse: {data.get('response')[:100]}...")
        else:
            print(f"❌ Génération FAIL - Code: {response.status_code}")
    except Exception as e:
        print(f"❌ Génération ERROR: {e}")
    
    # Test 3: Résumé
    print("\n3️⃣ Test Résumé...")
    try:
        payload = {
            "text": "Oasis est une plateforme SaaS complète qui offre plus de 40 modules métier pour les PME. Elle inclut des fonctionnalités de point de vente, facturation, gestion des stocks, comptabilité, et bien plus encore. Le système est conçu pour être modulaire et scalable.",
            "max_length": 50
        }
        response = requests.post(f"{base_url}/api/summarize", json=payload, timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Résumé OK - {data.get('summary')[:80]}...")
        else:
            print(f"❌ Résumé FAIL - Code: {response.status_code}")
    except Exception as e:
        print(f"❌ Résumé ERROR: {e}")
    
    # Test 4: Classification
    print("\n4️⃣ Test Classification...")
    try:
        payload = {
            "text": "Je voudrais créer une facture pour mon client",
            "categories": ["Facturation", "Stock", "Comptabilité", "Support"]
        }
        response = requests.post(f"{base_url}/api/classify", json=payload, timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Classification OK - Catégorie: {data.get('category')} (Confiance: {data.get('confidence'):.2f})")
        else:
            print(f"❌ Classification FAIL - Code: {response.status_code}")
    except Exception as e:
        print(f"❌ Classification ERROR: {e}")
    
    # Test 5: Extraction d'entités
    print("\n5️⃣ Test Extraction d'entités...")
    try:
        payload = {
            "text": "Mon nom est Jean Dupont et mon email est jean.dupont@example.com",
            "entities": ["nom", "email", "telephone"]
        }
        response = requests.post(f"{base_url}/api/extract", json=payload, timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Extraction OK - Entités trouvées: {list(data.get('extracted_entities', {}).keys())}")
        else:
            print(f"❌ Extraction FAIL - Code: {response.status_code}")
    except Exception as e:
        print(f"❌ Extraction ERROR: {e}")
    
    # Test 6: RAG Query
    print("\n6️⃣ Test RAG Query...")
    try:
        payload = {
            "question": "Comment utiliser le module de facturation ?"
        }
        response = requests.post(f"{base_url}/api/rag/query", json=payload, timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ RAG OK - Réponse: {data.get('answer')[:80]}...")
        else:
            print(f"❌ RAG FAIL - Code: {response.status_code}")
    except Exception as e:
        print(f"❌ RAG ERROR: {e}")
    
    # Test 7: Watchdog
    print("\n7️⃣ Test Watchdog...")
    try:
        response = requests.get(f"{base_url}/api/watchdog/status", timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Watchdog OK - Status: {data.get('status')}")
        else:
            print(f"❌ Watchdog FAIL - Code: {response.status_code}")
    except Exception as e:
        print(f"❌ Watchdog ERROR: {e}")
    
    # Test 8: Agent IA - Insight Engine
    print("\n8️⃣ Test Agent Insight Engine...")
    try:
        payload = {"metrics": {"sales": 1000, "clients": 50}}
        response = requests.post(f"{base_url}/api/agents/insight_engine", json=payload, timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Insight Engine OK - Insights: {data.get('insights')}")
        else:
            print(f"❌ Insight Engine FAIL - Code: {response.status_code}")
    except Exception as e:
        print(f"❌ Insight Engine ERROR: {e}")
    
    # Test 9: Agent IA - Client Retention
    print("\n9️⃣ Test Agent Client Retention...")
    try:
        payload = {"client_id": "123", "last_activity": "2025-10-01"}
        response = requests.post(f"{base_url}/api/agents/client_retention", json=payload, timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ Client Retention OK - Risk Score: {data.get('risk_score')}")
        else:
            print(f"❌ Client Retention FAIL - Code: {response.status_code}")
    except Exception as e:
        print(f"❌ Client Retention ERROR: {e}")
    
    # Test 10: Licenses
    print("\n🔟 Test License Management...")
    try:
        payload = {"features": ["ai_core", "rag"], "duration": "1year"}
        response = requests.post(f"{base_url}/api/license/generate", json=payload, timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ License Generate OK - Key: {data.get('license_key')}")
        else:
            print(f"❌ License Generate FAIL - Code: {response.status_code}")
    except Exception as e:
        print(f"❌ License Generate ERROR: {e}")
    
    print("\n" + "=" * 50)
    print("🎯 TESTS TERMINÉS")

if __name__ == "__main__":
    test_ai_service()