# Script de test pour la Partie 3 - Les rôles
Write-Host "=== Test de la Partie 3 - Système de rôles ===" -ForegroundColor Green

# 1. Test Health Check
Write-Host "`n1. Test Health Check..." -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "http://localhost:3000/health" -Method GET
    Write-Host "✅ Health Check: $($health | ConvertTo-Json)" -ForegroundColor Green
} catch {
    Write-Host "❌ Health Check failed: $($_.Exception.Message)" -ForegroundColor Red
}

# 2. Test Login avec utilisateur existant
Write-Host "`n2. Test Login avec utilisateur existant..." -ForegroundColor Yellow
try {
    $login = Invoke-RestMethod -Uri "http://localhost:3000/login" -Method POST -ContentType "application/json" -Body '{"email":"johzn@example.com","motDePasse":"motdepasse123"}'
    Write-Host "✅ Login: $($login | ConvertTo-Json)" -ForegroundColor Green
    
    # Sauvegarder le token
    $token = $login.token
    Write-Host "Token JWT: $token" -ForegroundColor Cyan
} catch {
    Write-Host "❌ Login failed: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

# 3. Test My User Info
Write-Host "`n3. Test My User Info..." -ForegroundColor Yellow
try {
    $headers = @{ "Authorization" = "Bearer $token" }
    $myUser = Invoke-RestMethod -Uri "http://localhost:3000/my-user" -Method GET -Headers $headers
    Write-Host "✅ My User: $($myUser | ConvertTo-Json)" -ForegroundColor Green
} catch {
    Write-Host "❌ My User failed: $($_.Exception.Message)" -ForegroundColor Red
}

# 4. Test Get All Users
Write-Host "`n4. Test Get All Users..." -ForegroundColor Yellow
try {
    $headers = @{ "Authorization" = "Bearer $token" }
    $users = Invoke-RestMethod -Uri "http://localhost:3000/users" -Method GET -Headers $headers
    Write-Host "✅ All Users: $($users | ConvertTo-Json)" -ForegroundColor Green
} catch {
    Write-Host "❌ All Users failed: $($_.Exception.Message)" -ForegroundColor Red
}

# 5. Test des endpoints admin (sans permissions)
Write-Host "`n5. Test des endpoints admin (sans permissions)..." -ForegroundColor Yellow
try {
    $headers = @{ "Authorization" = "Bearer $token" }
    $adminRoles = Invoke-RestMethod -Uri "http://localhost:3000/admin/roles" -Method GET -Headers $headers
    Write-Host "✅ Admin Roles: $($adminRoles | ConvertTo-Json)" -ForegroundColor Green
} catch {
    Write-Host "❌ Admin Roles failed (attendu): $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host "`n=== Tests de base terminés ===" -ForegroundColor Green
Write-Host "`n📋 Prochaines étapes :" -ForegroundColor Cyan
Write-Host "1. Exécuter le SQL dans Supabase pour créer la table roles" -ForegroundColor White
Write-Host "2. Créer les utilisateurs ADMIN et BAN" -ForegroundColor White
Write-Host "3. Tester les permissions avec les differents roles" -ForegroundColor White
