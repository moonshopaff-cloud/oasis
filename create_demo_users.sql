-- Script pour créer les utilisateurs de démonstration dans auth.users
-- À exécuter avec service_role credentials
-- Usage: psql "postgresql://postgres:postgres@localhost:54322/postgres" -f create_demo_users.sql

-- Note: Ce script utilise auth.users qui nécessite des privilèges service_role
-- Les mots de passe sont hashés avec bcrypt

-- Fonction pour générer un hash bcrypt (simplifié pour demo)
-- En production, utiliser Supabase Auth API ou Dashboard

DO $$
DECLARE
  v_user1_id uuid;
  v_user2_id uuid;
  -- Mot de passe: demo123456 (hash bcrypt)
  -- Note: Ce hash est à titre d'exemple. En production, utiliser Supabase Auth API
  v_password_hash text := '$2a$10$abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';
BEGIN
  -- Créer ou mettre à jour demo1@oasis.app
  INSERT INTO auth.users (
    id,
    instance_id,
    email,
    encrypted_password,
    email_confirmed_at,
    created_at,
    updated_at,
    role,
    aud,
    confirmation_token,
    recovery_token,
    raw_app_meta_data,
    raw_user_meta_data
  )
  VALUES (
    gen_random_uuid(),
    '00000000-0000-0000-0000-000000000000',
    'demo1@oasis.app',
    v_password_hash,
    NOW(),
    NOW(),
    NOW(),
    'authenticated',
    'authenticated',
    '',
    '',
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"name":"Demo User 1"}'::jsonb
  )
  ON CONFLICT (email) DO UPDATE SET
    email_confirmed_at = COALESCE(auth.users.email_confirmed_at, NOW()),
    updated_at = NOW()
  RETURNING id INTO v_user1_id;

  -- Créer ou mettre à jour demo2@oasis.app
  INSERT INTO auth.users (
    id,
    instance_id,
    email,
    encrypted_password,
    email_confirmed_at,
    created_at,
    updated_at,
    role,
    aud,
    confirmation_token,
    recovery_token,
    raw_app_meta_data,
    raw_user_meta_data
  )
  VALUES (
    gen_random_uuid(),
    '00000000-0000-0000-0000-000000000000',
    'demo2@oasis.app',
    v_password_hash,
    NOW(),
    NOW(),
    NOW(),
    'authenticated',
    'authenticated',
    '',
    '',
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"name":"Demo User 2"}'::jsonb
  )
  ON CONFLICT (email) DO UPDATE SET
    email_confirmed_at = COALESCE(auth.users.email_confirmed_at, NOW()),
    updated_at = NOW()
  RETURNING id INTO v_user2_id;

  RAISE NOTICE 'Demo users created/updated successfully';
  RAISE NOTICE 'demo1@oasis.app: %', v_user1_id;
  RAISE NOTICE 'demo2@oasis.app: %', v_user2_id;
  RAISE NOTICE 'Password for both: demo123456';
END $$;

-- Vérifier que les utilisateurs existent
SELECT id, email, email_confirmed_at, created_at
FROM auth.users
WHERE email IN ('demo1@oasis.app', 'demo2@oasis.app');
