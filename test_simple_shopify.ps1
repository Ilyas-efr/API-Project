# Test simple Shopify
Write-Host "=== Test Shopify Partie 4 ===" -ForegroundColor Green

# Test Health Check
Write-Host "`n1. Health Check..." -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "http://localhost:3000/health" -Method GET
    Write-Host "SUCCESS: $($health.test)" -ForegroundColor Green
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

# Test Login
Write-Host "`n2. Login..." -ForegroundColor Yellow
try {
    $login = Invoke-RestMethod -Uri "http://localhost:3000/login" -Method POST -ContentType "application/json" -Body '{"email":"johzn@example.com","motDePasse":"motdepasse123"}'
    Write-Host "SUCCESS: Login OK" -ForegroundColor Green
    $token = $login.token
    Write-Host "Token: $($token.Substring(0,20))..." -ForegroundColor Cyan
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

# Test Get My Products
Write-Host "`n3. Get My Products..." -ForegroundColor Yellow
try {
    $headers = @{ "Authorization" = "Bearer $token" }
    $myProducts = Invoke-RestMethod -Uri "http://localhost:3000/my-products" -Method GET -Headers $headers
    Write-Host "SUCCESS: $($myProducts.count) produits" -ForegroundColor Green
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== Test termine ===" -ForegroundColor Green
