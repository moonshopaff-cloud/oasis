param(
  [string]$SupabaseUrl = "http://127.0.0.1:8000",
  [string]$SupabaseAnonKey = "",
  [string]$AiBaseUrl = "http://localhost:8085",
  [switch]$StartSupabase,
  [switch]$MockAI
)

Write-Host "=== Oasis local runner (Windows) ===" -ForegroundColor Cyan
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $root

# 1) Optionally start Supabase
if ($StartSupabase) {
  Write-Host "[1/4] Starting Supabase (optional)" -ForegroundColor Yellow
  try {
    supabase status | Out-Null
  } catch {
    Write-Host "Supabase CLI not found. Install from https://supabase.com/docs/guides/cli" -ForegroundColor Red
  }
  supabase start
}

# 2) Start AI service (FastAPI)
Write-Host "[2/4] Starting AI service (FastAPI)" -ForegroundColor Yellow
$aiDir = Join-Path $repo "ai_service"
Push-Location $aiDir

# Ensure Python deps
python -V | Out-Null
if ($LASTEXITCODE -ne 0) {
  Write-Host "Python not found in PATH. Please install Python 3.11+" -ForegroundColor Red
  Pop-Location; exit 1
}

Write-Host "Installing ai_service requirements..." -ForegroundColor Gray
python -m pip install -r requirements.txt | Out-Null

# Optional heavy deps (skip by default)
if (-not $MockAI) {
  # If no model file, switch to mock automatically
  $modelPath = Join-Path $aiDir "models\model.gguf"
  if (-not (Test-Path $modelPath)) {
    $MockAI = $true
  }
}

if ($MockAI) {
  $env:OASIS_AI_LLM_MOCK = "1"
  Write-Host "AI LLM mock mode enabled (no GGUF model found)" -ForegroundColor DarkYellow
}

# Start uvicorn in a new window
$uvicornCmd = "uvicorn app:app --host 0.0.0.0 --port 8085"
Write-Host "Launching: $uvicornCmd" -ForegroundColor Gray
Start-Process powershell -ArgumentList "-NoExit", "-Command", $uvicornCmd | Out-Null
Pop-Location

# 3) Start Flutter (Web)
Write-Host "[3/4] Starting Flutter Web" -ForegroundColor Yellow
$frontendDir = Join-Path $repo "frontend_flutter"
Push-Location $frontendDir

if ([string]::IsNullOrWhiteSpace($SupabaseAnonKey)) {
  Write-Host "No SUPABASE_ANON_KEY provided. Provide with -SupabaseAnonKey or set in script." -ForegroundColor Yellow
}

flutter pub get | Out-Null

$flutterCmd = @(
  "flutter run -d chrome",
  "--dart-define=SUPABASE_URL=$SupabaseUrl",
  "--dart-define=SUPABASE_ANON_KEY=$SupabaseAnonKey",
  "--dart-define=OASIS_AI_BASE_URL=$AiBaseUrl"
) -join " "

Write-Host "Launching: $flutterCmd" -ForegroundColor Gray
Start-Process powershell -ArgumentList "-NoExit", "-Command", $flutterCmd | Out-Null
Pop-Location

# 4) Quick tips
Write-Host "[4/4] Tips:" -ForegroundColor Yellow
Write-Host "- If Flutter can't reach Supabase, verify supabase status and URL/keys" -ForegroundColor Gray
Write-Host "- AI service health: curl $AiBaseUrl/api/health" -ForegroundColor Gray
Write-Host "- Stop processes from the opened windows" -ForegroundColor Gray
