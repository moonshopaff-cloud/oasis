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

if r.status_code != 200:
    print(f"ERREUR login: {r.status_code}")
    print(r.text)
    exit(1)

data = r.json()
access_token = data["access_token"]
user_id = data["user"]["id"]
print(f"OK - User ID: {user_id}")

# 2. Récupérer org_id
print("\n2. Récupération org_id...")
r = requests.get(
    f"{SUPABASE_URL}/rest/v1/org_members",
    headers={
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {access_token}",
    },
    params={
        "select": "org_id,role,status",
        "user_id": f"eq.{user_id}",
        "status": "eq.active",
        "limit": "1"
    }
)

print(f"Status: {r.status_code}")
if r.status_code == 200:
    members = r.json()
    if members:
        org_id = members[0]['org_id']
        print(f"OK - org_id: {org_id}")
        print(f"     role: {members[0]['role']}")
    else:
        print("ERREUR: Aucun org_member trouvé")
        exit(1)
else:
    print(f"ERREUR: {r.text}")
    exit(1)

# 3. Vérifier les modules pour cette org
print(f"\n3. Vérification modules pour org {org_id}...")
r = requests.get(
    f"{SUPABASE_URL}/rest/v1/modules_installed",
    headers={
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {access_token}",
    },
    params={
        "select": "module_key,is_active",
        "company_id": f"eq.{org_id}",
        "is_active": "eq.true",
        "limit": "5"
    }
)

print(f"Status: {r.status_code}")
if r.status_code == 200:
    modules = r.json()
    print(f"Modules actifs trouvés: {len(modules)}")
    for m in modules:
        print(f"  - {m['module_key']}")
else:
    print(f"ERREUR: {r.text}")

print("\n" + "="*60)
print("RÉSUMÉ")
print("="*60)
print(f"✓ Login fonctionne")
print(f"✓ org_id récupéré: {org_id}")
print(f"✓ Modules accessibles: {len(modules) if r.status_code == 200 else 0}")
print(f"\nPour que checkout fonctionne dans Flutter:")
print(f"  1. auth.orgId doit être chargé (= {org_id})")
print(f"  2. Supabase Edge Function 'create_checkout_session' doit exister")
print(f"\nEn mode développement, utilisez le mode simulé:")
print(f"  isSimulated = true retourne 'https://checkout.simulated/{{module}}'")
