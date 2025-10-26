-- Script simple pour créer juste l'utilisateur admin dans auth.users
-- Compatible avec toute installation Supabase

-- Supprimer l'utilisateur s'il existe déjà
DELETE FROM auth.users WHERE email = 'admin@oasis2026.demo';

-- Créer l'utilisateur admin
INSERT INTO auth.users (
    id,
    instance_id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    created_at,
    updated_at,
    confirmation_sent_at,
    raw_app_meta_data,
    raw_user_meta_data
) VALUES (
    gen_random_uuid(),
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'admin@oasis2026.demo',
    crypt('OasisDemo2026!', gen_salt('bf')),
    NOW(),
    NOW(),
    NOW(),
    NOW(),
    '{"provider": "email", "providers": ["email"]}',
    '{"name": "Admin Demo OASIS 2026", "role": "super_admin"}'
);

-- Confirmer la création
SELECT id, email, role, email_confirmed_at, raw_user_meta_data
FROM auth.users 
WHERE email = 'admin@oasis2026.demo';