require('dotenv').config();
const supabase = require('./config/supabase');

async function updateRoles() {
  try {
    console.log('🚀 Mise à jour des rôles avec la permission can_post_products...');

    // Ajouter la colonne can_post_products à la table roles
    const { error: alterError } = await supabase
      .from('roles')
      .select('*')
      .limit(1);

    if (alterError) {
      console.log('⚠️ La colonne can_post_products n\'existe pas encore. Ajoutons-la...');
      
      // Note: En production, vous devriez exécuter cette requête SQL dans Supabase :
      console.log('📋 Exécutez cette requête SQL dans Supabase :');
      console.log(`
ALTER TABLE roles ADD COLUMN can_post_products BOOLEAN DEFAULT false;

UPDATE roles SET can_post_products = true WHERE nom = 'ADMIN';
UPDATE roles SET can_post_products = true WHERE nom = 'USER';
UPDATE roles SET can_post_products = false WHERE nom = 'BAN';
      `);
    } else {
      // Mettre à jour les rôles existants
      const { error: adminError } = await supabase
        .from('roles')
        .update({ can_post_products: true })
        .eq('nom', 'ADMIN');

      const { error: userError } = await supabase
        .from('roles')
        .update({ can_post_products: true })
        .eq('nom', 'USER');

      const { error: banError } = await supabase
        .from('roles')
        .update({ can_post_products: false })
        .eq('nom', 'BAN');

      if (adminError || userError || banError) {
        console.error('❌ Erreur lors de la mise à jour des rôles:', adminError || userError || banError);
      } else {
        console.log('✅ Rôles mis à jour avec succès !');
      }
    }

    console.log('🎉 Mise à jour terminée !');
    console.log('\n📋 Permissions mises à jour :');
    console.log('ADMIN: can_post_products = true');
    console.log('USER: can_post_products = true');
    console.log('BAN: can_post_products = false');

  } catch (error) {
    console.error('❌ Erreur générale:', error);
  }
}

// Exécuter le script
updateRoles();
