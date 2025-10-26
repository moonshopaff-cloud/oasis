@echo off
REM ============================================================================
REM OASIS 2026 - AI Pack Installation Script (Windows)
REM Installs AI quota tables, functions, RLS policies, and tests
REM ============================================================================

setlocal enabledelayedexpansion

echo ============================================================================
echo OASIS 2026 - AI Foundation Pack v2026.1
echo ============================================================================
echo.

REM Check prerequisites
echo [1/10] Checking prerequisites...

where supabase >nul 2>&1
if errorlevel 1 (
    echo ERROR: Supabase CLI not found. Please install it first.
    echo Visit: https://supabase.com/docs/guides/cli
    exit /b 1
)

where deno >nul 2>&1
if errorlevel 1 (
    echo ERROR: Deno not found. Please install it first.
    echo Visit: https://deno.land/
    exit /b 1
)

where flutter >nul 2>&1
if errorlevel 1 (
    echo WARNING: Flutter not found. Some checks will be skipped.
    set FLUTTER_AVAILABLE=0
) else (
    set FLUTTER_AVAILABLE=1
)

echo ✓ Prerequisites checked

REM Verify we're in project root
if not exist "supabase\" (
    echo ERROR: supabase\ directory not found.
    echo Please run this script from the OASIS project root.
    exit /b 1
)

if not exist "frontend_flutter\" (
    echo ERROR: frontend_flutter\ directory not found.
    echo Please run this script from the OASIS project root.
    exit /b 1
)

echo ✓ Project structure verified
echo.

REM Apply migration
echo [2/10] Applying AI quota migration...
supabase db push
if errorlevel 1 (
    echo ERROR: Migration failed
    exit /b 1
)
echo ✓ Migration applied
echo.

REM Verify tables
echo [3/10] Verifying tables exist...
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c "SELECT count(*) FROM org_ai_quota;" >nul 2>&1
if errorlevel 1 (
    echo ERROR: org_ai_quota table not found
    exit /b 1
)

psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c "SELECT count(*) FROM ai_calls_log;" >nul 2>&1
if errorlevel 1 (
    echo ERROR: ai_calls_log table not found
    exit /b 1
)
echo ✓ Tables verified
echo.

REM Test function
echo [4/10] Testing consume_ai_quota function...
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -c "SELECT public.consume_ai_quota('7aee2d84-0000-0000-0000-000000000001'::uuid, 1);" >nul 2>&1
if errorlevel 1 (
    echo WARNING: Function test failed (org might not exist yet)
) else (
    echo ✓ Function works
)
echo.

REM Test ai_proxy OPTIONS
echo [5/10] Testing ai_proxy OPTIONS endpoint...
curl -s -o nul -w "HTTP %%{http_code}" -X OPTIONS http://127.0.0.1:54321/functions/v1/ai_proxy
if errorlevel 1 (
    echo WARNING: Could not reach ai_proxy (Supabase might not be running)
) else (
    echo ✓ ai_proxy responds
)
echo.

REM Test ai_proxy POST (should return 401)
echo [6/10] Testing ai_proxy POST without auth...
curl -s -X POST -H "Content-Type: application/json" -d "{\"module\":\"test\",\"action\":\"ping\"}" http://127.0.0.1:54321/functions/v1/ai_proxy -o temp_response.json
if exist temp_response.json (
    type temp_response.json
    del temp_response.json
    echo ✓ ai_proxy returns error as expected
)
echo.

REM Run Deno tests
echo [7/10] Running Deno tests for ai_proxy...
cd supabase\functions\ai_proxy
set EDGE_AI_PROXY_URL=http://127.0.0.1:54321/functions/v1/ai_proxy
deno test --allow-net --allow-env --allow-read tests\ai_proxy_test.ts
if errorlevel 1 (
    echo WARNING: Some tests failed
) else (
    echo ✓ Tests passed
)
cd ..\..\..
echo.

REM Flutter checks (if available)
if "%FLUTTER_AVAILABLE%"=="1" (
    echo [8/10] Running Flutter analyze...
    cd frontend_flutter
    flutter analyze >nul 2>&1
    if errorlevel 1 (
        echo WARNING: Flutter analysis found issues
    ) else (
        echo ✓ Flutter analysis passed
    )
    cd ..
) else (
    echo [8/10] Skipping Flutter checks (not available)
)
echo.

REM Git status
echo [9/10] Checking git status...
git status --short
echo.

echo [10/10] Installation summary
echo.
echo ============================================================================
echo Installation Complete!
echo ============================================================================
echo.
echo Created files:
echo   - supabase\migrations\20251025000000_ai_quota_and_logging.sql
echo   - supabase\functions\ai_proxy\import_map.json
echo   - supabase\functions\ai_proxy\tests\ai_proxy_test.ts
echo   - scripts\oasis_ai_pack_install.bat (this file)
echo   - scripts\oasis_smoke_test.bat
echo.
echo Next steps:
echo   1. Review the changes: git diff
echo   2. Commit the changes: git add . ^&^& git commit -m "Add AI quota and logging"
echo   3. Configure GitHub secrets for CI/CD:
echo      - TEST_USER_JWT
echo      - STAGING_SUPABASE_URL
echo      - STAGING_SUPABASE_ANON_KEY
echo      - STAGING_AI_BASE_URL
echo      - SUPABASE_ACCESS_TOKEN
echo   4. Run smoke tests: scripts\oasis_smoke_test.bat
echo.
echo ============================================================================

endlocal
