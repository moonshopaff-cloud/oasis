import requests
import json

# Test avec les deux URLs possibles
urls_to_test = [
    "http://127.0.0.1:8000",
    "http://localhost:54321"
]

anon_key = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"

credentials = {
    "email": "demo1@oasis.app",
    "password": "demo123456"
}

print("=" * 70)
print("TEST D'AUTHENTIFICATION SUPABASE")
print("=" * 70)

for base_url in urls_to_test:
    print(f"\n[TEST] URL: {base_url}")
    print("-" * 70)

    # Test 1: Health check
    try:
        health_url = f"{base_url}/rest/v1/"
        print(f"  1. Test health ({health_url})...")
        r = requests.get(health_url, headers={"apikey": anon_key}, timeout=3)
        print(f"     Status: {r.status_code} - {'OK' if r.status_code == 200 else 'ERREUR'}")
    except Exception as e:
        print(f"     ERREUR: {e}")
        continue

    # Test 2: Auth endpoint
    auth_url = f"{base_url}/auth/v1/token?grant_type=password"
    print(f"  2. Test login ({auth_url})...")

    headers = {
        "apikey": anon_key,
        "Content-Type": "application/json"
    }

    try:
        r = requests.post(auth_url, headers=headers, json=credentials, timeout=5)
        print(f"     Status: {r.status_code}")

        if r.status_code == 200:
            result = r.json()
            print(f"     SUCCES!")
            print(f"     User ID: {result.get('user', {}).get('id')}")
            print(f"     Email: {result.get('user', {}).get('email')}")
        else:
            print(f"     ECHEC!")
            try:
                error = r.json()
                print(f"     Error: {json.dumps(error, indent=6)}")
            except:
                print(f"     Response: {r.text}")
    except Exception as e:
        print(f"     EXCEPTION: {e}")

print("\n" + "=" * 70)
print("RECOMMANDATION")
print("=" * 70)

# Determiner quelle URL fonctionne
working_url = None
for base_url in urls_to_test:
    try:
        r = requests.post(
            f"{base_url}/auth/v1/token?grant_type=password",
            headers={"apikey": anon_key, "Content-Type": "application/json"},
            json=credentials,
            timeout=3
        )
        if r.status_code == 200:
            working_url = base_url
            break
    except:
        pass

if working_url:
    print(f"Utilisez cette URL: {working_url}")
    print(f"\nCommande Flutter:")
    print(f"flutter run -d chrome \\")
    print(f"  --dart-define=SUPABASE_URL={working_url} \\")
    print(f"  --dart-define=SUPABASE_ANON_KEY={anon_key}")
else:
    print("AUCUNE URL NE FONCTIONNE - Supabase n'est peut-etre pas demarre")
    print("Verifiez: supabase status")
