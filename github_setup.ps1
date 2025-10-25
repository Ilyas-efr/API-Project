# Script pour connecter le repository local à GitHub
Write-Host "=== Configuration GitHub Repository ===" -ForegroundColor Green

Write-Host "`n1. Créez d'abord le repository sur GitHub.com" -ForegroundColor Yellow
Write-Host "   - Allez sur github.com" -ForegroundColor White
Write-Host "   - Cliquez sur 'New repository'" -ForegroundColor White
Write-Host "   - Nom: api-project" -ForegroundColor White
Write-Host "   - Description: Complete API project with authentication, Shopify integration, API keys, and premium features" -ForegroundColor White
Write-Host "   - Choisissez Public ou Private" -ForegroundColor White
Write-Host "   - NE PAS cocher 'Initialize with README'" -ForegroundColor White
Write-Host "   - Cliquez sur 'Create repository'" -ForegroundColor White

Write-Host "`n2. Une fois créé, GitHub vous donnera des commandes comme:" -ForegroundColor Yellow
Write-Host "   git remote add origin https://github.com/[votre-username]/api-project.git" -ForegroundColor Cyan
Write-Host "   git branch -M main" -ForegroundColor Cyan
Write-Host "   git push -u origin main" -ForegroundColor Cyan

Write-Host "`n3. Exécutez ces commandes dans votre terminal:" -ForegroundColor Yellow
Write-Host "   (Remplacez [votre-username] par votre nom d'utilisateur GitHub)" -ForegroundColor White

Write-Host "`n4. Votre repository sera alors disponible sur GitHub !" -ForegroundColor Green

Write-Host "`n=== Instructions terminées ===" -ForegroundColor Green
