@echo off
echo ============================================
echo OASIS v2025.11 - Verification Build
echo ============================================
echo.

echo [1/4] Verification dependencies...
flutter pub get
if %errorlevel% neq 0 (
    echo ERREUR: Dependencies non installees
    exit /b 1
)
echo OK - Dependencies installees
echo.

echo [2/4] Analyse statique du code...
flutter analyze > analyze_output.txt 2>&1
type analyze_output.txt | findstr /C:"error" > nul
if %errorlevel% equ 0 (
    echo ERREUR: Erreurs trouvees dans le code
    type analyze_output.txt
    exit /b 1
)
echo OK - Aucune erreur detectee
echo.

echo [3/4] Verification des routes...
findstr /C:"static const" lib\router\app_routes.dart | find /C "=" > nul
if %errorlevel% neq 0 (
    echo ERREUR: Routes non trouvees
    exit /b 1
)
echo OK - Routes definies
echo.

echo [4/4] Build de test...
flutter build web --release > build_output.txt 2>&1
if %errorlevel% neq 0 (
    echo ERREUR: Build echoue
    type build_output.txt
    exit /b 1
)
echo OK - Build reussi
echo.

echo ============================================
echo SUCCES - Tous les tests sont passes
echo ============================================
echo.
echo Fichiers generes:
echo - build\web (pret pour deploiement)
echo - analyze_output.txt (rapport analyse)
echo - build_output.txt (log build)
echo.
echo Prochaines etapes:
echo 1. Lancer: flutter run -d chrome
echo 2. Tester navigation dans l'app
echo 3. Verifier fonctionnalites
echo.
pause
