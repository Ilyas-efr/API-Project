# Test de la Partie 4 - Shopify
Write-Host "=== Test Partie 4 - Shopify ===" -ForegroundColor Green

# 1. Test Health Check
Write-Host "`n1. Health Check..." -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "http://localhost:3000/health" -Method GET
    Write-Host "SUCCESS: $($health.test)" -ForegroundColor Green
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

# 2. Test Login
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

# 3. Test Get My Products (sans produits)
Write-Host "`n3. Get My Products..." -ForegroundColor Yellow
try {
    $headers = @{ "Authorization" = "Bearer $token" }
    $myProducts = Invoke-RestMethod -Uri "http://localhost:3000/my-products" -Method GET -Headers $headers
    Write-Host "SUCCESS: $($myProducts.count) produits trouves" -ForegroundColor Green
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

# 4. Test Get All Products
Write-Host "`n4. Get All Products..." -ForegroundColor Yellow
try {
    $allProducts = Invoke-RestMethod -Uri "http://localhost:3000/products" -Method GET -Headers $headers
    Write-Host "SUCCESS: $($allProducts.count) produits trouves" -ForegroundColor Green
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

# 5. Test Create Product (sans Shopify configuré)
Write-Host "`n5. Create Product (sans Shopify)..." -ForegroundColor Yellow
try {
    $productData = @{
        title = "Test Product"
        price = 19.99
        description = "Description du test"
        vendor = "Test Vendor"
        type = "Test"
        inventory_quantity = 5
    } | ConvertTo-Json

    $createProduct = Invoke-RestMethod -Uri "http://localhost:3000/products" -Method POST -ContentType "application/json" -Body $productData -Headers $headers
    Write-Host "SUCCESS: Produit cree" -ForegroundColor Green
} catch {
    Write-Host "ERROR (attendu sans Shopify): $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host "`n=== Test termine ===" -ForegroundColor Green
Write-Host "`n📋 Prochaines etapes :" -ForegroundColor Cyan
Write-Host "1. Executer le SQL dans Supabase pour creer la table products" -ForegroundColor White
Write-Host "2. Configurer Shopify Partner et obtenir les cles API" -ForegroundColor White
Write-Host "3. Ajouter les variables Shopify dans .env" -ForegroundColor White
Write-Host "4. Tester la creation de produits avec Shopify" -ForegroundColor White
