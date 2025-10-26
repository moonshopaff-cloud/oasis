@echo off
echo ============================================
echo Starting OASIS 2026 Frontend Server
echo ============================================
echo.
echo Frontend URL: http://localhost:8080
echo Backend API: http://127.0.0.1:8000
echo.
echo Login Credentials:
echo   Email: admin@oasis2026.demo
echo   Password: OasisAdmin2026!
echo.
echo Press Ctrl+C to stop the server
echo ============================================
echo.

cd /d "%~dp0frontend_flutter\build\web"
python -m http.server 8080
