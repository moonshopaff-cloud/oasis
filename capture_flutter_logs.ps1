# Script pour capturer les logs Flutter
Write-Host "Demarrage de Flutter avec capture des logs..." -ForegroundColor Green

cd frontend_flutter

# Lancer Flutter et capturer les logs
flutter run -d chrome `
  --dart-define=SUPABASE_URL=http://127.0.0.1:8000 `
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0 `
  2>&1 | Tee-Object -FilePath ..\flutter_logs.txt

Write-Host "`nLogs sauvegardes dans flutter_logs.txt" -ForegroundColor Green
