# Vérifier les clés API existantes
Write-Host "=== Vérification des clés API ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # 1. Login admin
    Write-Host "`n1. Connexion admin..." -ForegroundColor Yellow
    $loginData = @{
        email = "admin@example.com"
        motDePasse = "admin123"
    } | ConvertTo-Json
    
    $loginResponse = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body $loginData
    $token = $loginResponse.token
    
    Write-Host "✅ Connexion réussie !" -ForegroundColor Green
    
    # 2. Lister toutes les clés API
    Write-Host "`n2. Liste des clés API..." -ForegroundColor Yellow
    $headers = @{ "Authorization" = "Bearer $token" }
    
    $apiKeys = Invoke-RestMethod -Uri "$baseUrl/api-keys" -Method GET -Headers $headers
    
    Write-Host "✅ Clés API trouvées :" -ForegroundColor Green
    Write-Host "   Nombre total: $($apiKeys.count)" -ForegroundColor Cyan
    
    if ($apiKeys.apiKeys.Count -gt 0) {
        foreach ($key in $apiKeys.apiKeys) {
            Write-Host "   📋 ID: $($key.id) | Nom: $($key.name) | Actif: $($key.is_active)" -ForegroundColor White
        }
        
        Write-Host "`n=== Instructions pour Postman ===" -ForegroundColor Yellow
        Write-Host "Utilisez l'un de ces IDs dans votre requête DELETE :" -ForegroundColor Cyan
        foreach ($key in $apiKeys.apiKeys) {
            Write-Host "   DELETE $baseUrl/api-keys/$($key.id)" -ForegroundColor Green
        }
        
    } else {
        Write-Host "⚠️ Aucune clé API trouvée !" -ForegroundColor Yellow
        Write-Host "Créons-en une d'abord..." -ForegroundColor Cyan
        
        # Créer une clé API
        $createData = @{
            name = "Clé de test"
        } | ConvertTo-Json
        
        $createResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys" -Method POST -ContentType "application/json" -Body $createData -Headers $headers
        $newKeyId = $createResponse.apiKey.id
        
        Write-Host "✅ Nouvelle clé créée avec ID: $newKeyId" -ForegroundColor Green
        Write-Host "`n=== Commande DELETE pour Postman ===" -ForegroundColor Yellow
        Write-Host "Méthode: DELETE" -ForegroundColor White
        Write-Host "URL: $baseUrl/api-keys/$newKeyId" -ForegroundColor White
        Write-Host "Header: Authorization: Bearer $token" -ForegroundColor White
    }
    
} catch {
    Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== Vérification terminée ===" -ForegroundColor Green
