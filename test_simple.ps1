# Test simple du serveur
Write-Host "Test du serveur API..." -ForegroundColor Green

try {
    $response = Invoke-RestMethod -Uri "http://localhost:3000/health" -Method GET
    Write-Host "Serveur actif !" -ForegroundColor Green
    Write-Host "Reponse: $($response.test)" -ForegroundColor Cyan
} catch {
    Write-Host "Erreur: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Le serveur n'est pas demarre !" -ForegroundColor Yellow
    Write-Host "Lancez: npm start" -ForegroundColor White
}