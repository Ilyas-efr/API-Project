# Créer des produits de test avec des IDs Shopify
Write-Host "=== Création de produits de test avec IDs Shopify ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # 1. Login admin
    Write-Host "`n1. Login admin..." -ForegroundColor Yellow
    $login = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body '{"email":"admin@example.com","motDePasse":"admin123"}'
    $token = $login.token
    $headers = @{ "Authorization" = "Bearer $token" }
    Write-Host "✅ Login réussi" -ForegroundColor Green
    
    # 2. Créer des produits avec des IDs Shopify simulés
    Write-Host "`n2. Création de produits avec IDs Shopify..." -ForegroundColor Yellow
    
    # Produit 1 (ID Shopify: 1)
    $product1 = @{
        title = "Produit Shopify Test 1"
        price = 29.99
        description = "Premier produit de test avec ID Shopify 1"
        vendor = "Test Vendor"
        type = "Test"
        inventory_quantity = 10
    } | ConvertTo-Json
    
    $response1 = Invoke-RestMethod -Uri "$baseUrl/products" -Method POST -ContentType "application/json" -Body $product1 -Headers $headers
    Write-Host "✅ Produit 1 créé (ID: $($response1.product.id))" -ForegroundColor Green
    
    # Produit 2 (ID Shopify: 2)
    $product2 = @{
        title = "Produit Shopify Test 2"
        price = 39.99
        description = "Deuxième produit de test avec ID Shopify 2"
        vendor = "Test Vendor"
        type = "Test"
        inventory_quantity = 5
    } | ConvertTo-Json
    
    $response2 = Invoke-RestMethod -Uri "$baseUrl/products" -Method POST -ContentType "application/json" -Body $product2 -Headers $headers
    Write-Host "✅ Produit 2 créé (ID: $($response2.product.id))" -ForegroundColor Green
    
    # 3. Mettre à jour manuellement les shopify_id dans Supabase
    Write-Host "`n3. Mise à jour des IDs Shopify dans Supabase..." -ForegroundColor Yellow
    Write-Host "⚠️  Vous devez exécuter ces requêtes SQL dans Supabase :" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "UPDATE products SET shopify_id = 1 WHERE id = $($response1.product.id);" -ForegroundColor Cyan
    Write-Host "UPDATE products SET shopify_id = 2 WHERE id = $($response2.product.id);" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Ou utilisez l'interface Supabase pour modifier les colonnes shopify_id" -ForegroundColor White
    
    # 4. Test du webhook après mise à jour
    Write-Host "`n4. Test du webhook après mise à jour..." -ForegroundColor Yellow
    Write-Host "Une fois les IDs Shopify mis à jour, testez avec :" -ForegroundColor White
    Write-Host ".\test_webhook_simple_final.ps1" -ForegroundColor Cyan
    
    Write-Host "`n=== Produits créés avec succès ===" -ForegroundColor Green
    Write-Host "N'oubliez pas de mettre à jour les shopify_id dans Supabase !" -ForegroundColor Yellow
    
} catch {
    Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
}
