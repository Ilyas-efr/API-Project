require('dotenv').config();
const jwt = require('jsonwebtoken');

// Configuration
const JWT_SECRET = process.env.JWT_SECRET || 'your_super_secret_jwt_key_here_change_in_production';

// Fonction pour générer un token JWT
function generateJWTToken(userId, email, role = 'USER') {
  const payload = {
    userId: userId,
    email: email,
    role: role
  };

  const token = jwt.sign(payload, JWT_SECRET, { expiresIn: '1h' });
  return token;
}

// Générer différents tokens pour les tests
console.log('🔑 Génération de tokens JWT pour les tests Postman\n');

// Token pour utilisateur ADMIN
const adminToken = generateJWTToken(1, 'admin@example.com', 'ADMIN');
console.log('👑 Token ADMIN:');
console.log(adminToken);
console.log('');

// Token pour utilisateur PREMIUM
const premiumToken = generateJWTToken(2, 'premium@example.com', 'PREMIUM');
console.log('⭐ Token PREMIUM:');
console.log(premiumToken);
console.log('');

// Token pour utilisateur normal
const userToken = generateJWTToken(3, 'user@example.com', 'USER');
console.log('👤 Token USER:');
console.log(userToken);
console.log('');

// Token pour utilisateur BAN
const banToken = generateJWTToken(4, 'ban@example.com', 'BAN');
console.log('🚫 Token BAN:');
console.log(banToken);
console.log('');

console.log('📋 Instructions pour Postman:');
console.log('1. Copiez le token souhaité');
console.log('2. Dans Postman, allez dans l\'onglet "Headers"');
console.log('3. Ajoutez: Key = "Authorization", Value = "Bearer [TOKEN]"');
console.log('4. Ou utilisez directement dans l\'onglet "Authorization" > "Bearer Token"');
console.log('');

console.log('🎯 Exemples d\'utilisation:');
console.log('Authorization: Bearer ' + adminToken.substring(0, 50) + '...');
console.log('');

// Vérifier la validité des tokens
console.log('🔍 Vérification des tokens:');
try {
  const decodedAdmin = jwt.verify(adminToken, JWT_SECRET);
  console.log('✅ Token ADMIN valide:', decodedAdmin);
} catch (error) {
  console.log('❌ Token ADMIN invalide:', error.message);
}

try {
  const decodedPremium = jwt.verify(premiumToken, JWT_SECRET);
  console.log('✅ Token PREMIUM valide:', decodedPremium);
} catch (error) {
  console.log('❌ Token PREMIUM invalide:', error.message);
}
