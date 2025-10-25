const supabase = require('../config/supabase');

// Middleware de vérification des permissions
const checkPermission = (permission) => {
  return async (req, res, next) => {
    try {
      // L'utilisateur doit être authentifié (vérifié par authenticateToken)
      if (!req.user) {
        return res.status(401).json({ error: 'Authentification requise' });
      }

      // Récupérer le rôle de l'utilisateur
      const { data: userRole, error } = await supabase
        .from('users')
        .select(`
          role_id,
          roles (
            id,
            nom,
            can_post_login,
            can_get_my_user,
            can_get_users,
            can_post_products
          )
        `)
        .eq('id', req.user.id)
        .single();

      if (error || !userRole || !userRole.roles) {
        return res.status(403).json({ error: 'Rôle utilisateur introuvable' });
      }

      const role = userRole.roles;

      // Vérifier la permission spécifique
      if (!role[permission]) {
        return res.status(403).json({ 
          error: `Permission refusée. Rôle '${role.nom}' n'a pas la permission '${permission}'` 
        });
      }

      // Ajouter les informations du rôle à la requête
      req.user.role = role;
      next();

    } catch (error) {
      console.error('Erreur lors de la vérification des permissions:', error);
      res.status(500).json({ error: 'Erreur interne du serveur' });
    }
  };
};

// Middleware pour vérifier si l'utilisateur est banni
const checkNotBanned = async (req, res, next) => {
  try {
    if (!req.user) {
      return res.status(401).json({ error: 'Authentification requise' });
    }

    const { data: userRole, error } = await supabase
      .from('users')
      .select(`
        role_id,
        roles (
          id,
          nom,
          can_post_login,
          can_get_my_user,
          can_get_users
        )
      `)
      .eq('id', req.user.id)
      .single();

    if (error || !userRole || !userRole.roles) {
      return res.status(403).json({ error: 'Rôle utilisateur introuvable' });
    }

    const role = userRole.roles;

    // Vérifier si l'utilisateur est banni
    if (role.nom === 'BAN') {
      return res.status(403).json({ 
        error: 'Compte banni. Accès refusé.' 
      });
    }

    req.user.role = role;
    next();

  } catch (error) {
    console.error('Erreur lors de la vérification du statut:', error);
    res.status(500).json({ error: 'Erreur interne du serveur' });
  }
};

module.exports = { checkPermission, checkNotBanned };
