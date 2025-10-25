require('dotenv').config();
const bcrypt = require('bcryptjs');
const supabase = require('./config/supabase');

async function createDefaultUsers() {
  try {
    console.log('🚀 Création des utilisateurs par défaut...');

    // Créer l'utilisateur ADMIN
    const adminPassword = await bcrypt.hash('admin123', 10);
    const { data: adminUser, error: adminError } = await supabase
      .from('users')
      .insert([
        {
          nom: 'Administrateur',
          email: 'admin@example.com',
          mot_de_passe: adminPassword,
          role_id: 1, // ADMIN
          created_at: new Date().toISOString()
        }
      ])
      .select();

    if (adminError) {
      console.error('❌ Erreur création ADMIN:', adminError);
    } else {
      console.log('✅ Utilisateur ADMIN créé:', adminUser[0]);
    }

    // Créer l'utilisateur BAN
    const banPassword = await bcrypt.hash('ban123', 10);
    const { data: banUser, error: banError } = await supabase
      .from('users')
      .insert([
        {
          nom: 'Utilisateur Banni',
          email: 'ban@example.com',
          mot_de_passe: banPassword,
          role_id: 3, // BAN
          created_at: new Date().toISOString()
        }
      ])
      .select();

    if (banError) {
      console.error('❌ Erreur création BAN:', banError);
    } else {
      console.log('✅ Utilisateur BAN créé:', banUser[0]);
    }

    console.log('🎉 Création terminée !');
    console.log('\n📋 Comptes créés :');
    console.log('ADMIN: admin@example.com / admin123');
    console.log('BAN: ban@example.com / ban123');
    console.log('\n🔑 Utilisez ces comptes pour tester les rôles !');

  } catch (error) {
    console.error('❌ Erreur générale:', error);
  }
}

// Exécuter le script
createDefaultUsers();
