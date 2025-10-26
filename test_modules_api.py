import requests

SUPABASE_URL = "http://127.0.0.1:8000"
ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"

# Login
print("1. Connexion...")
r = requests.post(
    f"{SUPABASE_URL}/auth/v1/token?grant_type=password",
    headers={"apikey": ANON_KEY, "Content-Type": "application/json"},
    json={"email": "demo1@oasis.app", "password": "demo123456"}
)

access_token = r.json()["access_token"]
user_id = r.json()["user"]["id"]
print(f"OK - User ID: {user_id}")

# Get modules
print("\n2. Recuperation modules_installed...")
r = requests.get(
    f"{SUPABASE_URL}/rest/v1/modules_installed",
    headers={
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {access_token}",
    },
    params={"select": "module_key,is_active"}
)

print(f"Status: {r.status_code}")
if r.status_code == 200:
    modules = r.json()
    print(f"Modules trouves: {len(modules)}")
    print(f"Modules actifs: {sum(1 for m in modules if m.get('is_active'))}")
    if modules:
        print("\nPremiers modules:")
        for m in modules[:5]:
            print(f"  - {m['module_key']}: {'actif' if m['is_active'] else 'inactif'}")
else:
    print(f"ERREUR: {r.text}")
