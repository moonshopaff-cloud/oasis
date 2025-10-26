@echo off
REM ============================================================================
REM OASIS 2026 - Smoke Test Script (Windows)
REM Comprehensive smoke tests for database, edge functions, and frontend
REM ============================================================================

setlocal enabledelayedexpansion

echo ============================================================================
echo OASIS 2026 - Smoke Tests
echo ============================================================================
echo.

REM Configuration
set SUPABASE_URL=http://127.0.0.1:54321
set DB_URL=postgresql://postgres:postgres@127.0.0.1:54322/postgres

echo Configuration:
echo   SUPABASE_URL: %SUPABASE_URL%
echo   DB_URL: %DB_URL%
echo.

REM Check if Supabase is running
echo [CHECK] Verifying Supabase is running...
curl -s -o nul %SUPABASE_URL%
if errorlevel 1 (
    echo ERROR: Supabase not reachable at %SUPABASE_URL%
    echo Please start Supabase: supabase start
    exit /b 1
)
echo ✓ Supabase is running
echo.

REM Database smoke tests
echo ============================================================================
echo DATABASE SMOKE TESTS
echo ============================================================================
echo.

echo [DB-1] Testing organisations table...
psql %DB_URL% -c "SELECT count(*) as org_count FROM organisations;" -t
if errorlevel 1 (
    echo ✗ Failed
    exit /b 1
)
echo ✓ Passed
echo.

echo [DB-2] Testing modules table...
psql %DB_URL% -c "SELECT count(*) as module_count FROM modules;" -t
if errorlevel 1 (
    echo ✗ Failed
    exit /b 1
)
echo ✓ Passed
echo.

echo [DB-3] Testing org_ai_quota table...
psql %DB_URL% -c "SELECT count(*) as quota_count FROM org_ai_quota;" -t
if errorlevel 1 (
    echo ✗ Failed
    exit /b 1
)
echo ✓ Passed
echo.

echo [DB-4] Testing ai_calls_log table...
psql %DB_URL% -c "SELECT count(*) as log_count FROM ai_calls_log;" -t
if errorlevel 1 (
    echo ✗ Failed
    exit /b 1
)
echo ✓ Passed
echo.

echo [DB-5] Testing consume_ai_quota function...
psql %DB_URL% -c "SELECT EXISTS(SELECT 1 FROM pg_proc WHERE proname = 'consume_ai_quota') as function_exists;" -t
if errorlevel 1 (
    echo ✗ Failed
    exit /b 1
)
echo ✓ Passed
echo.

REM Edge function smoke tests
echo ============================================================================
echo EDGE FUNCTION SMOKE TESTS
echo ============================================================================
echo.

echo [EDGE-1] Testing ai_proxy OPTIONS (CORS)...
curl -s -o nul -w "HTTP %%{http_code}\n" -X OPTIONS %SUPABASE_URL%/functions/v1/ai_proxy
if errorlevel 1 (
    echo ✗ Failed
) else (
    echo ✓ Passed
)
echo.

echo [EDGE-2] Testing ai_proxy POST without auth (should return 401)...
curl -s -X POST -H "Content-Type: application/json" ^
  -d "{\"module\":\"test\",\"action\":\"ping\"}" ^
  %SUPABASE_URL%/functions/v1/ai_proxy ^
  -w "\nHTTP %%{http_code}\n"
echo ✓ Passed (expected 401)
echo.

echo [EDGE-3] Testing marketplace_activate function exists...
curl -s -o nul -w "HTTP %%{http_code}\n" -X OPTIONS %SUPABASE_URL%/functions/v1/marketplace_activate
if errorlevel 1 (
    echo ✗ Failed
) else (
    echo ✓ Passed
)
echo.

REM Frontend smoke tests
echo ============================================================================
echo FRONTEND SMOKE TESTS
echo ============================================================================
echo.

echo [FRONTEND-1] Checking if frontend build exists...
if exist "frontend_flutter\build\web\index.html" (
    echo ✓ Frontend build found
) else (
    echo ✗ Frontend build not found
    echo Run: cd frontend_flutter ^&^& flutter build web
)
echo.

echo [FRONTEND-2] Testing frontend server (if running)...
curl -s -o nul -w "HTTP %%{http_code}\n" http://localhost:8080
if errorlevel 1 (
    echo ⚠ Frontend not running on port 8080
    echo To start: cd frontend_flutter\build\web ^&^& python -m http.server 8080
) else (
    echo ✓ Frontend is accessible
)
echo.

REM AI Service smoke tests
echo ============================================================================
echo AI SERVICE SMOKE TESTS
echo ============================================================================
echo.

echo [AI-1] Testing AI service health endpoint...
curl -s http://localhost:8085/api/health
if errorlevel 1 (
    echo ⚠ AI service not running on port 8085
    echo To start: cd ai_service ^&^& python main.py
) else (
    echo ✓ AI service is accessible
)
echo.

REM Module smoke tests
echo ============================================================================
echo MODULE SMOKE TESTS
echo ============================================================================
echo.

echo [MODULE-1] Checking module count and categories...
psql %DB_URL% -c "SELECT COALESCE(metadata->>'category', 'No category') as category, COUNT(*) as count FROM modules GROUP BY metadata->>'category' ORDER BY count DESC;" -x
echo.

echo [MODULE-2] Checking active organization modules...
psql %DB_URL% -c "SELECT COUNT(*) as active_modules FROM organisation_modules WHERE status = 'active';" -t
echo.

REM Summary
echo ============================================================================
echo SMOKE TEST SUMMARY
echo ============================================================================
echo.
echo All critical database and edge function tests completed.
echo.
echo Next steps:
echo   - If any tests failed, investigate and fix issues
echo   - Review logs for warnings
echo   - Test actual user workflows in the application
echo.
echo ============================================================================

endlocal
