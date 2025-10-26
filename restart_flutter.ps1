# Script pour redémarrer Flutter proprement
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "RESTART FLUTTER - OASIS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

cd frontend_flutter

Write-Host "`n1. Nettoyage du build..." -ForegroundColor Yellow
flutter clean | Out-Null

Write-Host "2. Installation des dépendances..." -ForegroundColor Yellow
flutter pub get | Out-Null

Write-Host "3. Vérification de Supabase..." -ForegroundColor Yellow
cd ..
$supabaseStatus = docker ps --filter "name=supabase_edge_runtime" --format "{{.Status}}"
if ($supabaseStatus -match "Up") {
    Write-Host "   Supabase is running" -ForegroundColor Green
} else {
    Write-Host "   WARNING: Supabase ne semble pas démarré!" -ForegroundColor Red
}

Write-Host "`n4. Lancement de Flutter..." -ForegroundColor Yellow
Write-Host "   URL: http://127.0.0.1:8000" -ForegroundColor Gray
Write-Host "   Credentials: demo1@oasis.app / demo123456" -ForegroundColor Gray
Write-Host "`n" -ForegroundColor White

cd frontend_flutter
flutter run -d chrome `
  --dart-define=SUPABASE_URL=http://127.0.0.1:8000 `
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0
