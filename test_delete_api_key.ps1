# Test de suppression de clé API
Write-Host "=== Test de suppression de clé API ===" -ForegroundColor Green

$baseUrl = "http://localhost:3000"

try {
    # 1. Login pour obtenir un token
    Write-Host "`n1. Connexion utilisateur..." -ForegroundColor Yellow
    $loginData = @{
        email = "testuser@example.com"
        motDePasse = "password123"
    } | ConvertTo-Json
    
    $loginResponse = Invoke-RestMethod -Uri "$baseUrl/login" -Method POST -ContentType "application/json" -Body $loginData
    $token = $loginResponse.token
    
    Write-Host "✅ Connexion réussie !" -ForegroundColor Green
    Write-Host "Token: $($token.Substring(0, 20))..." -ForegroundColor Cyan
    
    # 2. Lister les clés API existantes
    Write-Host "`n2. Liste des clés API existantes..." -ForegroundColor Yellow
    $headers = @{ "Authorization" = "Bearer $token" }
    
    try {
        $apiKeys = Invoke-RestMethod -Uri "$baseUrl/api-keys" -Method GET -Headers $headers
        Write-Host "✅ Clés API récupérées :" -ForegroundColor Green
        Write-Host "   Nombre de clés: $($apiKeys.count)" -ForegroundColor Cyan
        
        if ($apiKeys.apiKeys.Count -gt 0) {
            foreach ($key in $apiKeys.apiKeys) {
                Write-Host "   - ID: $($key.id), Nom: $($key.name), Actif: $($key.is_active)" -ForegroundColor Cyan
            }
            
            # 3. Tenter de supprimer la première clé
            $firstKeyId = $apiKeys.apiKeys[0].id
            Write-Host "`n3. Suppression de la clé ID: $firstKeyId..." -ForegroundColor Yellow
            
            try {
                $deleteResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys/$firstKeyId" -Method DELETE -Headers $headers
                Write-Host "✅ Suppression réussie !" -ForegroundColor Green
                Write-Host "   Message: $($deleteResponse.message)" -ForegroundColor Cyan
                
                # 4. Vérifier que la clé a bien été supprimée
                Write-Host "`n4. Vérification de la suppression..." -ForegroundColor Yellow
                $updatedKeys = Invoke-RestMethod -Uri "$baseUrl/api-keys" -Method GET -Headers $headers
                Write-Host "✅ Nouvelles clés API :" -ForegroundColor Green
                Write-Host "   Nombre de clés: $($updatedKeys.count)" -ForegroundColor Cyan
                
            } catch {
                Write-Host "❌ Erreur lors de la suppression:" -ForegroundColor Red
                Write-Host "   Status: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
                Write-Host "   Message: $($_.Exception.Message)" -ForegroundColor Red
                
                # Afficher le contenu de la réponse d'erreur
                if ($_.Exception.Response) {
                    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
                    $responseBody = $reader.ReadToEnd()
                    Write-Host "   Détails: $responseBody" -ForegroundColor Red
                }
            }
        } else {
            Write-Host "⚠️ Aucune clé API trouvée. Créons-en une d'abord..." -ForegroundColor Yellow
            
            # Créer une clé API
            $createData = @{
                name = "Test Key for Deletion"
            } | ConvertTo-Json
            
            $createResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys" -Method POST -ContentType "application/json" -Body $createData -Headers $headers
            Write-Host "✅ Clé API créée avec ID: $($createResponse.apiKey.id)" -ForegroundColor Green
            
            # Maintenant essayer de la supprimer
            $newKeyId = $createResponse.apiKey.id
            Write-Host "`nSuppression de la nouvelle clé ID: $newKeyId..." -ForegroundColor Yellow
            
            try {
                $deleteResponse = Invoke-RestMethod -Uri "$baseUrl/api-keys/$newKeyId" -Method DELETE -Headers $headers
                Write-Host "✅ Suppression réussie !" -ForegroundColor Green
                Write-Host "   Message: $($deleteResponse.message)" -ForegroundColor Cyan
            } catch {
                Write-Host "❌ Erreur lors de la suppression de la nouvelle clé:" -ForegroundColor Red
                Write-Host "   Status: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
                Write-Host "   Message: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
        
    } catch {
        Write-Host "❌ Erreur lors de la récupération des clés API:" -ForegroundColor Red
        Write-Host "   Message: $($_.Exception.Message)" -ForegroundColor Red
    }
    
} catch {
    Write-Host "❌ Erreur de connexion:" -ForegroundColor Red
    Write-Host "   Message: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== Test terminé ===" -ForegroundColor Green
