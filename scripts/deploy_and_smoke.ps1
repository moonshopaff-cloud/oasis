<#
Deploy Edge Functions and run HTTP smoke tests
Usage:
  powershell -ExecutionPolicy Bypass -File .\scripts\deploy_and_smoke.ps1 -EnvFile ".env.staging"
#>
param(
  [string]$EnvFile = ".env",
  [string]$EdgeDir = "edge/functions",
  [string]$SupabaseUrl = $null,
  [string]$AIServiceUrl = $null
)

function Fail([string]$msg) { Write-Error $msg; exit 1 }

if (-not (Test-Path $EnvFile)) { Fail "Env file $EnvFile not found." }

# load env
Get-Content $EnvFile | ForEach-Object {
  if ($_ -match '^\s*#') { return }
  if ($_ -match '^\s*$') { return }
  $parts = $_ -split '=', 2
  if ($parts.Length -eq 2) {
    $k = $parts[0].Trim()
    $v = $parts[1].Trim().Trim('"')
    Set-Item -Path env:$k -Value $v
  }
}

if (-not $SupabaseUrl) { $SupabaseUrl = $env:SUPABASE_URL }
if (-not $SupabaseUrl) { Fail 'SUPABASE_URL not set in env or via -SupabaseUrl' }

if (-not $AIServiceUrl) { $AIServiceUrl = $env:AI_SERVICE_URL }
if ($AIServiceUrl) { Write-Output "AI service URL: $AIServiceUrl" }

Write-Output "Deploying Edge Functions from $EdgeDir"
& supabase functions deploy --project-dir $EdgeDir
if ($LASTEXITCODE -ne 0) { Fail "Functions deploy failed (exit $LASTEXITCODE)." }
Write-Output "Functions deployed"

# Smoke test endpoints
$endpoints = @(
  @{ path = 'list_modules'; query = 'category=Commerce%20et%20Vente' },
  @{ path = 'cart_pricing'; query = $null },
  @{ path = 'checkout_modules'; query = $null },
  @{ path = 'ai_core'; query = $null },
  @{ path = 'export_user_data'; query = $null },
  @{ path = 'delete_user_data'; query = $null },
  @{ path = 'export_invoice_pdf'; query = $null }
)

foreach ($e in $endpoints) {
  $url = "$SupabaseUrl/functions/v1/$($e.path)"
  if ($e.query) { $url = "$url?$($e.query)" }
  Write-Output "Testing $url"
  try {
    $resp = Invoke-WebRequest -Uri $url -Method GET -UseBasicParsing -ErrorAction Stop
    if ($resp.StatusCode -ge 200 -and $resp.StatusCode -lt 300) {
      Write-Output "OK: $($e.path) (HTTP $($resp.StatusCode))"
    } else {
      Write-Warning "Smoke test non-2xx for $($e.path): HTTP $($resp.StatusCode)"
    }
  } catch {
    Write-Warning ("Smoke test failed for {0}: {1}" -f $($e.path), $_.Exception.Message)
  }
}

# AI service health check (optional)
if ($AIServiceUrl) {
  $healthUrl = "$AIServiceUrl/api/health"
  Write-Output "Checking AI service health at $healthUrl"
  try {
    $resp = Invoke-WebRequest -Uri $healthUrl -Method GET -UseBasicParsing -ErrorAction Stop
    if ($resp.StatusCode -ge 200 -and $resp.StatusCode -lt 300) {
      Write-Output "AI service healthy (HTTP $($resp.StatusCode))"
    } else {
      Write-Warning "AI service returned non-2xx: HTTP $($resp.StatusCode)"
    }
  } catch {
    Write-Warning ("AI health check failed: {0}" -f $_.Exception.Message)
  }
} else {
  Write-Output "AI_SERVICE_URL not set; skipping AI health check."
}

Write-Output "Deploy + smoke tests completed (check warnings)."
