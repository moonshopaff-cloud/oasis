# Quick runner for ai_service on Windows
param(
  [switch]$MockAI,
  [int]$Port = 8085,
  [string]$Env = "development",
  [string]$Cors = ""
)

Write-Host "=== ai_service runner ===" -ForegroundColor Cyan
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $here

python -V | Out-Null
if ($LASTEXITCODE -ne 0) {
  Write-Host "Python not found. Please install Python 3.11+" -ForegroundColor Red
  Pop-Location; exit 1
}

Write-Host "Installing requirements..." -ForegroundColor Gray
python -m pip install -r requirements.txt | Out-Null

# Auto-enable mock if no model and not explicitly disabled
$model = Join-Path $here "models\model.gguf"
if ($MockAI -or -not (Test-Path $model)) {
  $env:OASIS_AI_LLM_MOCK = "1"
  Write-Host "Mock mode enabled (no GGUF model present)." -ForegroundColor DarkYellow
}

# Environment (dev/prod) and CORS for production
$env:OASIS_ENV = $Env
if ($Env -match '^(prod|production)$') {
  if ($Cors) {
    $env:OASIS_AI_CORS = $Cors
    Write-Host "CORS origins set for production: $Cors" -ForegroundColor Gray
  } else {
    Write-Host "WARNING: Production env without explicit CORS origins. Set -Cors 'https://app.example.com,https://admin.example.com' if needed." -ForegroundColor Yellow
  }
}

$cmd = "uvicorn app:app --host 0.0.0.0 --port $Port"
Write-Host "Starting: $cmd" -ForegroundColor Gray
Invoke-Expression $cmd

Pop-Location
