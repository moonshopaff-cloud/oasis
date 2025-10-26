#!/usr/bin/env python3
import requests
import json

SUPABASE_URL = "http://127.0.0.1:8000"
ANON_KEY = "sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH"
ADMIN_EMAIL = "admin@oasis2026.demo"
ADMIN_PASSWORD = "OasisAdmin2026!"

def test_login():
    print("="*60)
    print("Testing login for:", ADMIN_EMAIL)
    print("="*60)
    
    url = f"{SUPABASE_URL}/auth/v1/token?grant_type=password"
    headers = {"apikey": ANON_KEY, "Content-Type": "application/json"}
    data = {"email": ADMIN_EMAIL, "password": ADMIN_PASSWORD}
    
    print(f"\nPOST {url}")
    print("Sending request...")
    
    response = requests.post(url, headers=headers, json=data)
    print(f"\nStatus Code: {response.status_code}")
    
    if response.status_code == 200:
        token_data = response.json()
        print("\n[SUCCESS] Login successful!")
        print(f"User ID: {token_data['user']['id']}")
        print(f"Email: {token_data['user']['email']}")
        return True
    else:
        print(f"\n[ERROR] Login failed!")
        print(f"Response: {response.text}")
        return False

if __name__ == "__main__":
    test_login()
