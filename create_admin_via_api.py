#!/usr/bin/env python3
"""
Create admin user via Supabase Admin API
This ensures proper password hashing compatible with Supabase Auth
"""

import requests
import json

# Supabase configuration
SUPABASE_URL = "http://127.0.0.1:8000"
SERVICE_ROLE_KEY = "sb_secret_N7UND0UgjKTVK-Uodkm0Hg_xSvEMPvz"

# Admin user details
ADMIN_EMAIL = "admin@oasis2026.demo"
ADMIN_PASSWORD = "OasisAdmin2026"
ADMIN_USER_ID = "a0000000-0000-0000-0000-000000000001"

def delete_existing_user():
    """Delete existing user if exists"""
    print(f"[DELETE] Deleting existing user {ADMIN_EMAIL}...")

    url = f"{SUPABASE_URL}/auth/v1/admin/users/{ADMIN_USER_ID}"
    headers = {
        "apikey": SERVICE_ROLE_KEY,
        "Authorization": f"Bearer {SERVICE_ROLE_KEY}",
        "Content-Type": "application/json"
    }

    response = requests.delete(url, headers=headers)
    if response.status_code in [200, 204, 404]:
        print("[OK] User deleted or didn't exist")
    else:
        print(f"[WARN] Delete response: {response.status_code} - {response.text}")

def create_admin_user():
    """Create admin user via Supabase Admin API"""
    print(f"\n[CREATE] Creating admin user {ADMIN_EMAIL}...")

    url = f"{SUPABASE_URL}/auth/v1/admin/users"
    headers = {
        "apikey": SERVICE_ROLE_KEY,
        "Authorization": f"Bearer {SERVICE_ROLE_KEY}",
        "Content-Type": "application/json"
    }

    data = {
        "email": ADMIN_EMAIL,
        "password": ADMIN_PASSWORD,
        "email_confirm": True,
        "user_metadata": {
            "full_name": "OASIS Administrator",
            "role": "super_admin"
        },
        "app_metadata": {
            "provider": "email",
            "providers": ["email"]
        }
    }

    response = requests.post(url, headers=headers, json=data)

    if response.status_code in [200, 201]:
        user_data = response.json()
        print(f"[SUCCESS] User created successfully!")
        print(f"   User ID: {user_data.get('id')}")
        print(f"   Email: {user_data.get('email')}")
        print(f"   Confirmed: {user_data.get('email_confirmed_at') is not None}")
        return user_data
    else:
        print(f"[ERROR] Error creating user: {response.status_code}")
        print(f"   Response: {response.text}")
        return None

def test_login():
    """Test login with created credentials"""
    print(f"\n[TEST] Testing login...")

    url = f"{SUPABASE_URL}/auth/v1/token?grant_type=password"
    headers = {
        "apikey": SERVICE_ROLE_KEY,
        "Content-Type": "application/json"
    }

    data = {
        "email": ADMIN_EMAIL,
        "password": ADMIN_PASSWORD
    }

    response = requests.post(url, headers=headers, json=data)

    if response.status_code == 200:
        token_data = response.json()
        print("[SUCCESS] Login successful!")
        print(f"   Access token: {token_data.get('access_token')[:50]}...")
        print(f"   Token type: {token_data.get('token_type')}")
        return True
    else:
        print(f"[ERROR] Login failed: {response.status_code}")
        print(f"   Response: {response.text}")
        return False

def main():
    print("=" * 60)
    print("OASIS 2026 - Admin User Creation via Supabase API")
    print("=" * 60)

    # Step 1: Delete existing user
    delete_existing_user()

    # Step 2: Create new user
    user = create_admin_user()

    if user:
        # Step 3: Test login
        if test_login():
            print("\n" + "=" * 60)
            print("[SUCCESS] Admin user is ready to use")
            print("=" * 60)
            print(f"\n[CREDENTIALS] Login Credentials:")
            print(f"   URL: http://localhost:8080")
            print(f"   Email: {ADMIN_EMAIL}")
            print(f"   Password: {ADMIN_PASSWORD}")
            print("\n[INFO] You can now login to the frontend!")
        else:
            print("\n[ERROR] User created but login test failed")
    else:
        print("\n[ERROR] Failed to create admin user")

if __name__ == "__main__":
    main()
