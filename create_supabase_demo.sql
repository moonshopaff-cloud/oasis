-- Script de création d'utilisateur demo pour Supabase
-- Utilise les tables auth.users de Supabase

-- 1. Créer l'utilisateur dans auth.users
INSERT INTO auth.users (
    id,
    instance_id,
    email,
    encrypted_password,
    email_confirmed_at,
    created_at,
    updated_at,
    raw_app_meta_data,
    raw_user_meta_data,
    aud,
    role
) VALUES (
    gen_random_uuid(),
    '00000000-0000-0000-0000-000000000000',
    'demo@oasis.app',
    crypt('demo123', gen_salt('bf')),
    NOW(),
    NOW(),
    NOW(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"full_name":"Demo User"}'::jsonb,
    'authenticated',
    'authenticated'
) ON CONFLICT (email) DO NOTHING;

-- 2. Créer l'identité dans auth.identities
INSERT INTO auth.identities (
    provider_id,
    user_id,
    identity_data,
    provider,
    last_sign_in_at,
    created_at,
    updated_at
)
SELECT 
    email,
    id,
    format('{"sub":"%s","email":"%s"}', id::text, email)::jsonb,
    'email',
    NOW(),
    NOW(),
    NOW()
FROM auth.users 
WHERE email = 'demo@oasis.app'
ON CONFLICT (provider, provider_id) DO NOTHING;

-- Afficher le résultat
SELECT 
    'SUCCESS' as status,
    email,
    id,
    'demo@oasis.app / demo123' as login_info
FROM auth.users 
WHERE email = 'demo@oasis.app';