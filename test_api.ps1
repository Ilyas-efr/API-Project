# Script de test pour l'API
Write-Host "=== Test de l'API Express Supabase ===" -ForegroundColor Green

# 1. Test Health Check
Write-Host "`n1. Test Health Check..." -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "http://localhost:3000/health" -Method GET
    Write-Host "✅ Health Check: $($health | ConvertTo-Json)" -ForegroundColor Green
} catch {
    Write-Host "❌ Health Check failed: $($_.Exception.Message)" -ForegroundColor Red
}

# 2. Test Register
Write-Host "`n2. Test Register..." -ForegroundColor Yellow
try {
    $register = Invoke-RestMethod -Uri "http://localhost:3000/register" -Method POST -ContentType "application/json" -Body '{"nom":"Test User","email":"test@example.com","motDePasse":"password123"}'
    Write-Host "✅ Register: $($register | ConvertTo-Json)" -ForegroundColor Green
} catch {
    Write-Host "❌ Register failed: $($_.Exception.Message)" -ForegroundColor Red
}

# 3. Test Login
Write-Host "`n3. Test Login..." -ForegroundColor Yellow
try {
    $login = Invoke-RestMethod -Uri "http://localhost:3000/login" -Method POST -ContentType "application/json" -Body '{"email":"test@example.com","motDePasse":"password123"}'
    Write-Host "✅ Login: $($login | ConvertTo-Json)" -ForegroundColor Green
    
    # Sauvegarder le token pour les tests suivants
    $token = $login.token
    Write-Host "Token JWT: $token" -ForegroundColor Cyan
} catch {
    Write-Host "❌ Login failed: $($_.Exception.Message)" -ForegroundColor Red
    exit
}

# 4. Test My User Info
Write-Host "`n4. Test My User Info..." -ForegroundColor Yellow
try {
    $headers = @{ "Authorization" = "Bearer $token" }
    $myUser = Invoke-RestMethod -Uri "http://localhost:3000/my-user" -Method GET -Headers $headers
    Write-Host "✅ My User: $($myUser | ConvertTo-Json)" -ForegroundColor Green
} catch {
    Write-Host "❌ My User failed: $($_.Exception.Message)" -ForegroundColor Red
}

# 5. Test Get All Users
Write-Host "`n5. Test Get All Users..." -ForegroundColor Yellow
try {
    $headers = @{ "Authorization" = "Bearer $token" }
    $users = Invoke-RestMethod -Uri "http://localhost:3000/users" -Method GET -Headers $headers
    Write-Host "✅ All Users: $($users | ConvertTo-Json)" -ForegroundColor Green
} catch {
    Write-Host "❌ All Users failed: $($_.Exception.Message)" -ForegroundColor Red
}

# 6. Test Change Password
Write-Host "`n6. Test Change Password..." -ForegroundColor Yellow
try {
    $headers = @{ "Authorization" = "Bearer $token"; "Content-Type" = "application/json" }
    $changePassword = Invoke-RestMethod -Uri "http://localhost:3000/change-password" -Method POST -Headers $headers -Body '{"ancienMotDePasse":"password123","nouveauMotDePasse":"newpassword456"}'
    Write-Host "✅ Change Password: $($changePassword | ConvertTo-Json)" -ForegroundColor Green
} catch {
    Write-Host "❌ Change Password failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== Tests terminés ===" -ForegroundColor Green
