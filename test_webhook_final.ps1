# Test final du webhook Shopify
Write-Host "=== Test final du webhook Shopify ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # Test de configuration
    Write-Host "`n1. Test de configuration..." -ForegroundColor Yellow
    $config = Invoke-RestMethod -Uri "$baseUrl/webhooks/test" -Method GET
    Write-Host "✅ Configuration OK" -ForegroundColor Green
    Write-Host "URL webhook: $($config.instructions.webhookUrl)" -ForegroundColor Cyan
    
    # Test webhook avec un produit existant
    Write-Host "`n2. Test webhook avec produit existant..." -ForegroundColor Yellow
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
                product_id = 1  # ID Shopify du produit
                title = "Produit Test 1"
                quantity = 2
                price = "29.99"
            }
        )
        created_at = "2024-01-15T10:30:00Z"
    } | ConvertTo-Json -Depth 10
    
    $headers = @{
        "Content-Type" = "application/json"
        "X-Shopify-Topic" = "orders/create"
        "X-Shopify-Shop-Domain" = "test-shop.myshopify.com"
    }
    
    Write-Host "Envoi du webhook..." -ForegroundColor Yellow
    $response = Invoke-RestMethod -Uri "$baseUrl/webhooks/shopify-sales" -Method POST -Body $orderData -Headers $headers
    Write-Host "✅ Webhook traité avec succès" -ForegroundColor Green
    Write-Host "Commande ID: $($response.orderId)" -ForegroundColor Cyan
    Write-Host "Produits traités: $($response.processedProducts)" -ForegroundColor Cyan
    Write-Host "Échecs: $($response.failedProducts)" -ForegroundColor Cyan
    
    # Vérifier les produits mis à jour
    Write-Host "`n3. Vérification des produits..." -ForegroundColor Yellow
    $products = Invoke-RestMethod -Uri "$baseUrl/products" -Method GET -Headers $headers
    Write-Host "✅ Produits récupérés: $($products.products.Count) produit(s)" -ForegroundColor Green
    
    foreach ($product in $products.products) {
        Write-Host "  - $($product.title): $($product.sales_count) ventes" -ForegroundColor Cyan
    }
    
    Write-Host "`n=== Test terminé avec succès ===" -ForegroundColor Green
    
} catch {
    Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.Exception.Response) {
        Write-Host "Détails: $($_.Exception.Response)" -ForegroundColor Red
    }
}
