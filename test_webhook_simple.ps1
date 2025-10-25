# Test simple du webhook Shopify
Write-Host "=== Test du webhook Shopify ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # Test de configuration
    Write-Host "`n1. Test de configuration..." -ForegroundColor Yellow
    $config = Invoke-RestMethod -Uri "$baseUrl/webhooks/test" -Method GET
    Write-Host "✅ Configuration OK" -ForegroundColor Green
    Write-Host "URL webhook: $($config.instructions.webhookUrl)" -ForegroundColor Cyan
    
    # Test webhook sans signature (mode dev)
    Write-Host "`n2. Test webhook sans signature..." -ForegroundColor Yellow
    $orderData = @{
        id = 12345
        order_number = 1001
        total_price = "99.98"
        currency = "EUR"
        line_items = @(
            @{
                product_id = 1
                title = "Produit Test"
                quantity = 2
            }
        )
    } | ConvertTo-Json -Depth 5
    
    $headers = @{
        "Content-Type" = "application/json"
        "X-Shopify-Topic" = "orders/create"
    }
    
    $response = Invoke-RestMethod -Uri "$baseUrl/webhooks/shopify-sales" -Method POST -Body $orderData -Headers $headers
    Write-Host "✅ Webhook traité" -ForegroundColor Green
    Write-Host "Commande: $($response.orderId)" -ForegroundColor Cyan
    Write-Host "Produits traités: $($response.processedProducts)" -ForegroundColor Cyan
    
    Write-Host "`n=== Test terminé ===" -ForegroundColor Green
    
} catch {
    Write-Host "Erreur: $($_.Exception.Message)" -ForegroundColor Red
}
