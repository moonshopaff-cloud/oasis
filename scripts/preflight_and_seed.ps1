<#
Preflight and Seed script for Oasis project
- Verifies presence of required environment variables / .env file
- Runs supabase migrations
- Runs the seed migration for demo users
- Performs smoke checks (demo users, modules_installed)

Usage:
  powershell -ExecutionPolicy Bypass -File .\scripts\preflight_and_seed.ps1 -EnvFile ".env.staging"
#>
param(
    [string]$EnvFile = ".env",
    [string]$SupabaseDir = "supabase",
    [string]$ProjectDir = "."
)

function Fail([string]$msg) {
    Write-Error $msg
    exit 1
}

# 1. Check env file
if (-not (Test-Path $EnvFile)) {
    Fail "Env file '$EnvFile' not found. Create it or pass a valid path using -EnvFile."
}
Write-Output "Found env file: $EnvFile"

# 2. Load env file into session (basic parsing of KEY=VALUE)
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

# 3. Basic required vars
$required = @('SUPABASE_URL','SUPABASE_SERVICE_ROLE_KEY')
$missing = @()
foreach ($r in $required) {
    if (-not (Get-ChildItem env: | Where-Object { $_.Name -eq $r })) { $missing += $r }
}
if ($missing.Count -gt 0) {
    Fail "Missing required environment variables: $($missing -join ', '). Please set them in $EnvFile or GitHub secrets."
}
Write-Output "Required environment variables present"

# 3b. AI license check: if OASIS_ENV indicates production, ensure license secret is set
$envName = $env:OASIS_ENV
if (-not $envName) { $envName = $env:ENV }
if ($envName) { $envName = $envName.ToLower() }
if ($envName -eq 'production' -or $envName -eq 'prod') {
    if (-not (Get-ChildItem env: | Where-Object { $_.Name -eq 'OASIS_AI_LICENSE_SECRET' })) {
        Fail "OASIS_ENV=production but OASIS_AI_LICENSE_SECRET is not set. Aborting preflight."
    }
    Write-Output "OASIS_AI_LICENSE_SECRET present for production environment"
} else {
    if (Get-ChildItem env: | Where-Object { $_.Name -eq 'OASIS_AI_LICENSE_SECRET' }) {
        Write-Output "OASIS_AI_LICENSE_SECRET is present (non-production)."
    } else {
        Write-Warning "OASIS_AI_LICENSE_SECRET not set; ai_service will run with development fallback."
    }
}

# 3c. Warn if Flutter simulation is explicitly enabled in the env file
if (Get-ChildItem env: | Where-Object { $_.Name -eq 'FLUTTER_SIMULATE_SUPABASE' }) {
    if ($env:FLUTTER_SIMULATE_SUPABASE -eq 'true' -or $env:FLUTTER_SIMULATE_SUPABASE -eq '1') {
        Write-Warning "FLUTTER_SIMULATE_SUPABASE is enabled in env. This will make the Flutter frontend run in simulated mode."
    }
}

# 4. Run migrations
Write-Output "Running Supabase migrations..."
& supabase migration up --env-file $EnvFile --project-dir $SupabaseDir
if ($LASTEXITCODE -ne 0) { Fail "Supabase migrations failed (exit $LASTEXITCODE)." }
Write-Output "Migrations applied"

# 5. Run seed migration (our new migration file will be applied by migration up; optionally you can run it directly using psql)
# If you need to apply a specific migration file instead of relying on migration order, you can run it with psql.

# 6. Smoke checks using psql (require PG connection string in env: PG_CONN)
if (-not (Get-ChildItem env: | Where-Object { $_.Name -eq 'PG_CONN' })) {
    Write-Warning "PG_CONN not set; skipping direct DB smoke checks. You can set PG_CONN to run validations."
    exit 0
}

Write-Output "Running smoke checks against DB..."
$queries = @(
@"
SELECT count(*) FROM auth.users WHERE email IN ('demo1@oasis.app','demo2@oasis.app');
"@,
@"
SELECT o.id, o.name, (SELECT count(*) FROM public.modules_installed mi WHERE mi.company_id = o.id AND mi.is_active = true) as active_modules
FROM public.organisations o
WHERE o.id IN ('00000000-0000-0000-0000-000000000001'::uuid,'00000000-0000-0000-0000-000000000002'::uuid);
"@
)

foreach ($q in $queries) {
    Write-Output "Executing query: $q"
    & psql $env:PG_CONN -c $q
    if ($LASTEXITCODE -ne 0) { Fail "psql query failed (exit $LASTEXITCODE)." }
}

Write-Output "Preflight and smoke checks completed successfully."
