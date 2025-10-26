# OASIS 2026 - Quick Fix & Run
$ErrorActionPreference = "Continue"
$Host.UI.RawUI.WindowTitle = "OASIS 2026 - Quick Start"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  OASIS 2026 - Quick Start" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Configuration
$SUPABASE_URL = "http://127.0.0.1:8000"
$ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"
$SERVICE_ROLE_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU"

Write-Host "[1/5] Verification Supabase..." -ForegroundColor Yellow
$supabaseRunning = Test-NetConnection -ComputerName localhost -Port 54322 -InformationLevel Quiet
if (-not $supabaseRunning) {
    Write-Host "   Demarrage Supabase..." -ForegroundColor Gray
    supabase start
}
Write-Host "   Supabase OK" -ForegroundColor Green

# Seed database directement
Write-Host "`n[2/5] Creation utilisateur demo..." -ForegroundColor Yellow
$TEST_EMAIL = "demo@oasis.local"
$TEST_PASSWORD = "oasis1234"

# Creation user via psql
$userQuery = @"
-- Creation user demo
DO `$`$
DECLARE
    user_id uuid;
BEGIN
    -- Inserer dans auth.users
    INSERT INTO auth.users (
        instance_id,
        id,
        aud,
        role,
        email,
        encrypted_password,
        email_confirmed_at,
        created_at,
        updated_at,
        confirmation_token,
        email_change,
        email_change_token_new,
        recovery_token
    ) VALUES (
        '00000000-0000-0000-0000-000000000000',
        gen_random_uuid(),
        'authenticated',
        'authenticated',
        '$TEST_EMAIL',
        crypt('$TEST_PASSWORD', gen_salt('bf')),
        now(),
        now(),
        now(),
        '',
        '',
        '',
        ''
    )
    ON CONFLICT (email) DO NOTHING
    RETURNING id INTO user_id;
    
    -- Inserer dans auth.identities si user cree
    IF user_id IS NOT NULL THEN
        INSERT INTO auth.identities (
            id,
            user_id,
            identity_data,
            provider,
            last_sign_in_at,
            created_at,
            updated_at
        ) VALUES (
            gen_random_uuid(),
            user_id,
            jsonb_build_object('sub', user_id::text, 'email', '$TEST_EMAIL'),
            'email',
            now(),
            now(),
            now()
        );
    END IF;
END `$`$;
"@

$userQuery | psql "postgresql://postgres:postgres@localhost:54322/postgres" -q
Write-Host "   User demo cree" -ForegroundColor Green

Write-Host "`n[3/5] Creation organisation..." -ForegroundColor Yellow
$ORG_ID = "7aee2d84-0000-0000-0000-000000000001"

$orgQuery = @"
-- Creation org et config
DO `$`$
DECLARE
    v_user_id uuid;
BEGIN
    -- Recuperer user_id
    SELECT id INTO v_user_id FROM auth.users WHERE email = '$TEST_EMAIL' LIMIT 1;
    
    -- Creer org
    INSERT INTO public.orgs (id, name) 
    VALUES ('$ORG_ID', 'Demo Org') 
    ON CONFLICT (id) DO NOTHING;
    
    -- Activer modules
    INSERT INTO public.org_modules (org_id, module_code, is_active) 
    VALUES 
        ('$ORG_ID', 'crm_core', true),
        ('$ORG_ID', 'stock_core', true),
        ('$ORG_ID', 'workflow_core', true),
        ('$ORG_ID', 'ia_generic_rag', true)
    ON CONFLICT (org_id, module_code) DO UPDATE SET is_active = true;
    
    -- Quota IA
    INSERT INTO public.org_ai_quota (org_id, monthly_quota, used_this_month) 
    VALUES ('$ORG_ID', 5000, 0) 
    ON CONFLICT (org_id) DO NOTHING;
    
    -- Membership
    INSERT INTO public.org_members (org_id, user_id, role, status) 
    VALUES ('$ORG_ID', v_user_id, 'owner', 'active') 
    ON CONFLICT (org_id, user_id) DO UPDATE SET role = 'owner', status = 'active';
END `$`$;
"@

$orgQuery | psql "postgresql://postgres:postgres@localhost:54322/postgres" -q
Write-Host "   Organisation configuree" -ForegroundColor Green

Write-Host "`n[4/5] Demarrage Edge Functions..." -ForegroundColor Yellow
$env:CORS_ALLOW_ORIGIN = "http://localhost:5173"
Start-Process cmd -ArgumentList "/k supabase functions serve" -WindowStyle Minimized
Start-Sleep -Seconds 2
Write-Host "   Edge Functions OK" -ForegroundColor Green

Write-Host "`n[5/5] Preparation Flutter..." -ForegroundColor Yellow
if (Test-Path "frontend_flutter") {
    New-Item -ItemType Directory -Path "frontend_flutter\lib\env" -Force | Out-Null
    
    $envContent = @"
// AUTO-GENERATED - OASIS 2026 Local
class Env {
  static const supabaseUrl = '$SUPABASE_URL';
  static const supabaseAnonKey = '$ANON_KEY';
  static const aiProxyUrl = '\`$supabaseUrl/functions/v1/ai_proxy';
}
"@
    
    $envContent | Out-File -FilePath "frontend_flutter\lib\env\env.g.dart" -Encoding UTF8 -NoNewline
    
    Push-Location frontend_flutter
    flutter pub get | Out-Null
    Write-Host "   Lancement dev server..." -ForegroundColor Gray
    Start-Process cmd -ArgumentList "/k flutter run -d web-server --web-port 5173 --web-hostname 0.0.0.0"
    Pop-Location
    
    Write-Host "   Flutter OK" -ForegroundColor Green
} else {
    Write-Host "   [WARN] Dossier frontend_flutter manquant" -ForegroundColor Yellow
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  OASIS 2026 - READY!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Ouvre : http://localhost:5173`n" -ForegroundColor Cyan
Write-Host "Login : demo@oasis.local" -ForegroundColor White
Write-Host "Pass  : oasis1234`n" -ForegroundColor White

Write-Host "Supabase Studio : http://localhost:54323" -ForegroundColor Gray
Write-Host "API URL         : $SUPABASE_URL`n" -ForegroundColor Gray

Write-Host "Appuie sur Ctrl+F5 dans ton navigateur`n" -ForegroundColor Yellow
