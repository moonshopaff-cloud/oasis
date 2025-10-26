-- Simple seed for OASIS - minimal tables for authentication
-- This will be auto-applied on supabase start

-- Create minimal tables needed
CREATE TABLE IF NOT EXISTS organisations (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name text NOT NULL,
    owner_user_id uuid,
    plan text DEFAULT 'free',
    country_code char(2) DEFAULT 'FR',
    currency char(3) DEFAULT 'EUR',
    created_at timestamptz DEFAULT now(),
    updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS users_profiles (
    user_id uuid PRIMARY KEY,
    display_name text,
    locale text DEFAULT 'fr-FR',
    created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS org_members (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    org_id uuid REFERENCES organisations(id),
    user_id uuid,
    role text NOT NULL CHECK (role IN ('owner', 'admin', 'member')),
    status text DEFAULT 'active',
    joined_at timestamptz DEFAULT now(),
    UNIQUE(org_id, user_id)
);

-- Simple function for auth check
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.users_profiles (user_id, display_name)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger on new user
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
