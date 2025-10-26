import requests
import json

# Service role key from Supabase (has admin privileges)
SERVICE_ROLE_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU"

url = "http://127.0.0.1:8000/auth/v1/admin/users"
headers = {
    "apikey": SERVICE_ROLE_KEY,
    "Authorization": f"Bearer {SERVICE_ROLE_KEY}",
    "Content-Type": "application/json"
}

users = [
    {
        "email": "demo1@oasis.app",
        "password": "demo123456",
        "email_confirm": True,
        "user_metadata": {
            "name": "Demo User 1"
        }
    },
    {
        "email": "demo2@oasis.app",
        "password": "demo123456",
        "email_confirm": True,
        "user_metadata": {
            "name": "Demo User 2"
        }
    }
]

print("Creation des utilisateurs via l'API Admin Supabase...")
print("=" * 60)

created_users = []

for user_data in users:
    print(f"\nCreation de {user_data['email']}...")
    response = requests.post(url, headers=headers, json=user_data)

    if response.status_code in [200, 201]:
        result = response.json()
        user_id = result.get('id')
        email = result.get('email')
        created_users.append({"id": user_id, "email": email})
        print(f"  [OK] User ID: {user_id}")
    else:
        print(f"  [ERREUR] Status: {response.status_code}")
        try:
            error = response.json()
            print(f"  Message: {error.get('msg', error.get('message', 'Unknown'))}")
        except:
            print(f"  Reponse: {response.text}")

print("\n" + "=" * 60)
print(f"Utilisateurs crees: {len(created_users)}/2")

if len(created_users) == 2:
    print("\nIdentifiants de connexion:")
    for user in created_users:
        print(f"  - {user['email']} / demo123456")
        print(f"    ID: {user['id']}")
