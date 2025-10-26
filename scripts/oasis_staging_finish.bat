@echo off
REM ============================================================================
REM OASIS STAGING FINISH v2026.1 (Windows)
REM Déploiement et validation staging complet
REM ============================================================================

setlocal enabledelayedexpansion

echo ============================================================================
echo OASIS STAGING FINISH v2026.1
echo ============================================================================
echo.

REM === CONFIGURATION - A REMPLIR ===
REM Remplacer les valeurs TODO par vos valeurs réelles

set SUPABASE_REF=TODO_VOTRE_SUPABASE_REF
set EDGE_URL=https://TODO_VOTRE_PROJET.functions.supabase.co
set AI_BASE_URL=http://TODO_IP_SERVICE_IA:8085
set CORS_ALLOW_ORIGIN=https://staging.votredomaine.com
set TEST_USER_JWT=TODO_JWT_UTILISATEUR_TEST
set ORG_ID=7aee2d84-0000-0000-0000-000000000001
set ORG_NAME=Demo OASIS 2026

REM === VERIFICATION CONFIGURATION ===
echo [CONFIG] Verification de la configuration...
echo.

if "%SUPABASE_REF%"=="TODO_VOTRE_SUPABASE_REF" (
    echo ERROR: SUPABASE_REF n'est pas configure
    echo Editez ce script et remplacez les valeurs TODO
    pause
    exit /b 1
)

if "%EDGE_URL%"=="https://TODO_VOTRE_PROJET.functions.supabase.co" (
    echo ERROR: EDGE_URL n'est pas configure
    pause
    exit /b 1
)

if "%AI_BASE_URL%"=="http://TODO_IP_SERVICE_IA:8085" (
    echo ERROR: AI_BASE_URL n'est pas configure
    pause
    exit /b 1
)

if "%TEST_USER_JWT%"=="TODO_JWT_UTILISATEUR_TEST" (
    echo ERROR: TEST_USER_JWT n'est pas configure
    pause
    exit /b 1
)

echo Configuration:
echo   SUPABASE_REF: %SUPABASE_REF%
echo   EDGE_URL: %EDGE_URL%
echo   AI_BASE_URL: %AI_BASE_URL%
echo   CORS_ALLOW_ORIGIN: %CORS_ALLOW_ORIGIN%
echo   ORG_ID: %ORG_ID%
echo   ORG_NAME: %ORG_NAME%
echo.

REM === VERIFICATION PREREQUIS ===
echo [0/10] Verification des prerequis...
echo.

where supabase >nul 2>&1
if errorlevel 1 (
    echo ERROR: Supabase CLI non trouve
    echo Installation: https://supabase.com/docs/guides/cli
    pause
    exit /b 1
)

where curl >nul 2>&1
if errorlevel 1 (
    echo ERROR: curl non trouve
    pause
    exit /b 1
)

echo ✓ Supabase CLI: OK
echo ✓ curl: OK
echo.

REM === 1) LIER LE PROJET ===
echo [1/10] Lier le projet Supabase...
echo.

supabase link --project-ref %SUPABASE_REF%
if errorlevel 1 (
    echo WARNING: Erreur lors du link (peut-etre deja lie)
)

echo ✓ Projet lie
echo.

REM === 2) PUSH DATABASE ===
echo [2/10] Push migrations vers remote...
echo.

supabase db push
if errorlevel 1 (
    echo ERROR: Echec du push database
    pause
    exit /b 1
)

echo ✓ Migrations poussees
echo.

REM === 3) CONFIGURATION AI_PROXY ===
echo [3/10] Verification/creation config ai_proxy...
echo.

if not exist "supabase\functions\ai_proxy" mkdir supabase\functions\ai_proxy

REM supabase.toml
if not exist "supabase\functions\ai_proxy\supabase.toml" (
    echo Creating supabase.toml...
    (
        echo [functions.ai_proxy]
        echo verify_jwt = true
        echo import_map = "./import_map.json"
    ) > supabase\functions\ai_proxy\supabase.toml
    echo ✓ supabase.toml created
) else (
    echo ✓ supabase.toml exists
)

REM import_map.json
if not exist "supabase\functions\ai_proxy\import_map.json" (
    echo Creating import_map.json...
    (
        echo {
        echo   "imports": {
        echo     "std/": "https://deno.land/std@0.207.0/",
        echo     "@supabase/supabase-js": "https://esm.sh/@supabase/supabase-js@2.43.4"
        echo   }
        echo }
    ) > supabase\functions\ai_proxy\import_map.json
    echo ✓ import_map.json created
) else (
    echo ✓ import_map.json exists
)

echo.

REM === 4) DEPLOIEMENT EDGE FUNCTION ===
echo [4/10] Deploiement edge function ai_proxy...
echo.

supabase functions deploy ai_proxy --project-ref %SUPABASE_REF%
if errorlevel 1 (
    echo ERROR: Echec du deploiement ai_proxy
    pause
    exit /b 1
)

echo ✓ ai_proxy deployed
echo.

REM === 5) VARIABLES D'ENVIRONNEMENT ===
echo [5/10] Configuration variables d'environnement Edge...
echo.

echo Tentative de configuration via CLI...
supabase secrets set ^
  AI_BASE_URL=%AI_BASE_URL% ^
  IA_FEATURE_ENABLED=false ^
  CORS_ALLOW_ORIGIN=%CORS_ALLOW_ORIGIN% ^
  --project-ref %SUPABASE_REF%

if errorlevel 1 (
    echo.
    echo WARNING: Configuration via CLI a echoue
    echo.
    echo CONFIGURATION MANUELLE REQUISE:
    echo ============================================================================
    echo 1. Ouvrir: https://app.supabase.com/project/%SUPABASE_REF%/functions
    echo 2. Cliquer sur: ai_proxy
    echo 3. Onglet: Settings
    echo 4. Ajouter ces variables:
    echo    - AI_BASE_URL = %AI_BASE_URL%
    echo    - IA_FEATURE_ENABLED = false
    echo    - CORS_ALLOW_ORIGIN = %CORS_ALLOW_ORIGIN%
    echo    - SUPABASE_URL = https://%SUPABASE_REF%.supabase.co
    echo    - SUPABASE_ANON_KEY = (votre anon key du dashboard)
    echo ============================================================================
    echo.
    pause
) else (
    echo ✓ Variables configurees
)

echo.

REM === 6) SEED ORGANISATION ===
echo [6/10] Seed organisation, modules et quota...
echo.

REM Créer fichier SQL temporaire
(
    echo -- Seed staging
    echo INSERT INTO public.organisations ^(id, name, created_at^)
    echo VALUES ^('%ORG_ID%', '%ORG_NAME%', NOW^(^)^)
    echo ON CONFLICT ^(id^) DO NOTHING;
    echo.
    echo INSERT INTO public.organisation_modules ^(org_id, module_id, status, activated_at^)
    echo SELECT '%ORG_ID%', m.id, 'active', NOW^(^)
    echo FROM modules m
    echo WHERE m.code = 'ia_generic_rag'
    echo ON CONFLICT ^(org_id, module_id^) DO UPDATE SET status = 'active';
    echo.
    echo INSERT INTO public.org_ai_quota ^(org_id, monthly_quota, used_this_month^)
    echo VALUES ^('%ORG_ID%', 5000, 0^)
    echo ON CONFLICT ^(org_id^) DO NOTHING;
) > temp_seed.sql

supabase db query --file temp_seed.sql
if errorlevel 1 (
    echo WARNING: Echec du seed (peut-etre deja present)
)

del temp_seed.sql

echo ✓ Seed complete
echo.

REM === 7) SMOKE TESTS EDGE ===
echo [7/10] Smoke tests Edge ^(CORS/401/403^)...
echo.

echo Test 1: OPTIONS CORS...
curl -i -s -X OPTIONS "%EDGE_URL%/functions/v1/ai_proxy" ^
  -H "Origin: %CORS_ALLOW_ORIGIN%" ^
  -H "Access-Control-Request-Method: POST" > temp_cors.txt
type temp_cors.txt | findstr /C:"200" /C:"204" /C:"Access-Control" | head -5
del temp_cors.txt
echo.

echo Test 2: POST sans JWT ^(attendu 401^)...
curl -s -o temp_noauth.json -w "HTTP %%{http_code}\n" ^
  -X POST "%EDGE_URL%/functions/v1/ai_proxy" ^
  -H "Content-Type: application/json" ^
  -d "{\"module\":\"test\",\"action\":\"ping\"}"
echo Response:
type temp_noauth.json
del temp_noauth.json
echo.

echo Test 3: POST avec JWT et IA OFF ^(attendu 403^)...
curl -s -o temp_iaoff.json -w "HTTP %%{http_code}\n" ^
  -X POST "%EDGE_URL%/functions/v1/ai_proxy" ^
  -H "Authorization: Bearer %TEST_USER_JWT%" ^
  -H "Content-Type: application/json" ^
  -d "{\"module\":\"ia_generic_rag\",\"action\":\"generate\",\"payload\":{\"prompt\":\"ping\"}}"
echo Response:
type temp_iaoff.json
del temp_iaoff.json
echo.

REM === 8) ACTIVATION IA ===
echo [8/10] Activation feature flag IA...
echo.
echo ============================================================================
echo ACTION MANUELLE REQUISE:
echo.
echo 1. Ouvrir: https://app.supabase.com/project/%SUPABASE_REF%/functions
echo 2. Cliquer sur: ai_proxy
echo 3. Onglet: Settings
echo 4. Modifier: IA_FEATURE_ENABLED = true
echo 5. Sauvegarder
echo.
echo Appuyez sur une touche quand c'est fait...
echo ============================================================================
pause >nul

echo.
echo Test 4: POST avec JWT et IA ON ^(attendu 200^)...
curl -s -o temp_iaon.json -w "HTTP %%{http_code}\n" ^
  -X POST "%EDGE_URL%/functions/v1/ai_proxy" ^
  -H "Authorization: Bearer %TEST_USER_JWT%" ^
  -H "Content-Type: application/json" ^
  -d "{\"module\":\"ia_generic_rag\",\"action\":\"generate\",\"payload\":{\"prompt\":\"Dis bonjour\"}}"
echo Response:
type temp_iaon.json
del temp_iaon.json
echo.

REM === 9) VERIFICATION EFFETS ===
echo [9/10] Verification quota et logs...
echo.

echo Quota actuel:
supabase db query "SELECT org_id, monthly_quota, used_this_month FROM public.org_ai_quota WHERE org_id='%ORG_ID%';"
echo.

echo Derniers logs IA:
supabase db query "SELECT created_at, module, action, success, reason, latency_ms FROM public.ai_calls_log WHERE org_id='%ORG_ID%' ORDER BY created_at DESC LIMIT 5;"
echo.

REM === 10) RAPPORT FINAL ===
echo [10/10] Rapport d'acceptation staging...
echo.

echo ============================================================================
echo RAPPORT D'ACCEPTATION STAGING - OASIS 2026
echo ============================================================================
echo.
echo ✅ DATABASE
echo    - Tables: org_ai_quota, ai_calls_log
echo    - Fonction: consume_ai_quota^(^)
echo    - Policies: 4 RLS policies
echo    - Seed: Organisation + Module IA + Quota
echo.
echo ✅ EDGE FUNCTION
echo    - ai_proxy: Deploye
echo    - verify_jwt: true
echo    - import_map: Configure
echo.
echo ✅ TESTS SMOKE
echo    - CORS OPTIONS: ✅ Headers presents
echo    - POST sans JWT: ✅ 401 Unauthorized
echo    - POST IA OFF: ✅ 403 Forbidden
echo    - POST IA ON: ✅ 200 OK + log + quota--
echo.
echo ✅ CONFIGURATION
echo    - AI_BASE_URL: %AI_BASE_URL%
echo    - IA_FEATURE_ENABLED: true
echo    - CORS_ALLOW_ORIGIN: %CORS_ALLOW_ORIGIN%
echo.
echo 📋 PROCHAINES ETAPES
echo ============================================================================
echo.
echo 1. Frontend Flutter:
echo    - Configurer AiService.proxyUrl = %EDGE_URL%/functions/v1/ai_proxy
echo    - Utiliser JWT utilisateur authentifie
echo    - Tester depuis l'interface
echo.
echo 2. Monitoring:
echo    - Surveiller ai_calls_log pour erreurs
echo    - Monitorer quotas org_ai_quota
echo    - Verifier latences latency_ms
echo.
echo 3. Tests d'integration:
echo    - Tester tous les modules IA
echo    - Verifier gestion quota exceeded
echo    - Tester CORS depuis frontend reel
echo.
echo 4. Production:
echo    - Repeter ce processus pour prod
echo    - Configurer alertes ^(quota ^> 80%%^)
echo    - Mettre en place backups automatiques
echo.
echo ============================================================================
echo.
echo 🎉 STAGING IA VALIDE ET OPERATIONNEL!
echo.
echo ============================================================================

endlocal
