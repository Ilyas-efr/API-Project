# Test du webhook Shopify - Partie 6
Write-Host "=== Test du webhook Shopify - Partie 6 ===" -ForegroundColor Green

# Variables
$baseUrl = "http://localhost:3000"
$webhookSecret = "test_webhook_secret_123"

# Fonction pour calculer la signature HMAC
function Calculate-HmacSha256 {
    param(
        [string]$message,
        [string]$secret
    )
    
    $hmac = New-Object System.Security.Cryptography.HMACSHA256([System.Text.Encoding]::UTF8.GetBytes($secret))
    $hash = $hmac.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($message))
    return [Convert]::ToBase64String($hash)
}

try {
    # 1. Test de configuration du webhook
    Write-Host "`n1. Test de configuration du webhook..." -ForegroundColor Yellow
    $configResponse = Invoke-RestMethod -Uri "$baseUrl/webhooks/test" -Method GET
    Write-Host "✅ Configuration webhook récupérée" -ForegroundColor Green
    Write-Host "   URL du webhook: $($configResponse.instructions.webhookUrl)" -ForegroundColor Cyan
    
    # 2. Créer des données de test simulant une commande Shopify
    Write-Host "`n2. Simulation d'une commande Shopify..." -ForegroundColor Yellow
    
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
                product_id = 1  # ID du produit dans Shopify
                title = "Produit Test 1"
                quantity = 2
                price = "29.99"
            },
            @{
                id = 2
                product_id = 2  # ID du produit dans Shopify
                title = "Produit Test 2"
                quantity = 1
                price = "39.99"
            }
        )
        created_at = "2024-01-15T10:30:00Z"
        updated_at = "2024-01-15T10:30:00Z"
    } | ConvertTo-Json -Depth 10
    
    # 3. Calculer la signature HMAC
    Write-Host "`n3. Calcul de la signature HMAC..." -ForegroundColor Yellow
    $hmacSignature = Calculate-HmacSha256 -message $orderData -secret $webhookSecret
    Write-Host "✅ Signature HMAC calculée: $hmacSignature" -ForegroundColor Green
    
    # 4. Envoyer le webhook avec la signature
    Write-Host "`n4. Envoi du webhook avec signature..." -ForegroundColor Yellow
    $headers = @{
        "Content-Type" = "application/json"
        "X-Shopify-Hmac-Sha256" = $hmacSignature
        "X-Shopify-Topic" = "orders/create"
        "X-Shopify-Shop-Domain" = "test-shop.myshopify.com"
    }
    
    $webhookResponse = Invoke-RestMethod -Uri "$baseUrl/webhooks/shopify-sales" -Method POST -Body $orderData -Headers $headers
    Write-Host "✅ Webhook traité avec succès" -ForegroundColor Green
    Write-Host "   Commande ID: $($webhookResponse.orderId)" -ForegroundColor Cyan
    Write-Host "   Produits traités: $($webhookResponse.processedProducts)" -ForegroundColor Cyan
    Write-Host "   Échecs: $($webhookResponse.failedProducts)" -ForegroundColor Cyan
    
    # 5. Test avec une signature invalide
    Write-Host "`n5. Test avec signature invalide..." -ForegroundColor Yellow
    $invalidHeaders = @{
        "Content-Type" = "application/json"
        "X-Shopify-Hmac-Sha256" = "invalid_signature"
        "X-Shopify-Topic" = "orders/create"
        "X-Shopify-Shop-Domain" = "test-shop.myshopify.com"
    }
    
    try {
        $invalidResponse = Invoke-RestMethod -Uri "$baseUrl/webhooks/shopify-sales" -Method POST -Body $orderData -Headers $invalidHeaders
        Write-Host "❌ Le webhook avec signature invalide a été accepté (problème de sécurité)" -ForegroundColor Red
    } catch {
        Write-Host "✅ Signature invalide correctement rejetée" -ForegroundColor Green
    }
    
    # 6. Test sans signature (devrait fonctionner en mode développement)
    Write-Host "`n6. Test sans signature (mode développement)..." -ForegroundColor Yellow
    $noSignatureHeaders = @{
        "Content-Type" = "application/json"
        "X-Shopify-Topic" = "orders/create"
        "X-Shopify-Shop-Domain" = "test-shop.myshopify.com"
    }
    
    try {
        $noSignatureResponse = Invoke-RestMethod -Uri "$baseUrl/webhooks/shopify-sales" -Method POST -Body $orderData -Headers $noSignatureHeaders
        Write-Host "✅ Webhook sans signature accepté (mode développement)" -ForegroundColor Green
    } catch {
        Write-Host "⚠️  Webhook sans signature rejeté: $($_.Exception.Message)" -ForegroundColor Yellow
    }
    
    Write-Host "`n=== Tests du webhook terminés ===" -ForegroundColor Green
    Write-Host "`n📋 Instructions pour configurer le webhook dans Shopify:" -ForegroundColor Cyan
    Write-Host "1. Allez dans Shopify Admin → Settings → Notifications" -ForegroundColor White
    Write-Host "2. Dans la section 'Webhooks', cliquez sur 'Create webhook'" -ForegroundColor White
    Write-Host "3. Configurez:" -ForegroundColor White
    Write-Host "   - Event: Order creation" -ForegroundColor White
    Write-Host "   - Format: JSON" -ForegroundColor White
    Write-Host "   - URL: $baseUrl/webhooks/shopify-sales" -ForegroundColor White
    Write-Host "   - Secret: $webhookSecret" -ForegroundColor White
    Write-Host "4. Ajoutez SHOPIFY_WEBHOOK_SECRET=$webhookSecret à votre fichier .env" -ForegroundColor White
    
} catch {
    Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Détails: $($_.Exception.Response)" -ForegroundColor Red
}
