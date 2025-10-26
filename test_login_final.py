import requests
import json

url = "http://127.0.0.1:8000/auth/v1/token?grant_type=password"
headers = {
    "apikey": "sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH",
    "Content-Type": "application/json"
}
data = {
    "email": "admin@oasis2026.demo",
    "password": "OasisAdmin2026"
}

print("Testing login with new password...")
response = requests.post(url, headers=headers, json=data)
print(f"Status: {response.status_code}")
if response.status_code == 200:
    print("SUCCESS - Login works!")
    result = response.json()
    print(f"User ID: {result['user']['id']}")
    print(f"Email: {result['user']['email']}")
else:
    print(f"ERROR: {response.text}")
