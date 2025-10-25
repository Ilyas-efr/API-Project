const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

const supabase = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_ANON_KEY);

async function createPremiumUser() {
  try {
    console.log('🚀 Création d\'un utilisateur PREMIUM...');

    // Vérifier que le rôle PREMIUM existe
    const { data: premiumRole, error: roleError } = await supabase
      .from('roles')
      .select('id')
      .eq('nom', 'PREMIUM')
      .single();

    if (roleError || !premiumRole) {
      console.error('❌ Le rôle PREMIUM n\'existe pas. Veuillez d\'abord exécuter le SQL pour créer le rôle.');
      return;
    }

    // Créer l'utilisateur PREMIUM
    const { data: user, error } = await supabase
      .from('users')
      .insert([
        {
          nom: 'Premium User',
          email: 'premium@example.com',
          mot_de_passe: '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', // password: "password"
          role_id: premiumRole.id,
          created_at: new Date().toISOString()
        }
      ])
      .select(`
        id,
        nom,
        email,
        role_id,
        roles (
          id,
          nom,
          can_post_login,
          can_get_my_user,
          can_get_users,
          can_post_products,
          can_upload_images,
          can_get_bestsellers
        )
      `);

    if (error) {
      console.error('❌ Erreur lors de la création de l\'utilisateur PREMIUM:', error);
      return;
    }

    console.log('✅ Utilisateur PREMIUM créé avec succès !');
    console.log('📧 Email: premium@example.com');
    console.log('🔑 Mot de passe: password');
    console.log('👑 Rôle: PREMIUM');
    console.log('🎯 Permissions:');
    console.log('   - can_post_login:', user[0].roles.can_post_login);
    console.log('   - can_get_my_user:', user[0].roles.can_get_my_user);
    console.log('   - can_get_users:', user[0].roles.can_get_users);
    console.log('   - can_post_products:', user[0].roles.can_post_products);
    console.log('   - can_upload_images:', user[0].roles.can_upload_images);
    console.log('   - can_get_bestsellers:', user[0].roles.can_get_bestsellers);

  } catch (error) {
    console.error('❌ Erreur:', error);
  }
}

createPremiumUser();
