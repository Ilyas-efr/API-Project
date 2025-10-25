# Test de connexion utilisateur PREMIUM
Write-Host "=== Test de connexion utilisateur PREMIUM ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # 1. Login utilisateur PREMIUM
    Write-Host "`n1. Connexion utilisateur PREMIUM..." -ForegroundColor Yellow
    $loginData = @{
        email = "premium@example.com"
        motDePasse = "password"
    } | ConvertTo-Json
    
    $loginResponse = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body $loginData
    $token = $loginResponse.token
    
    Write-Host "✅ Connexion PREMIUM réussie !" -ForegroundColor Green
    Write-Host "Token: $($token.Substring(0, 20))..." -ForegroundColor Cyan
    
    # 2. Vérifier les informations utilisateur
    Write-Host "`n2. Informations utilisateur PREMIUM..." -ForegroundColor Yellow
    $headers = @{ "Authorization" = "Bearer $token" }
    $userInfo = Invoke-RestMethod -Uri "$baseUrl/my-user" -Method GET -Headers $headers
    
    Write-Host "✅ Informations récupérées :" -ForegroundColor Green
    Write-Host "   Nom: $($userInfo.user.nom)" -ForegroundColor Cyan
    Write-Host "   Email: $($userInfo.user.email)" -ForegroundColor Cyan
    Write-Host "   Rôle: $($userInfo.user.role.nom)" -ForegroundColor Cyan
    
    # 3. Vérifier les permissions PREMIUM
    Write-Host "`n3. Permissions PREMIUM :" -ForegroundColor Yellow
    $role = $userInfo.user.role
    Write-Host "   - Upload d'images: $($role.can_upload_images)" -ForegroundColor Cyan
    Write-Host "   - Bestsellers: $($role.can_get_bestsellers)" -ForegroundColor Cyan
    Write-Host "   - Création produits: $($role.can_post_products)" -ForegroundColor Cyan
    Write-Host "   - Gestion utilisateurs: $($role.can_get_users)" -ForegroundColor Cyan
    
    # 4. Test de l'endpoint bestsellers
    Write-Host "`n4. Test de l'endpoint bestsellers..." -ForegroundColor Yellow
    try {
        $bestsellers = Invoke-RestMethod -Uri "$baseUrl/my-bestsellers" -Method GET -Headers $headers
        Write-Host "✅ Bestsellers accessible !" -ForegroundColor Green
        Write-Host "   Total produits: $($bestsellers.statistics.totalProducts)" -ForegroundColor Cyan
        Write-Host "   Total ventes: $($bestsellers.statistics.totalSales)" -ForegroundColor Cyan
    } catch {
        Write-Host "❌ Erreur bestsellers: $($_.Exception.Message)" -ForegroundColor Red
    }
    
    # 5. Test avec utilisateur normal (doit échouer)
    Write-Host "`n5. Test avec utilisateur normal (doit échouer)..." -ForegroundColor Yellow
    $normalLogin = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body '{"email":"testuser@example.com","motDePasse":"password123"}'
    $normalToken = $normalLogin.token
    $normalHeaders = @{ "Authorization" = "Bearer $normalToken" }
    
    try {
        $normalBestsellers = Invoke-RestMethod -Uri "$baseUrl/my-bestsellers" -Method GET -Headers $normalHeaders
        Write-Host "❌ L'utilisateur normal a accès aux bestsellers (problème de sécurité)" -ForegroundColor Red
    } catch {
        Write-Host "✅ L'utilisateur normal n'a pas accès aux bestsellers (correct)" -ForegroundColor Green
    }
    
    Write-Host "`n=== Test PREMIUM terminé avec succès ===" -ForegroundColor Green
    Write-Host "`n🎯 Utilisateur PREMIUM configuré :" -ForegroundColor Cyan
    Write-Host "   Email: premium@example.com" -ForegroundColor White
    Write-Host "   Mot de passe: password" -ForegroundColor White
    Write-Host "   Token: $($token.Substring(0, 30))..." -ForegroundColor White
    
} catch {
    Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Détails: $($_.Exception.Response)" -ForegroundColor Red
}
