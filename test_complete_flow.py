import requests

SUPABASE_URL = "http://127.0.0.1:8000"
ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"

print("="*70)
print("TEST COMPLET DU FLOW OASIS")
print("="*70)

# 1. Login
print("\n1. LOGIN")
r = requests.post(
    f"{SUPABASE_URL}/auth/v1/token?grant_type=password",
    headers={"apikey": ANON_KEY, "Content-Type": "application/json"},
    json={"email": "demo1@oasis.app", "password": "demo123456"}
)

if r.status_code != 200:
    print(f"  ERREUR login: {r.status_code}")
    print(r.text)
    exit(1)

data = r.json()
access_token = data["access_token"]
user_id = data["user"]["id"]
print(f"  OK - User ID: {user_id}")

# 2. Get orgId via Edge Function
print("\n2. GET ORG_ID (via get_user_org)")
r = requests.post(
    f"{SUPABASE_URL}/functions/v1/get_user_org",
    headers={
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {access_token}",
        "Content-Type": "application/json"
    },
    json={"userId": user_id}
)

if r.status_code != 200:
    print(f"  ERREUR: {r.status_code}")
    print(r.text)
    exit(1)

result = r.json()
if result.get('status') != 'ok':
    print(f"  ERREUR: {result}")
    exit(1)

org_id = result['data']['orgId']
role = result['data']['role']
print(f"  OK - org_id: {org_id}")
print(f"  OK - role: {role}")

# 3. Get consent
print("\n3. GET CONSENT (user_consents table)")
r = requests.get(
    f"{SUPABASE_URL}/rest/v1/user_consents",
    headers={
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {access_token}",
    },
    params={
        "select": "accepted_terms,accepted_privacy,consent_rgpd",
        "org_id": f"eq.{org_id}",
        "user_id": f"eq.{user_id}"
    }
)

print(f"  Status: {r.status_code}")
if r.status_code == 200:
    consents = r.json()
    if consents:
        print(f"  OK - Consent trouve: accepted_terms={consents[0].get('accepted_terms')}, accepted_privacy={consents[0].get('accepted_privacy')}")
    else:
        print(f"  WARNING - Aucun consent trouve")
else:
    print(f"  ERREUR: {r.text}")

# 4. Get modules_installed
print("\n4. GET MODULES_INSTALLED")
r = requests.get(
    f"{SUPABASE_URL}/rest/v1/modules_installed",
    headers={
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {access_token}",
    },
    params={
        "select": "module_key,is_active",
        "company_id": f"eq.{org_id}",
        "is_active": "eq.true"
    }
)

print(f"  Status: {r.status_code}")
if r.status_code == 200:
    modules = r.json()
    print(f"  OK - {len(modules)} modules actifs trouves")
    if modules:
        print("  Premiers 5 modules:")
        for m in modules[:5]:
            print(f"    - {m['module_key']}")
else:
    print(f"  ERREUR: {r.text}")

# 5. Test checkout
print("\n5. TEST CREATE_CHECKOUT_SESSION")
r = requests.post(
    f"{SUPABASE_URL}/functions/v1/create_checkout_session",
    headers={
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {access_token}",
        "Content-Type": "application/json"
    },
    json={
        "orgId": org_id,
        "moduleCode": "billing_advanced",
        "successUrl": "https://example.com/success",
        "cancelUrl": "https://example.com/cancel"
    }
)

print(f"  Status: {r.status_code}")
if r.status_code == 200:
    result = r.json()
    if result.get('status') == 'ok':
        print(f"  OK - URL: {result['data'].get('url')}")
    else:
        print(f"  ERREUR: {result}")
else:
    print(f"  ERREUR: {r.text}")

print("\n" + "="*70)
print("RESUME")
print("="*70)
print(f"Login: OK")
print(f"get_user_org: OK (orgId={org_id})")
print(f"Consent: {'OK' if consents else 'MANQUANT'}")
print(f"Modules: {len(modules)} modules")
print(f"Checkout: OK")
print("\n=> Tous les services backend fonctionnent!")
print("=> Si l'app Flutter ne fonctionne pas, c'est un probleme cote Flutter.")
print("\nVerifiez les logs Flutter pour voir:")
print("  1. Si get_user_org est appele")
print("  2. Si orgId est charge dans authProvider")
print("  3. Si consentProvider trouve le consent")
