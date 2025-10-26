@echo off
title OASIS 2026 - Web Server

cd /d "%~dp0frontend_flutter\build\web"

echo.
echo ========================================
echo   OASIS 2026 - Serveur Web Actif
echo ========================================
echo.
echo URL: http://localhost:5173
echo.
echo Login : demo@oasis.local
echo Pass  : oasis1234
echo.
echo Appuie sur Ctrl+C pour arreter
echo.

start http://localhost:5173

python -m http.server 5173
