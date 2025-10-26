-- Création de l'utilisateur de démonstration admin
-- Email: admin@oasis.demo
-- Password: demo123

-- Supprimer l'utilisateur s'il existe déjà
DELETE FROM auth.users WHERE email = 'admin@oasis.demo';

-- Créer l'utilisateur admin demo avec tous les droits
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
  is_super_admin,
  role,
  aud
) VALUES (
  gen_random_uuid(),
  '00000000-0000-0000-0000-000000000000',
  'admin@oasis.demo',
  crypt('demo123', gen_salt('bf')),
  NOW(),
  NOW(),
  NOW(),
  '{"provider":"email","providers":["email"]}'::jsonb,
  '{"full_name":"Admin Demo","role":"admin"}'::jsonb,
  true,
  'authenticated',
  'authenticated'
);

-- Créer l'organisation demo
INSERT INTO public.organisations (
  id,
  name,
  owner_user_id,
  currency,
  created_at
) 
SELECT
  'demo-org-0000-0000-0000-000000000001'::uuid,
  'OASIS 2026 Demo Company',
  u.id,
  'EUR',
  NOW()
FROM auth.users u
WHERE u.email = 'admin@oasis.demo'
ON CONFLICT (id) DO NOTHING;

-- Ajouter l'utilisateur comme propriétaire de l'organisation
INSERT INTO public.org_members (
  org_id,
  user_id,
  role,
  status,
  joined_at
)
SELECT
  'demo-org-0000-0000-0000-000000000001'::uuid,
  u.id,
  'owner',
  'active',
  NOW()
FROM auth.users u
WHERE u.email = 'admin@oasis.demo'
ON CONFLICT (org_id, user_id) DO NOTHING;

-- Afficher le résultat
SELECT 
  'SUCCESS' as status,
  email,
  id,
  'admin@oasis.demo / demo123' as credentials
FROM auth.users 
WHERE email = 'admin@oasis.demo';