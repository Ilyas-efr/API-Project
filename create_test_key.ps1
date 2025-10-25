# Créer une nouvelle clé API pour test
Write-Host "=== Création d'une nouvelle clé API ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # 1. Login admin
    $loginData = @{
        email = "admin@example.com"
        motDePasse = "admin123"
    } | ConvertTo-Json
    
    $loginResponse = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body $loginData
    $token = $loginResponse.token
    
    Write-Host "Connexion réussie !" -ForegroundColor Green
    
    # 2. Créer une nouvelle clé API
    $headers = @{ "Authorization" = "Bearer $token" }
    $createData = @{
        name = "Clé pour test DELETE"
    } | ConvertTo-Json
    
    $createResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys" -Method POST -ContentType "application/json" -Body $createData -Headers $headers
    $newKeyId = $createResponse.apiKey.id
    
    Write-Host "Nouvelle clé créée avec ID: $newKeyId" -ForegroundColor Green
    
    Write-Host "Configuration Postman:" -ForegroundColor Yellow
    Write-Host "Méthode: DELETE" -ForegroundColor White
    Write-Host "URL: $baseUrl/api-keys/$newKeyId" -ForegroundColor White
    Write-Host "Header: Authorization: Bearer $token" -ForegroundColor White
    
} catch {
    Write-Host "Erreur: $($_.Exception.Message)" -ForegroundColor Red
}
