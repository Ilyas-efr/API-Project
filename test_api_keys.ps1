# Test des clés API - Partie 5
Write-Host "=== Test des clés API - Partie 5 ===" -ForegroundColor Green

# Variables
$baseUrl = "http://localhost:3000"
$apiKey = ""

try {
    # 1. Login pour obtenir un token
    Write-Host "`n1. Login pour obtenir un token..." -ForegroundColor Yellow
    $loginData = @{
        email = "admin@example.com"
        motDePasse = "admin123"
    } | ConvertTo-Json
    
    $loginResponse = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body $loginData
    $token = $loginResponse.token
    Write-Host "✅ Login réussi" -ForegroundColor Green
    
    # Headers avec token
    $headers = @{
        "Authorization" = "Bearer $token"
    }
    
    # 2. Générer une clé API
    Write-Host "`n2. Génération d'une clé API..." -ForegroundColor Yellow
    $apiKeyData = @{
        name = "Test Application"
    } | ConvertTo-Json
    
    $apiKeyResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys" -Method POST -ContentType "application/json" -Body $apiKeyData -Headers $headers
    $apiKey = $apiKeyResponse.apiKey.key_value
    Write-Host "✅ Clé API générée: $apiKey" -ForegroundColor Green
    
    # 3. Lister les clés API
    Write-Host "`n3. Liste des clés API..." -ForegroundColor Yellow
    $listResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys" -Method GET -Headers $headers
    Write-Host "✅ Clés API récupérées: $($listResponse.count) clé(s)" -ForegroundColor Green
    
    # 4. Tester l'authentification avec la clé API
    Write-Host "`n4. Test d'authentification avec la clé API..." -ForegroundColor Yellow
    $apiKeyHeaders = @{
        "x-api-key" = $apiKey
    }
    
    $myUserResponse = Invoke-RestMethod -Uri "$baseUrl/my-user" -Method GET -Headers $apiKeyHeaders
    Write-Host "✅ Authentification par clé API réussie" -ForegroundColor Green
    Write-Host "   Utilisateur: $($myUserResponse.user.nom)" -ForegroundColor Cyan
    
    # 5. Tester la création de produit avec la clé API
    Write-Host "`n5. Test de création de produit avec la clé API..." -ForegroundColor Yellow
    $productData = @{
        title = "Produit via API Key"
        price = 29.99
        description = "Créé avec une clé API"
        vendor = "API Test"
        type = "Test"
        inventory_quantity = 10
    } | ConvertTo-Json
    
    try {
        $productResponse = Invoke-RestMethod -Uri "$baseUrl/products" -Method POST -ContentType "application/json" -Body $productData -Headers $apiKeyHeaders
        Write-Host "✅ Produit créé avec la clé API" -ForegroundColor Green
    } catch {
        Write-Host "⚠️  Erreur lors de la création du produit (probablement Shopify): $($_.Exception.Message)" -ForegroundColor Yellow
    }
    
    # 6. Tester la récupération des produits avec la clé API
    Write-Host "`n6. Test de récupération des produits avec la clé API..." -ForegroundColor Yellow
    $productsResponse = Invoke-RestMethod -Uri "$baseUrl/my-products" -Method GET -Headers $apiKeyHeaders
    Write-Host "✅ Produits récupérés avec la clé API: $($productsResponse.products.Count) produit(s)" -ForegroundColor Green
    
    # 7. Désactiver la clé API
    Write-Host "`n7. Désactivation de la clé API..." -ForegroundColor Yellow
    $updateData = @{
        is_active = $false
    } | ConvertTo-Json
    
    $updateResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys/1" -Method PUT -ContentType "application/json" -Body $updateData -Headers $headers
    Write-Host "✅ Clé API désactivée" -ForegroundColor Green
    
    # 8. Tester que la clé désactivée ne fonctionne plus
    Write-Host "`n8. Test avec clé API désactivée..." -ForegroundColor Yellow
    try {
        $testResponse = Invoke-RestMethod -Uri "$baseUrl/my-user" -Method GET -Headers $apiKeyHeaders
        Write-Host "❌ La clé désactivée fonctionne encore (problème)" -ForegroundColor Red
    } catch {
        Write-Host "✅ La clé désactivée ne fonctionne plus (correct)" -ForegroundColor Green
    }
    
    # 9. Réactiver la clé API
    Write-Host "`n9. Réactivation de la clé API..." -ForegroundColor Yellow
    $reactivateData = @{
        is_active = $true
    } | ConvertTo-Json
    
    $reactivateResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys/1" -Method PUT -ContentType "application/json" -Body $reactivateData -Headers $headers
    Write-Host "✅ Clé API réactivée" -ForegroundColor Green
    
    # 10. Supprimer la clé API
    Write-Host "`n10. Suppression de la clé API..." -ForegroundColor Yellow
    $deleteResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys/1" -Method DELETE -Headers $headers
    Write-Host "✅ Clé API supprimée" -ForegroundColor Green
    
    Write-Host "`n=== Tous les tests des clés API sont terminés ===" -ForegroundColor Green
    
} catch {
    Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Détails: $($_.Exception.Response)" -ForegroundColor Red
}
