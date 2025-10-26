@echo off@echo off

setlocal EnableDelayedExpansionsetlocal EnableDelayedExpansion

title OASIS - Fix and Run (Local)title OASIS — Fix 

echo [1/10] Détection Supabase local...

echo.for /f "tokens=2,* delims=:" %%A in ('supabase status 2>&1 | findstr /C:"API URL:"') do set RAW_URL=%%B

echo ========================================set RAW_URL=%RAW_URL: =%

echo   OASIS 2026 - Full Local Bringupif "%RAW_URL%"=="" (set SUPABASE_URL=http://127.0.0.1:8000) else (set SUPABASE_URL=%RAW_URL%)

echo ========================================echo    API: %SUPABASE_URL%

echo.echo [2/10] Lecture des clés (Studio > Settings > API)...

if "%SUPABASE_ANON_KEY%"=="" set /p SUPABASE_ANON_KEY=  ANON KEY  (colle ta cle) :

echo [1/10] Detection Supabase local...if "%SUPABASE_SERVICE_ROLE%"=="" set /p SUPABASE_SERVICE_ROLE=  SERVICE ROLE KEY (colle ta cle) :

set SUPABASE_URL=http://127.0.0.1:54321echo [3/10] Stop/clean et (re)démarrage Supabase...

echo    API: %SUPABASE_URL%taskkill /F /IM python.exe /T >NUL 2>&1

taskkill /F /IM dart.exe /T >NUL 2>&1

echo.supabase start   >NUL 2>&1

echo [2/10] Lecture des cles Supabase...supabase db push --include-all || (echo [ERR] db push a echoue & exit /b 1)

echo    Ouvre Supabase Studio : http://localhost:54323echo [4/10] Serve ai_proxy (IA ON + CORS)...

echo    Va dans Settings ^> APIset AI_BASE_URL=http://localhost:8000

echo.set IA_FEATURE_ENABLED=true

if "%SUPABASE_ANON_KEY%"=="" set /p SUPABASE_ANON_KEY=  ANON KEY (colle ta cle) : set CORS_ALLOW_ORIGIN=http://localhost:5173

if "%SUPABASE_SERVICE_ROLE%"=="" set /p SUPABASE_SERVICE_ROLE=  SERVICE ROLE KEY (colle ta cle) : start "" supabase functions serve

timeout /t 2 >NUL

echo.echo [5/10] Création user démo (si besoin) + récupération USER_ID...

echo [3/10] Demarrage Supabase...set TEST_EMAIL=demo@oasis.local

supabase startset TEST_PASSWORD=oasis1234

if errorlevel 1 (curl -s -X POST "%SUPABASE_URL%/auth/v1/admin/users" -H "apikey: %SUPABASE_SERVICE_ROLE%" -H "Authorization: Bearer %SUPABASE_SERVICE_ROLE%" -H "Content-Type: application/json" -d "{\"email\":\"%TEST_EMAIL%\",\"password\":\"%TEST_PASSWORD%\",\"email_confirm\":true}" > tmp_user.json

    echo [ERR] Supabase start a echouefor /f "tokens=2 delims=:," %%a in ('type tmp_user.json | findstr /C:"\"id\""') do (set USER_ID_RAW=%%a & goto :got_user)

    pause:got_user

    exit /b 1set USER_ID=%USER_ID_RAW:"=%

)set USER_ID=%USER_ID: =%

if "%USER_ID%"=="" (

echo.  curl -s "%SUPABASE_URL%/auth/v1/admin/users?email=%TEST_EMAIL%" -H "apikey: %SUPABASE_SERVICE_ROLE%" -H "Authorization: Bearer %SUPABASE_SERVICE_ROLE%" > tmp_user.json

echo [4/10] Push migrations...  for /f "tokens=2 delims=:," %%a in ('type tmp_user.json | findstr /C:"\"id\""') do (set USER_ID_RAW=%%a & goto :got_user2)

supabase db push --include-all  :got_user2

if errorlevel 1 (  set USER_ID=%USER_ID_RAW:"=%

    echo [WARN] db push a echoue - continuer quand meme  set USER_ID=%USER_ID: =%

))

del tmp_user.json 2>NUL

echo.if "%USER_ID%"=="" (echo [ERR] USER_ID introuvable & exit /b 1)

echo [5/10] Creation user demo...echo    USER_ID=%USER_ID%

set TEST_EMAIL=demo@oasis.localecho [6/10] Seed ORG + modules actifs + quotas + membership...

set TEST_PASSWORD=oasis1234set ORG_ID=7aee2d84-0000-0000-0000-000000000001

set ORG_NAME=Demo Org

curl -s -X POST "%SUPABASE_URL%/auth/v1/admin/users" -H "apikey: %SUPABASE_SERVICE_ROLE%" -H "Authorization: Bearer %SUPABASE_SERVICE_ROLE%" -H "Content-Type: application/json" -d "{\"email\":\"%TEST_EMAIL%\",\"password\":\"%TEST_PASSWORD%\",\"email_confirm\":true}" > tmp_user.jsonsupabase db query "insert into public.orgs (id,name) values ('%ORG_ID%','%ORG_NAME%') on conflict (id) do nothing;" "insert into public.org_modules (org_id,module_code,is_active) values ('%ORG_ID%','crm_core',true),('%ORG_ID%','stock_core',true),('%ORG_ID%','workflow_core',true),('%ORG_ID%','ia_generic_rag',true) on conflict (org_id,module_code) do update set is_active=excluded.is_active;" "insert into public.org_ai_quota (org_id,monthly_quota,used_this_month) values ('%ORG_ID%',5000,0) on conflict (org_id) do nothing;" "insert into public.org_members (org_id,user_id,role,status) values ('%ORG_ID%','%USER_ID%','owner','active') on conflict (org_id,user_id) do update set role='owner',status='active';" || (echo [ERR] Seed a echoue & exit /b 1)

echo [7/10] JWT + tests REST/fonction (CORS/401/200)...

echo    Recuperation USER_ID...curl -s -X POST "%SUPABASE_URL%/auth/v1/token?grant_type=password" -H "apikey: %SUPABASE_ANON_KEY%" -H "Content-Type: application/json" -d "{\"email\":\"%TEST_EMAIL%\",\"password\":\"%TEST_PASSWORD%\"}" > tmp_jwt.json

for /f "tokens=2 delims=:, " %%a in ('type tmp_user.json ^| findstr /C:"id"') do (for /f "tokens=2 delims=:," %%a in ('type tmp_jwt.json | findstr /C:"access_token"') do (set JWT_RAW=%%a & goto :got_jwt)

    set USER_ID_RAW=%%a:got_jwt

    goto :got_userset JWT=%JWT_RAW:"=%

)set JWT=%JWT: =%

:got_userif "%JWT%"=="" (echo [ERR] JWT introuvable & exit /b 1)

set USER_ID=%USER_ID_RAW:"=%set EDGE_LOCAL=%SUPABASE_URL%/functions/v1/ai_proxy

set USER_ID=%USER_ID: =%curl -i -s -X OPTIONS "%EDGE_LOCAL%" -H "Origin: http://localhost:5173" -H "Access-Control-Request-Method: POST" | findstr /C:"HTTP"

curl -s -o tmp_noauth.json -w "NOAUTH_HTTP:%%{http_code}\n" -X POST "%EDGE_LOCAL%" -H "Content-Type: application/json" -d "{\"module\":\"test\",\"action\":\"ping\"}"

if "%USER_ID%"=="" (type tmp_noauth.json

    echo    User existe deja, recuperation...curl -s -o tmp_ai.json -w "IA_HTTP:%%{http_code}\n" -X POST "%EDGE_LOCAL%" -H "Authorization: Bearer %JWT%" -H "Content-Type: application/json" -d "{\"module\":\"ia_generic_rag\",\"action\":\"generate\",\"payload\":{\"prompt\":\"Dis bonjour\"}}"

    curl -s "%SUPABASE_URL%/auth/v1/admin/users" -H "apikey: %SUPABASE_SERVICE_ROLE%" -H "Authorization: Bearer %SUPABASE_SERVICE_ROLE%" > tmp_users.jsontype tmp_ai.json

    for /f "tokens=2 delims=:, " %%a in ('type tmp_users.json ^| findstr /C:"id"') do (del tmp_jwt.json 2>NUL

        set USER_ID_RAW=%%aecho [8/10] Écriture environnement front + run DEV server (5173)...

        goto :got_user2if not exist frontend_flutter (echo [WARN] Dossier frontend_flutter manquant & goto :post)

    )mkdir frontend_flutter\lib\env >NUL 2>&1

    :got_user2> frontend_flutter\lib\env\env.g.dart echo // AUTO-GENERATED local env

    set USER_ID=%USER_ID_RAW:"=%pushd frontend_flutter

    set USER_ID=%USER_ID: =%flutter pub get

)start "" cmd /k "flutter run -d web-server --web-port 5173 --web-hostname 0.0.0.0"

popd

del tmp_user.json 2>NUL:post

del tmp_users.json 2>NULecho.

echo [9/10] Ouvre > http://localhost:5173  puis fais Ctrl+F5

if "%USER_ID%"=="" (echo        Connecte-toi:  demo@oasis.local  /  oasis1234

    echo [ERR] USER_ID introuvableecho        Verifie le menu: Marketplace 2026 / Mon Compte 2026 / Pricing / About

    pauseecho        (Console navigateur) Env.supabaseUrl et Env.aiProxyUrl doivent pointer sur 127.0.0.1:8000

    exit /b 1echo.

)echo [10/10] Résumé:

echo    USER_ID=%USER_ID%echo   - Supabase: %SUPABASE_URL%

echo   - ai_proxy: %EDGE_LOCAL%

echo.echo   - Front (dev server): http://localhost:5173

echo [6/10] Seed ORG + modules...echo   - User: %TEST_EMAIL%  /  %TEST_PASSWORD%

set ORG_ID=7aee2d84-0000-0000-0000-000000000001echo.

set ORG_NAME=Demo Orgendlocal

exit /b 0

psql postgresql://postgres:postgres@localhost:54322/postgres -c "insert into public.orgs (id,name) values ('%ORG_ID%','%ORG_NAME%') on conflict (id) do nothing;"
psql postgresql://postgres:postgres@localhost:54322/postgres -c "insert into public.org_modules (org_id,module_code,is_active) values ('%ORG_ID%','crm_core',true),('%ORG_ID%','stock_core',true),('%ORG_ID%','workflow_core',true),('%ORG_ID%','ia_generic_rag',true) on conflict (org_id,module_code) do update set is_active=excluded.is_active;"
psql postgresql://postgres:postgres@localhost:54322/postgres -c "insert into public.org_ai_quota (org_id,monthly_quota,used_this_month) values ('%ORG_ID%',5000,0) on conflict (org_id) do nothing;"
psql postgresql://postgres:postgres@localhost:54322/postgres -c "insert into public.org_members (org_id,user_id,role,status) values ('%ORG_ID%','%USER_ID%','owner','active') on conflict (org_id,user_id) do update set role='owner',status='active';"

echo.
echo [7/10] Demarrage Edge Functions (ai_proxy)...
set AI_BASE_URL=http://localhost:8000
set IA_FEATURE_ENABLED=true
set CORS_ALLOW_ORIGIN=http://localhost:5173
start "" cmd /k "supabase functions serve"
timeout /t 3 >NUL

echo.
echo [8/10] Generation environnement Flutter...
if not exist frontend_flutter (
    echo [WARN] Dossier frontend_flutter manquant
    goto :post
)

mkdir frontend_flutter\lib\env 2>NUL

(
echo // AUTO-GENERATED local env
echo class Env {
echo   static const supabaseUrl = '%SUPABASE_URL%';
echo   static const supabaseAnonKey = '%SUPABASE_ANON_KEY%';
echo   static const aiProxyUrl = '$supabaseUrl/functions/v1/ai_proxy';
echo }
) > frontend_flutter\lib\env\env.g.dart

echo.
echo [9/10] Demarrage Flutter dev server...
cd frontend_flutter
call flutter pub get
start "" cmd /k "flutter run -d web-server --web-port 5173 --web-hostname 0.0.0.0"
cd ..

:post
echo.
echo ========================================
echo   OASIS 2026 - PRET !
echo ========================================
echo.
echo [10/10] Ouvre : http://localhost:5173
echo.
echo   Login : demo@oasis.local
echo   Pass  : oasis1234
echo.
echo   Supabase    : %SUPABASE_URL%
echo   Studio      : http://localhost:54323
echo   Functions   : http://localhost:54321/functions/v1
echo.
echo Fais Ctrl+F5 dans ton navigateur
echo.
pause
endlocal
