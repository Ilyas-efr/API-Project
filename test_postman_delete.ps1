# Test simple pour Postman
Write-Host "=== Test pour Postman DELETE API Key ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

# 1. Login
$loginData = @{
    email = "admin@example.com"
    motDePasse = "admin123"
} | ConvertTo-Json

$loginResponse = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body $loginData
$token = $loginResponse.token

Write-Host "Token pour Postman: $token" -ForegroundColor Cyan

# 2. Créer une clé API
$headers = @{ "Authorization" = "Bearer $token" }
$createData = @{
    name = "Test Postman Key"
} | ConvertTo-Json

$createResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys" -Method POST -ContentType "application/json" -Body $createData -Headers $headers
$keyId = $createResponse.apiKey.id

Write-Host "Clé API créée avec ID: $keyId" -ForegroundColor Green

# 3. Afficher la commande DELETE pour Postman
Write-Host "`n=== Commande pour Postman ===" -ForegroundColor Yellow
Write-Host "Méthode: DELETE" -ForegroundColor White
Write-Host "URL: $baseUrl/api-keys/$keyId" -ForegroundColor White
Write-Host "Header: Authorization: Bearer $token" -ForegroundColor White
Write-Host "Body: (aucun)" -ForegroundColor White

Write-Host "`n✅ Copiez ces informations dans Postman !" -ForegroundColor Green
