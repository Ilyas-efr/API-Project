# Test du statut du serveur
Write-Host "=== Test du statut du serveur ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # 1. Test endpoint health
    Write-Host "1. Test endpoint /health..." -ForegroundColor Yellow
    $healthResponse = Invoke-RestMethod -Uri "$baseUrl/health" -Method GET
    Write-Host "✅ Serveur actif !" -ForegroundColor Green
    Write-Host "   Réponse: $($healthResponse | ConvertTo-Json)" -ForegroundColor Cyan
    
    # 2. Test endpoint webhook
    Write-Host "`n2. Test endpoint /webhooks/test..." -ForegroundColor Yellow
    $webhookResponse = Invoke-RestMethod -Uri "$baseUrl/webhooks/test" -Method GET
    Write-Host "✅ Webhook configuré !" -ForegroundColor Green
    Write-Host "   Message: $($webhookResponse.message)" -ForegroundColor Cyan
    Write-Host "   Webhook URL: $($webhookResponse.instructions.webhookUrl)" -ForegroundColor Cyan
    
    # 3. Test login
    Write-Host "`n3. Test login..." -ForegroundColor Yellow
    $loginData = @{
        email = "admin@example.com"
        motDePasse = "admin123"
    } | ConvertTo-Json
    
    $loginResponse = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body $loginData
    Write-Host "✅ Login fonctionne !" -ForegroundColor Green
    Write-Host "   Token: $($loginResponse.token.Substring(0, 20))..." -ForegroundColor Cyan
    
    Write-Host "`n🎉 Tous les tests passent ! Le serveur est opérationnel." -ForegroundColor Green
    
} catch {
    Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
    
    if ($_.Exception.Message -like "*ECONNREFUSED*" -or $_.Exception.Message -like "*connection*") {
        Write-Host "`n🔧 Solution:" -ForegroundColor Yellow
        Write-Host "1. Ouvrez un nouveau terminal" -ForegroundColor White
        Write-Host "2. Naviguez vers le dossier API: cd C:\Users\Ilyas\Desktop\API" -ForegroundColor White
        Write-Host "3. Démarrez le serveur: npm start" -ForegroundColor White
        Write-Host "4. Attendez le message 'Serveur démarré sur le port 3000'" -ForegroundColor White
        Write-Host "5. Relancez ce test" -ForegroundColor White
    }
}

Write-Host "`n=== Test terminé ===" -ForegroundColor Green
