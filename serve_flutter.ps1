# Serveur HTTP simple pour Flutter Web avec CORS
$port = 5173
$webRoot = "frontend_flutter\build\web"

Write-Host "`n=== OASIS 2026 - Flutter Web Server ===" -ForegroundColor Cyan
Write-Host "Port: $port" -ForegroundColor Gray
Write-Host "Root: $webRoot`n" -ForegroundColor Gray

if (-not (Test-Path $webRoot)) {
    Write-Host "[ERROR] Build web non trouvé. Lancement du build..." -ForegroundColor Red
    cd frontend_flutter
    flutter build web --debug
    cd ..
}

# Créer un serveur HTTP simple avec Python
$pythonScript = @"
import http.server
import socketserver
import os

PORT = $port
DIRECTORY = r'$((Get-Location).Path)\$webRoot'

class CORSRequestHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)
    
    def end_headers(self):
        # Ajouter les en-têtes CORS
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', '*')
        self.send_header('Cache-Control', 'no-store, no-cache, must-revalidate')
        super().end_headers()
    
    def do_OPTIONS(self):
        self.send_response(200)
        self.end_headers()

os.chdir(DIRECTORY)
with socketserver.TCPServer(('0.0.0.0', PORT), CORSRequestHandler) as httpd:
    print(f'\n🚀 OASIS 2026 - Serveur actif sur http://localhost:{PORT}')
    print(f'📁 Répertoire: {DIRECTORY}')
    print(f'\n✨ Ouvre http://localhost:{PORT} dans ton navigateur')
    print('   Login: demo@oasis.local')
    print('   Pass:  oasis1234\n')
    print('Appuie sur Ctrl+C pour arrêter\n')
    httpd.serve_forever()
"@

$pythonScript | python

Write-Host "`nServeur arrêté." -ForegroundColor Yellow
