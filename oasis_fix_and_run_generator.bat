:: === OASIS FIX & RUN (Windows) — Full Local Bringup v2026.1 ===
@echo off
setlocal EnableDelayedExpansion
title OASIS — Fix & Run (Local)

echo [0] Préparation...
if not exist scripts mkdir scripts

REM --------------------------------------------------------------------
REM 1) Crée un script complet puis l'exécute
REM --------------------------------------------------------------------
>scripts\oasis_fix_and_run.bat echo @echo off
>>scripts\oasis_fix_and_run.bat echo setlocal EnableDelayedExpansion
>>scripts\oasis_fix_and_run.bat echo title OASIS — Fix & Run (Local)

>>scripts\oasis_fix_and_run.bat echo echo [1/10] Détection Supabase local...
>>scripts\oasis_fix_and_run.bat echo for /f "tokens=2,* delims=:" %%%%A in ('supabase status 2^>^&1 ^| findstr /C:"API URL:"') do set RAW_URL=%%%%B
>>scripts\oasis_fix_and_run.bat echo set RAW_URL=%%RAW_URL: =%%
>>scripts\oasis_fix_and_run.bat echo if "%%RAW_URL%%"=="" (set SUPABASE_URL=http://127.0.0.1:8000) else (set SUPABASE_URL=%%RAW_URL%%)
>>scripts\oasis_fix_and_run.bat echo echo    API: %%SUPABASE_URL%%

>>scripts\oasis_fix_and_run.bat echo echo [2/10] Lecture des clés (Studio ^> Settings ^> API)...
>>scripts\oasis_fix_and_run.bat echo if "%%SUPABASE_ANON_KEY%%"=="" set /p SUPABASE_ANON_KEY=  ANON KEY  (^colle ta cle^) :
>>scripts\oasis_fix_and_run.bat echo if "%%SUPABASE_SERVICE_ROLE%%"=="" set /p SUPABASE_SERVICE_ROLE=  SERVICE ROLE KEY (^colle ta cle^) :

>>scripts\oasis_fix_and_run.bat echo echo [3/10] Stop/clean et (re)démarrage Supabase...
>>scripts\oasis_fix_and_run.bat echo taskkill /F /IM python.exe /T ^>NUL 2^>^&1
>>scripts\oasis_fix_and_run.bat echo taskkill /F /IM dart.exe /T ^>NUL 2^>^&1
>>scripts\oasis_fix_and_run.bat echo supabase start   ^>NUL 2^>^&1
>>scripts\oasis_fix_and_run.bat echo supabase db push --include-all ^|^| (echo [ERR] db push a echoue ^& exit /b 1)

>>scripts\oasis_fix_and_run.bat echo echo [4/10] Serve ai_proxy (IA ON + CORS)...
>>scripts\oasis_fix_and_run.bat echo set AI_BASE_URL=http://localhost:8000
>>scripts\oasis_fix_and_run.bat echo set IA_FEATURE_ENABLED=true
>>scripts\oasis_fix_and_run.bat echo set CORS_ALLOW_ORIGIN=http://localhost:5173
>>scripts\oasis_fix_and_run.bat echo start "" supabase functions serve
>>scripts\oasis_fix_and_run.bat echo timeout /t 2 ^>NUL

>>scripts\oasis_fix_and_run.bat echo echo [5/10] Création user démo (si besoin) + récupération USER_ID...
>>scripts\oasis_fix_and_run.bat echo set TEST_EMAIL=demo@oasis.local
>>scripts\oasis_fix_and_run.bat echo set TEST_PASSWORD=oasis1234
>>scripts\oasis_fix_and_run.bat echo curl -s -X POST "%%SUPABASE_URL%%/auth/v1/admin/users" -H "apikey: %%SUPABASE_SERVICE_ROLE%%" -H "Authorization: Bearer %%SUPABASE_SERVICE_ROLE%%" -H "Content-Type: application/json" -d "{\"email\":\"%%TEST_EMAIL%%\",\"password\":\"%%TEST_PASSWORD%%\",\"email_confirm\":true}" ^> tmp_user.json
>>scripts\oasis_fix_and_run.bat echo for /f "tokens=2 delims=:," %%%%a in ('type tmp_user.json ^| findstr /C:"\"id\""') do (set USER_ID_RAW=%%%%a ^& goto :got_user)
>>scripts\oasis_fix_and_run.bat echo :got_user
>>scripts\oasis_fix_and_run.bat echo set USER_ID=%%USER_ID_RAW:"=%%
>>scripts\oasis_fix_and_run.bat echo set USER_ID=%%USER_ID: =%%
>>scripts\oasis_fix_and_run.bat echo if "%%USER_ID%%"=="" (
>>scripts\oasis_fix_and_run.bat echo   curl -s "%%SUPABASE_URL%%/auth/v1/admin/users?email=%%TEST_EMAIL%%" -H "apikey: %%SUPABASE_SERVICE_ROLE%%" -H "Authorization: Bearer %%SUPABASE_SERVICE_ROLE%%" ^> tmp_user.json
>>scripts\oasis_fix_and_run.bat echo   for /f "tokens=2 delims=:," %%%%a in ('type tmp_user.json ^| findstr /C:"\"id\""') do (set USER_ID_RAW=%%%%a ^& goto :got_user2)
>>scripts\oasis_fix_and_run.bat echo   :got_user2
>>scripts\oasis_fix_and_run.bat echo   set USER_ID=%%USER_ID_RAW:"=%%
>>scripts\oasis_fix_and_run.bat echo   set USER_ID=%%USER_ID: =%%
>>scripts\oasis_fix_and_run.bat echo )
>>scripts\oasis_fix_and_run.bat echo del tmp_user.json 2^>NUL
>>scripts\oasis_fix_and_run.bat echo if "%%USER_ID%%"=="" (echo [ERR] USER_ID introuvable ^& exit /b 1)
>>scripts\oasis_fix_and_run.bat echo echo    USER_ID=%%USER_ID%%

>>scripts\oasis_fix_and_run.bat echo echo [6/10] Seed ORG + modules actifs + quotas + membership...
>>scripts\oasis_fix_and_run.bat echo set ORG_ID=7aee2d84-0000-0000-0000-000000000001
>>scripts\oasis_fix_and_run.bat echo set ORG_NAME=Demo Org
>>scripts\oasis_fix_and_run.bat echo supabase db query "insert into public.orgs (id,name) values ('%%ORG_ID%%','%%ORG_NAME%%') on conflict (id) do nothing;" "insert into public.org_modules (org_id,module_code,is_active) values ('%%ORG_ID%%','crm_core',true),('%%ORG_ID%%','stock_core',true),('%%ORG_ID%%','workflow_core',true),('%%ORG_ID%%','ia_generic_rag',true) on conflict (org_id,module_code) do update set is_active=excluded.is_active;" "insert into public.org_ai_quota (org_id,monthly_quota,used_this_month) values ('%%ORG_ID%%',5000,0) on conflict (org_id) do nothing;" "insert into public.org_members (org_id,user_id,role,status) values ('%%ORG_ID%%','%%USER_ID%%','owner','active') on conflict (org_id,user_id) do update set role='owner',status='active';" ^|^| (echo [ERR] Seed a echoue ^& exit /b 1)

>>scripts\oasis_fix_and_run.bat echo echo [7/10] JWT + tests REST/fonction ^(CORS/401/200^)...
>>scripts\oasis_fix_and_run.bat echo curl -s -X POST "%%SUPABASE_URL%%/auth/v1/token?grant_type=password" -H "apikey: %%SUPABASE_ANON_KEY%%" -H "Content-Type: application/json" -d "{\"email\":\"%%TEST_EMAIL%%\",\"password\":\"%%TEST_PASSWORD%%\"}" ^> tmp_jwt.json
>>scripts\oasis_fix_and_run.bat echo for /f "tokens=2 delims=:," %%%%a in ('type tmp_jwt.json ^| findstr /C:"access_token"') do (set JWT_RAW=%%%%a ^& goto :got_jwt)
>>scripts\oasis_fix_and_run.bat echo :got_jwt
>>scripts\oasis_fix_and_run.bat echo set JWT=%%JWT_RAW:"=%%
>>scripts\oasis_fix_and_run.bat echo set JWT=%%JWT: =%%
>>scripts\oasis_fix_and_run.bat echo if "%%JWT%%"=="" (echo [ERR] JWT introuvable ^& exit /b 1)
>>scripts\oasis_fix_and_run.bat echo set EDGE_LOCAL=%%SUPABASE_URL%%/functions/v1/ai_proxy
>>scripts\oasis_fix_and_run.bat echo curl -i -s -X OPTIONS "%%EDGE_LOCAL%%" -H "Origin: http://localhost:5173" -H "Access-Control-Request-Method: POST" ^| findstr /C:"HTTP"
>>scripts\oasis_fix_and_run.bat echo curl -s -o tmp_noauth.json -w "NOAUTH_HTTP:%%%%{http_code}\n" -X POST "%%EDGE_LOCAL%%" -H "Content-Type: application/json" -d "{\"module\":\"test\",\"action\":\"ping\"}"
>>scripts\oasis_fix_and_run.bat echo type tmp_noauth.json
>>scripts\oasis_fix_and_run.bat echo curl -s -o tmp_ai.json -w "IA_HTTP:%%%%{http_code}\n" -X POST "%%EDGE_LOCAL%%" -H "Authorization: Bearer %%JWT%%" -H "Content-Type: application/json" -d "{\"module\":\"ia_generic_rag\",\"action\":\"generate\",\"payload\":{\"prompt\":\"Dis bonjour\"}}"
>>scripts\oasis_fix_and_run.bat echo type tmp_ai.json
>>scripts\oasis_fix_and_run.bat echo del tmp_jwt.json 2^>NUL

>>scripts\oasis_fix_and_run.bat echo echo [8/10] Écriture environnement front + run DEV server (5173)...
>>scripts\oasis_fix_and_run.bat echo if not exist frontend_flutter (echo [WARN] Dossier frontend_flutter manquant ^& goto :post)
>>scripts\oasis_fix_and_run.bat echo mkdir frontend_flutter\lib\env ^>NUL 2^>^&1
>>scripts\oasis_fix_and_run.bat echo ^> frontend_flutter\lib\env\env.g.dart echo // AUTO-GENERATED local env
>>scripts\oasis_fix_and_run.bat echo ^>>frontend_flutter\lib\env\env.g.dart echo class Env {
>>scripts\oasis_fix_and_run.bat echo ^>>frontend_flutter\lib\env\env.g.dart echo   static const supabaseUrl = '%%SUPABASE_URL%%';
>>scripts\oasis_fix_and_run.bat echo ^>>frontend_flutter\lib\env\env.g.dart echo   static const supabaseAnonKey = '%%SUPABASE_ANON_KEY%%';
>>scripts\oasis_fix_and_run.bat echo ^>>frontend_flutter\lib\env\env.g.dart echo   static const aiProxyUrl = '\$supabaseUrl/functions/v1/ai_proxy';
>>scripts\oasis_fix_and_run.bat echo ^>>frontend_flutter\lib\env\env.g.dart echo }
>>scripts\oasis_fix_and_run.bat echo pushd frontend_flutter
>>scripts\oasis_fix_and_run.bat echo flutter pub get
>>scripts\oasis_fix_and_run.bat echo start "" cmd /k "flutter run -d web-server --web-port 5173 --web-hostname 0.0.0.0"
>>scripts\oasis_fix_and_run.bat echo popd

>>scripts\oasis_fix_and_run.bat echo :post
>>scripts\oasis_fix_and_run.bat echo echo.
>>scripts\oasis_fix_and_run.bat echo echo [9/10] Ouvre ^> http://localhost:5173  puis fais Ctrl+F5
>>scripts\oasis_fix_and_run.bat echo echo        Connecte-toi:  demo@oasis.local  /  oasis1234
>>scripts\oasis_fix_and_run.bat echo echo        Verifie le menu: Marketplace 2026 / Mon Compte 2026 / Pricing / About
>>scripts\oasis_fix_and_run.bat echo echo        (Console navigateur) Env.supabaseUrl et Env.aiProxyUrl doivent pointer sur 127.0.0.1:8000
>>scripts\oasis_fix_and_run.bat echo echo.
>>scripts\oasis_fix_and_run.bat echo echo [10/10] Résumé:
>>scripts\oasis_fix_and_run.bat echo echo   - Supabase: %%SUPABASE_URL%%
>>scripts\oasis_fix_and_run.bat echo echo   - ai_proxy: %%EDGE_LOCAL%%
>>scripts\oasis_fix_and_run.bat echo echo   - Front (dev server): http://localhost:5173
>>scripts\oasis_fix_and_run.bat echo echo   - User: %%TEST_EMAIL%%  /  %%TEST_PASSWORD%%
>>scripts\oasis_fix_and_run.bat echo echo.
>>scripts\oasis_fix_and_run.bat echo endlocal
>>scripts\oasis_fix_and_run.bat echo exit /b 0

echo [OK] Script créé: scripts\oasis_fix_and_run.bat
echo.
echo Lance maintenant:
echo   scripts\oasis_fix_and_run.bat
echo.
echo Puis ouvre: http://localhost:5173  (Ctrl+F5), connecte-toi avec demo@oasis.local / oasis1234
echo Si erreur, copie/colle EXACTEMENT le message affiche par le script.
