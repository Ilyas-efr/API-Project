# Test simple du webhook
Write-Host "=== Test webhook Shopify ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # Login
    Write-Host "`n1. Login..." -ForegroundColor Yellow
    $login = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body '{"email":"admin@example.com","motDePasse":"admin123"}'
    $token = $login.token
    $headers = @{ "Authorization" = "Bearer $token" }
    Write-Host "Login reussi" -ForegroundColor Green
    
    # Test webhook
    Write-Host "`n2. Test webhook..." -ForegroundColor Yellow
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
    
    $webhookHeaders = @{
        "Content-Type" = "application/json"
        "X-Shopify-Topic" = "orders/create"
    }
    
    $response = Invoke-RestMethod -Uri "$baseUrl/webhooks/shopify-sales" -Method POST -Body $orderData -Headers $webhookHeaders
    Write-Host "Webhook traite avec succes" -ForegroundColor Green
    Write-Host "Commande: $($response.orderId)" -ForegroundColor Cyan
    Write-Host "Produits traites: $($response.processedProducts)" -ForegroundColor Cyan
    Write-Host "Echecs: $($response.failedProducts)" -ForegroundColor Cyan
    
    Write-Host "`n=== Test termine ===" -ForegroundColor Green
    
} catch {
    Write-Host "Erreur: $($_.Exception.Message)" -ForegroundColor Red
}
