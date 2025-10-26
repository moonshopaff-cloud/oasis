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

# 2. Appeler get_user_org Edge Function
print("\n2. Test get_user_org...")
function_url = f"{SUPABASE_URL}/functions/v1/get_user_org"

r = requests.post(
    function_url,
    headers={
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {access_token}",
        "Content-Type": "application/json"
    },
    json={"userId": user_id}
)

print(f"Status: {r.status_code}")
print(f"Response: {r.text}")

if r.status_code == 200:
    result = r.json()
    if result.get('status') == 'ok':
        data = result.get('data', {})
        print(f"\nSUCCES!")
        print(f"  orgId: {data.get('orgId')}")
        print(f"  role: {data.get('role')}")
        print(f"  simulated: {data.get('simulated', False)}")
    else:
        print(f"\nERREUR: {result}")
else:
    print(f"\nERREUR HTTP {r.status_code}")

print("\n" + "="*60)
print("Si orgId est charge, on peut maintenant l'utiliser dans auth_provider.dart!")
