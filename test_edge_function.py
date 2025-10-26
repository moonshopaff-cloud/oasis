import requests

SUPABASE_URL = "http://127.0.0.1:8000"
ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"

# 1. Login
print("1. Login...")
r = requests.post(
    f"{SUPABASE_URL}/auth/v1/token?grant_type=password",
    headers={"apikey": ANON_KEY, "Content-Type": "application/json"},
    json={"email": "demo1@oasis.app", "password": "demo123456"}
)

access_token = r.json()["access_token"]
user_id = r.json()["user"]["id"]
print(f"OK - User ID: {user_id}")

# 2. Récupérer org_id
print("\n2. Recuperation org_id...")
r = requests.get(
    f"{SUPABASE_URL}/rest/v1/org_members",
    headers={
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {access_token}",
    },
    params={
        "select": "org_id",
        "user_id": f"eq.{user_id}",
        "status": "eq.active",
        "limit": "1"
    }
)

org_id = r.json()[0]['org_id']
print(f"OK - org_id: {org_id}")

# 3. Appeler create_checkout_session
print("\n3. Test create_checkout_session...")
function_url = f"{SUPABASE_URL}/functions/v1/create_checkout_session"

payload = {
    "orgId": org_id,
    "moduleCode": "billing_advanced",
    "successUrl": "https://example.com/success",
    "cancelUrl": "https://example.com/cancel"
}

r = requests.post(
    function_url,
    headers={
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {access_token}",
        "Content-Type": "application/json"
    },
    json=payload
)

print(f"Status: {r.status_code}")
print(f"Response: {r.text}")

if r.status_code == 200:
    result = r.json()
    if result.get('status') == 'ok':
        print(f"\nSUCCES!")
        print(f"  Message: {result.get('message')}")
        print(f"  Session ID: {result.get('data', {}).get('sessionId')}")
        print(f"  URL: {result.get('data', {}).get('url')}")
    else:
        print(f"\nERREUR dans la reponse: {result}")
else:
    print(f"\nERREUR HTTP {r.status_code}")

print("\n" + "="*60)
print("CONCLUSION")
print("="*60)
print("Si vous voyez 'SUCCES' ci-dessus, l'Edge Function fonctionne!")
print("Vous pouvez maintenant tester dans l'application Flutter.")
print("\nN'oubliez pas de redemarrer Flutter pour que auth.orgId soit charge.")
