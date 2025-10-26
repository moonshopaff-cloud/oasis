# Script PowerShell pour servir l'application Flutter
$port = 8080
$webPath = "C:\Users\alija\Documents\projets\oasis\frontend_flutter\build\web"

Write-Host "Demarrage du serveur OASIS 2026 sur le port $port..."
Write-Host "Repertoire: $webPath"
Write-Host "URL: http://localhost:$port"
Write-Host ""
Write-Host "Appuyez sur Ctrl+C pour arreter le serveur"
Write-Host "==========================================="

# Verifier si Python est installe
try {
    $pythonVersion = python --version 2>&1
    Write-Host "Python trouve: $pythonVersion"
    
    # Changer de repertoire et demarrer le serveur
    Set-Location -Path $webPath
    python -m http.server $port
}
catch {
    Write-Host "Erreur: Python n est pas installe ou accessible."
    Write-Host "Veuillez installer Python pour utiliser ce serveur."
    pause
}