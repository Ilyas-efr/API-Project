# Test des fonctionnalités PREMIUM - Partie 7
Write-Host "=== Test des fonctionnalités PREMIUM - Partie 7 ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # 1. Login utilisateur PREMIUM
    Write-Host "`n1. Login utilisateur PREMIUM..." -ForegroundColor Yellow
    $login = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body '{"email":"premium@example.com","motDePasse":"password"}'
    $token = $login.token
    $headers = @{ "Authorization" = "Bearer $token" }
    Write-Host "✅ Login PREMIUM réussi" -ForegroundColor Green
    Write-Host "Rôle: $($login.user.role.nom)" -ForegroundColor Cyan
    
    # 2. Test de l'endpoint my-bestsellers
    Write-Host "`n2. Test de l'endpoint my-bestsellers..." -ForegroundColor Yellow
    $bestsellers = Invoke-RestMethod -Uri "$baseUrl/my-bestsellers" -Method GET -Headers $headers
    Write-Host "✅ Bestsellers récupérés avec succès" -ForegroundColor Green
    Write-Host "   Total produits: $($bestsellers.statistics.totalProducts)" -ForegroundColor Cyan
    Write-Host "   Total ventes: $($bestsellers.statistics.totalSales)" -ForegroundColor Cyan
    if ($bestsellers.statistics.bestSeller) {
        Write-Host "   Meilleur vendeur: $($bestsellers.statistics.bestSeller.title) ($($bestsellers.statistics.bestSeller.sales) ventes)" -ForegroundColor Cyan
    }
    
    # 3. Test avec utilisateur normal (doit échouer)
    Write-Host "`n3. Test avec utilisateur normal (doit échouer)..." -ForegroundColor Yellow
    $normalLogin = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body '{"email":"testuser@example.com","motDePasse":"password123"}'
    $normalToken = $normalLogin.token
    $normalHeaders = @{ "Authorization" = "Bearer $normalToken" }
    
    try {
        $normalBestsellers = Invoke-RestMethod -Uri "$baseUrl/my-bestsellers" -Method GET -Headers $normalHeaders
        Write-Host "❌ L'utilisateur normal a accès aux bestsellers (problème de sécurité)" -ForegroundColor Red
    } catch {
        Write-Host "✅ L'utilisateur normal n'a pas accès aux bestsellers (correct)" -ForegroundColor Green
    }
    
    # 4. Test de création de produit avec image (simulation)
    Write-Host "`n4. Test de création de produit avec image..." -ForegroundColor Yellow
    Write-Host "⚠️  Note: L'upload d'image nécessite un fichier réel" -ForegroundColor Yellow
    Write-Host "   Pour tester l'upload d'image, utilisez Postman avec un fichier" -ForegroundColor White
    
    # 5. Vérification des permissions
    Write-Host "`n5. Vérification des permissions PREMIUM..." -ForegroundColor Yellow
    $userInfo = Invoke-RestMethod -Uri "$baseUrl/my-user" -Method GET -Headers $headers
    $role = $userInfo.user.role
    Write-Host "✅ Permissions PREMIUM:" -ForegroundColor Green
    Write-Host "   - Upload d'images: $($role.can_upload_images)" -ForegroundColor Cyan
    Write-Host "   - Bestsellers: $($role.can_get_bestsellers)" -ForegroundColor Cyan
    Write-Host "   - Création produits: $($role.can_post_products)" -ForegroundColor Cyan
    
    Write-Host "`n=== Test des fonctionnalités PREMIUM terminé ===" -ForegroundColor Green
    Write-Host "`n🎯 Fonctionnalités PREMIUM disponibles:" -ForegroundColor Cyan
    Write-Host "1. Upload d'images lors de la création de produits" -ForegroundColor White
    Write-Host "2. Endpoint GET /my-bestsellers pour les meilleures ventes" -ForegroundColor White
    Write-Host "3. Statistiques détaillées des ventes" -ForegroundColor White
    
} catch {
    Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Détails: $($_.Exception.Response)" -ForegroundColor Red
}
