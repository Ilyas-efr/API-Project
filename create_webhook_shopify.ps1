# Script pour créer un webhook Shopify via l'API
Write-Host "=== Création de webhook Shopify via API ===" -ForegroundColor Green

# Remplacez ces valeurs par vos vraies informations
$shopDomain = "votre-boutique.myshopify.com"  # Remplacez par votre domaine
$accessToken = "votre_access_token"           # Remplacez par votre token
$webhookUrl = "http://localhost:3000/webhooks/shopify-sales"
$webhookSecret = "votre_secret_webhook_123"

try {
    Write-Host "`n1. Création du webhook..." -ForegroundColor Yellow
    
    $webhookData = @{
        webhook = @{
            topic = "orders/create"
            address = $webhookUrl
            format = "json"
        }
    } | ConvertTo-Json -Depth 3
    
    $headers = @{
        "X-Shopify-Access-Token" = $accessToken
        "Content-Type" = "application/json"
    }
    
    $apiUrl = "https://$shopDomain/admin/api/2023-10/webhooks.json"
    
    Write-Host "URL API: $apiUrl" -ForegroundColor Cyan
    Write-Host "Webhook URL: $webhookUrl" -ForegroundColor Cyan
    
    $response = Invoke-RestMethod -Uri $apiUrl -Method POST -Body $webhookData -Headers $headers
    
    Write-Host "✅ Webhook créé avec succès!" -ForegroundColor Green
    Write-Host "ID du webhook: $($response.webhook.id)" -ForegroundColor Cyan
    Write-Host "URL: $($response.webhook.address)" -ForegroundColor Cyan
    Write-Host "Topic: $($response.webhook.topic)" -ForegroundColor Cyan
    
    Write-Host "`n2. Configuration du secret..." -ForegroundColor Yellow
    Write-Host "Ajoutez cette ligne à votre fichier .env:" -ForegroundColor White
    Write-Host "SHOPIFY_WEBHOOK_SECRET=$webhookSecret" -ForegroundColor Cyan
    
    Write-Host "`n3. Test du webhook..." -ForegroundColor Yellow
    Write-Host "Votre webhook est maintenant configuré!" -ForegroundColor Green
    Write-Host "Testez en créant une commande dans votre boutique Shopify." -ForegroundColor White
    
} catch {
    Write-Host "❌ Erreur lors de la création du webhook:" -ForegroundColor Red
    Write-Host "Message: $($_.Exception.Message)" -ForegroundColor Red
    
    if ($_.Exception.Response) {
        $statusCode = $_.Exception.Response.StatusCode
        Write-Host "Code d'erreur: $statusCode" -ForegroundColor Red
        
        if ($statusCode -eq 401) {
            Write-Host "💡 Solution: Vérifiez votre access token" -ForegroundColor Yellow
        } elseif ($statusCode -eq 403) {
            Write-Host "💡 Solution: Votre plan ne permet pas les webhooks" -ForegroundColor Yellow
        } elseif ($statusCode -eq 404) {
            Write-Host "💡 Solution: Vérifiez votre domaine Shopify" -ForegroundColor Yellow
        }
    }
    
    Write-Host "`n📋 Instructions:" -ForegroundColor Cyan
    Write-Host "1. Remplacez 'votre-boutique.myshopify.com' par votre vrai domaine" -ForegroundColor White
    Write-Host "2. Remplacez 'votre_access_token' par votre vrai token" -ForegroundColor White
    Write-Host "3. Vérifiez que votre plan Shopify supporte les webhooks" -ForegroundColor White
}
