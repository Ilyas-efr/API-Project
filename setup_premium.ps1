# Script pour configurer les fonctionnalités PREMIUM
Write-Host "=== Configuration des fonctionnalités PREMIUM ===" -ForegroundColor Green

Write-Host "`n1. Instructions pour Supabase:" -ForegroundColor Yellow
Write-Host "Exécutez cette requête SQL dans Supabase:" -ForegroundColor White
Write-Host ""
Write-Host "-- Ajouter les nouvelles permissions aux rôles" -ForegroundColor Cyan
Write-Host "ALTER TABLE roles ADD COLUMN can_upload_images BOOLEAN DEFAULT false;" -ForegroundColor White
Write-Host "ALTER TABLE roles ADD COLUMN can_get_bestsellers BOOLEAN DEFAULT false;" -ForegroundColor White
Write-Host ""
Write-Host "-- Créer le rôle PREMIUM" -ForegroundColor Cyan
Write-Host "INSERT INTO roles (nom, can_post_login, can_get_my_user, can_get_users, can_post_products, can_upload_images, can_get_bestsellers)" -ForegroundColor White
Write-Host "VALUES ('PREMIUM', true, true, true, true, true, true);" -ForegroundColor White
Write-Host ""
Write-Host "-- Mettre à jour les permissions des rôles existants" -ForegroundColor Cyan
Write-Host "UPDATE roles SET can_upload_images = false, can_get_bestsellers = false WHERE nom = 'ADMIN';" -ForegroundColor White
Write-Host "UPDATE roles SET can_upload_images = false, can_get_bestsellers = false WHERE nom = 'USER';" -ForegroundColor White
Write-Host "UPDATE roles SET can_upload_images = false, can_get_bestsellers = false WHERE nom = 'BAN';" -ForegroundColor White
Write-Host ""
Write-Host "-- Ajouter la colonne image_path à la table products" -ForegroundColor Cyan
Write-Host "ALTER TABLE products ADD COLUMN image_path VARCHAR(500);" -ForegroundColor White

Write-Host "`n2. Une fois le SQL exécuté, relancez:" -ForegroundColor Yellow
Write-Host "node create_premium_user.js" -ForegroundColor Cyan
Write-Host ".\test_premium.ps1" -ForegroundColor Cyan

Write-Host "`n3. Fonctionnalités PREMIUM disponibles:" -ForegroundColor Green
Write-Host "   - Upload d'images lors de la création de produits" -ForegroundColor White
Write-Host "   - Endpoint GET /my-bestsellers pour les meilleures ventes" -ForegroundColor White
Write-Host "   - Statistiques détaillées des ventes" -ForegroundColor White
Write-Host "   - Permissions exclusives aux utilisateurs PREMIUM" -ForegroundColor White

Write-Host "`n=== Instructions terminées ===" -ForegroundColor Green
