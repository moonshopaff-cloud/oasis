import requests

SUPABASE_URL = "http://127.0.0.1:8000"
ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"

# 1. Login pour obtenir le token
print("1. Connexion...")
response = requests.post(
    f"{SUPABASE_URL}/auth/v1/token?grant_type=password",
    headers={"apikey": ANON_KEY, "Content-Type": "application/json"},
    json={"email": "demo1@oasis.app", "password": "demo123456"}
)

if response.status_code != 200:
    print(f"ERREUR login: {response.status_code}")
    print(response.text)
    exit(1)

data = response.json()
access_token = data["access_token"]
user_id = data["user"]["id"]

print(f"OK - User ID: {user_id}")

# 2. Récupérer org_members comme le fait l'app
print("\n2. Récupération org_members...")
response = requests.get(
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

print(f"Status: {response.status_code}")
print(f"Response: {response.text[:500]}")

if response.status_code == 200:
    members = response.json()
    if members:
        print(f"\nTROUVE!")
        print(f"  org_id: {members[0].get('org_id')}")
        print(f"  role: {members[0].get('role')}")
    else:
        print("\nAUCUN org_member trouve - C'EST LE PROBLEME!")
        print("L'utilisateur n'a pas d'organisation active")
else:
    print(f"\nERREUR requete: {response.text}")

# 3. Vérifier directement en base
print("\n3. Test avec RLS desactive (service_role)...")
SERVICE_ROLE = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU"

response = requests.get(
    f"{SUPABASE_URL}/rest/v1/org_members",
    headers={
        "apikey": SERVICE_ROLE,
        "Authorization": f"Bearer {SERVICE_ROLE}",
    },
    params={
        "select": "org_id,user_id,role,status",
        "user_id": f"eq.{user_id}"
    }
)

if response.status_code == 200:
    members = response.json()
    print(f"Trouve {len(members)} org_members pour cet utilisateur:")
    for m in members:
        print(f"  - org: {m['org_id']}, role: {m['role']}, status: {m['status']}")
