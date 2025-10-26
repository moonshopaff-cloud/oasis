# OASIS 2026 - Fix & Run (Full Local Bringup)
$ErrorActionPreference = "Continue"
$Host.UI.RawUI.WindowTitle = "OASIS 2026 - Fix & Run"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  OASIS 2026 - Full Local Bringup" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# [1/10] Detection Supabase
Write-Host "[1/10] Detection Supabase local..." -ForegroundColor Yellow
$SUPABASE_URL = "http://127.0.0.1:8000"
Write-Host "   API: $SUPABASE_URL" -ForegroundColor Gray

# [2/10] Lecture des cles
Write-Host "`n[2/10] Lecture des cles Supabase..." -ForegroundColor Yellow
Write-Host "   Ouvre Supabase Studio : http://localhost:54323" -ForegroundColor Gray
Write-Host "   Va dans Settings > API`n" -ForegroundColor Gray

if (-not $env:SUPABASE_ANON_KEY) {
    $env:SUPABASE_ANON_KEY = Read-Host "  ANON KEY (colle ta cle)"
}
if (-not $env:SUPABASE_SERVICE_ROLE) {
    $env:SUPABASE_SERVICE_ROLE = Read-Host "  SERVICE ROLE KEY (colle ta cle)"
}

# [3/10] Demarrage Supabase
Write-Host "`n[3/10] Demarrage Supabase..." -ForegroundColor Yellow
Get-Process -Name python,dart -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
supabase start
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERR] Supabase start a echoue" -ForegroundColor Red
    pause
    exit 1
}

# [4/10] Push migrations
Write-Host "`n[4/10] Push migrations..." -ForegroundColor Yellow
supabase db push --include-all
if ($LASTEXITCODE -ne 0) {
    Write-Host "[WARN] db push a echoue - continuer quand meme" -ForegroundColor Yellow
}

# [5/10] Creation user demo
Write-Host "`n[5/10] Creation user demo..." -ForegroundColor Yellow
$TEST_EMAIL = "demo@oasis.local"
$TEST_PASSWORD = "oasis1234"

$userBody = @{
    email = $TEST_EMAIL
    password = $TEST_PASSWORD
    email_confirm = $true
} | ConvertTo-Json

$headers = @{
    "apikey" = $env:SUPABASE_SERVICE_ROLE
    "Authorization" = "Bearer $($env:SUPABASE_SERVICE_ROLE)"
    "Content-Type" = "application/json"
}

try {
    $userResponse = Invoke-RestMethod -Uri "$SUPABASE_URL/auth/v1/admin/users" -Method Post -Headers $headers -Body $userBody
    $USER_ID = $userResponse.id
} catch {
    Write-Host "   User existe deja, recuperation..." -ForegroundColor Gray
    $usersResponse = Invoke-RestMethod -Uri "$SUPABASE_URL/auth/v1/admin/users" -Method Get -Headers $headers
    $USER_ID = $usersResponse.users[0].id
}

if (-not $USER_ID) {
    Write-Host "[ERR] USER_ID introuvable" -ForegroundColor Red
    pause
    exit 1
}
Write-Host "   USER_ID=$USER_ID" -ForegroundColor Green

# [6/10] Seed ORG + modules
Write-Host "`n[6/10] Seed ORG + modules..." -ForegroundColor Yellow
$ORG_ID = "7aee2d84-0000-0000-0000-000000000001"
$ORG_NAME = "Demo Org"

$queries = @(
    "insert into public.orgs (id,name) values ('$ORG_ID','$ORG_NAME') on conflict (id) do nothing;",
    "insert into public.org_modules (org_id,module_code,is_active) values ('$ORG_ID','crm_core',true),('$ORG_ID','stock_core',true),('$ORG_ID','workflow_core',true),('$ORG_ID','ia_generic_rag',true) on conflict (org_id,module_code) do update set is_active=excluded.is_active;",
    "insert into public.org_ai_quota (org_id,monthly_quota,used_this_month) values ('$ORG_ID',5000,0) on conflict (org_id) do nothing;",
    "insert into public.org_members (org_id,user_id,role,status) values ('$ORG_ID','$USER_ID','owner','active') on conflict (org_id,user_id) do update set role='owner',status='active';"
)

foreach ($query in $queries) {
    psql "postgresql://postgres:postgres@localhost:54322/postgres" -c $query
}

# [7/10] Demarrage Edge Functions
Write-Host "`n[7/10] Demarrage Edge Functions (ai_proxy)..." -ForegroundColor Yellow
$env:AI_BASE_URL = "http://localhost:8000"
$env:IA_FEATURE_ENABLED = "true"
$env:CORS_ALLOW_ORIGIN = "http://localhost:5173"
Start-Process cmd -ArgumentList "/k supabase functions serve"
Start-Sleep -Seconds 3

# [8/10] Generation environnement Flutter
Write-Host "`n[8/10] Generation environnement Flutter..." -ForegroundColor Yellow
if (-not (Test-Path "frontend_flutter")) {
    Write-Host "[WARN] Dossier frontend_flutter manquant" -ForegroundColor Yellow
    goto post
}

New-Item -ItemType Directory -Path "frontend_flutter\lib\env" -Force | Out-Null

$envContent = @"
// AUTO-GENERATED local env
class Env {
  static const supabaseUrl = '$SUPABASE_URL';
  static const supabaseAnonKey = '$($env:SUPABASE_ANON_KEY)';
  static const aiProxyUrl = '\`$supabaseUrl/functions/v1/ai_proxy';
}
"@

$envContent | Out-File -FilePath "frontend_flutter\lib\env\env.g.dart" -Encoding UTF8

# [9/10] Demarrage Flutter dev server
Write-Host "`n[9/10] Demarrage Flutter dev server..." -ForegroundColor Yellow
Push-Location frontend_flutter
flutter pub get
Start-Process cmd -ArgumentList "/k flutter run -d web-server --web-port 5173 --web-hostname 0.0.0.0"
Pop-Location

:post
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  OASIS 2026 - PRET !" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "[10/10] Ouvre : http://localhost:5173`n" -ForegroundColor Cyan
Write-Host "   Login : demo@oasis.local" -ForegroundColor White
Write-Host "   Pass  : oasis1234`n" -ForegroundColor White
Write-Host "   Supabase    : $SUPABASE_URL" -ForegroundColor Gray
Write-Host "   Studio      : http://localhost:54323" -ForegroundColor Gray
Write-Host "   Functions   : http://localhost:54321/functions/v1`n" -ForegroundColor Gray
Write-Host "Fais Ctrl+F5 dans ton navigateur`n" -ForegroundColor Yellow

pause
