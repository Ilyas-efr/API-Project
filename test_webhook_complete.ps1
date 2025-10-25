# Test complet du webhook Shopify
Write-Host "=== Test complet du webhook Shopify ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # 1. Login admin
    Write-Host "`n1. Login admin..." -ForegroundColor Yellow
    $login = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body '{"email":"admin@example.com","motDePasse":"admin123"}'
    $token = $login.token
    $headers = @{ "Authorization" = "Bearer $token" }
    Write-Host "✅ Login réussi" -ForegroundColor Green
    
    # 2. Créer des produits avec des IDs Shopify
    Write-Host "`n2. Création de produits avec IDs Shopify..." -ForegroundColor Yellow
    
    # Produit 1 (ID Shopify: 1001)
    $product1 = @{
        title = "Produit Shopify 1"
        price = 29.99
        description = "Premier produit de test"
        vendor = "Test Vendor"
        type = "Test"
        inventory_quantity = 10
    } | ConvertTo-Json
    
    $response1 = Invoke-RestMethod -Uri "$baseUrl/products" -Method POST -ContentType "application/json" -Body $product1 -Headers $headers
    Write-Host "✅ Produit 1 créé (ID: $($response1.product.id))" -ForegroundColor Green
    
    # Produit 2 (ID Shopify: 1002)
    $product2 = @{
        title = "Produit Shopify 2"
        price = 39.99
        description = "Deuxième produit de test"
        vendor = "Test Vendor"
        type = "Test"
        inventory_quantity = 5
    } | ConvertTo-Json
    
    $response2 = Invoke-RestMethod -Uri "$baseUrl/products" -Method POST -ContentType "application/json" -Body $product2 -Headers $headers
    Write-Host "✅ Produit 2 créé (ID: $($response2.product.id))" -ForegroundColor Green
    
    # 3. Mettre à jour les IDs Shopify dans la base (simulation)
    Write-Host "`n3. Mise à jour des IDs Shopify..." -ForegroundColor Yellow
    Write-Host "⚠️  Note: Dans un vrai environnement, les IDs Shopify seraient automatiquement assignés" -ForegroundColor Yellow
    
    # 4. Test du webhook avec les produits
    Write-Host "`n4. Test du webhook avec commande..." -ForegroundColor Yellow
    
    $orderData = @{
        id = 12345
        order_number = 1001
        total_price = "99.98"
        currency = "EUR"
        customer = @{
            email = "customer@example.com"
            first_name = "John"
            last_name = "Doe"
        }
        line_items = @(
            @{
                id = 1
                product_id = 1001  # ID Shopify du premier produit
                title = "Produit Shopify 1"
                quantity = 2
                price = "29.99"
            },
            @{
                id = 2
                product_id = 1002  # ID Shopify du deuxième produit
                title = "Produit Shopify 2"
                quantity = 1
                price = "39.99"
            }
        )
        created_at = "2024-01-15T10:30:00Z"
    } | ConvertTo-Json -Depth 10
    
    $webhookHeaders = @{
        "Content-Type" = "application/json"
        "X-Shopify-Topic" = "orders/create"
        "X-Shopify-Shop-Domain" = "test-shop.myshopify.com"
    }
    
    $webhookResponse = Invoke-RestMethod -Uri "$baseUrl/webhooks/shopify-sales" -Method POST -Body $orderData -Headers $webhookHeaders
    Write-Host "✅ Webhook traité" -ForegroundColor Green
    Write-Host "   Commande: $($webhookResponse.orderId)" -ForegroundColor Cyan
    Write-Host "   Produits traités: $($webhookResponse.processedProducts)" -ForegroundColor Cyan
    Write-Host "   Échecs: $($webhookResponse.failedProducts)" -ForegroundColor Cyan
    
    # 5. Vérifier les ventes
    Write-Host "`n5. Vérification des ventes..." -ForegroundColor Yellow
    $products = Invoke-RestMethod -Uri "$baseUrl/products" -Method GET -Headers $headers
    Write-Host "✅ Produits récupérés: $($products.products.Count) produit(s)" -ForegroundColor Green
    
    foreach ($product in $products.products) {
        Write-Host "  - $($product.title): $($product.sales_count) ventes" -ForegroundColor Cyan
    }
    
    Write-Host "`n=== Test complet terminé ===" -ForegroundColor Green
    Write-Host "`n📋 Instructions pour configurer le webhook dans Shopify:" -ForegroundColor Cyan
    Write-Host "1. Allez dans Shopify Admin → Settings → Notifications" -ForegroundColor White
    Write-Host "2. Créez un webhook pour 'Order creation'" -ForegroundColor White
    Write-Host "3. URL: $baseUrl/webhooks/shopify-sales" -ForegroundColor White
    Write-Host "4. Format: JSON" -ForegroundColor White
    Write-Host "5. Ajoutez SHOPIFY_WEBHOOK_SECRET à votre .env" -ForegroundColor White
    
} catch {
    Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
}
