# Wrapper to run AI service from repo root
param(
  [switch]$MockAI,
  [int]$Port = 8085,
  [string]$Env = "development",
  [string]$Cors = ""
)

$script = Join-Path $PSScriptRoot 'ai_service\run.ps1'
if (-not (Test-Path $script)) {
  Write-Host "ai_service/run.ps1 introuvable. Assurez-vous d'être à la racine du repo." -ForegroundColor Red
  exit 1
}

# Forward all named parameters to the inner script
& $script @PSBoundParameters