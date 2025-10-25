const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const supabase = require('../config/supabase');

// Middleware d'authentification hybride (JWT + API Key)
const authenticateHybrid = async (req, res, next) => {
  try {
    const authHeader = req.headers['authorization'];
    const apiKey = req.headers['x-api-key'];

    // Vérifier si c'est une authentification par API Key
    if (apiKey) {
        const { data: apiKeyData, error } = await supabase
        .from('api_keys')
        .select(`
          id,
          user_id,
          name,
          is_active,
          last_used_at,
          users (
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
          )
        `)
        .eq('key_value', apiKey)
        .eq('is_active', true)
        .single();

      if (error || !apiKeyData) {
        return res.status(401).json({ error: 'Clé API invalide ou inactive' });
      }

      // Mettre à jour la dernière utilisation
      await supabase
        .from('api_keys')
        .update({ last_used_at: new Date().toISOString() })
        .eq('id', apiKeyData.id);

      // Ajouter les informations utilisateur à la requête
      req.user = {
        id: apiKeyData.users.id,
        nom: apiKeyData.users.nom,
        email: apiKeyData.users.email,
        role: apiKeyData.users.roles,
        authType: 'api_key',
        apiKeyId: apiKeyData.id,
        apiKeyName: apiKeyData.name
      };

      return next();
    }

    // Vérifier si c'est une authentification par JWT
    if (authHeader && authHeader.startsWith('Bearer ')) {
      const token = authHeader.split(' ')[1];

      try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        
        // Vérifier que l'utilisateur existe toujours
        const { data: user, error } = await supabase
          .from('users')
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
          `)
          .eq('id', decoded.userId)
          .single();

        if (error || !user) {
          return res.status(401).json({ error: 'Token invalide ou utilisateur introuvable' });
        }

        // Ajouter les informations utilisateur à la requête
        req.user = {
          id: user.id,
          nom: user.nom,
          email: user.email,
          role: user.roles,
          authType: 'jwt'
        };

        return next();
      } catch (jwtError) {
        if (jwtError.name === 'TokenExpiredError') {
          return res.status(401).json({ error: 'Token expiré' });
        }
        return res.status(403).json({ error: 'Token invalide' });
      }
    }

    // Aucune authentification fournie
    return res.status(401).json({ error: 'Authentification requise (JWT ou API Key)' });

  } catch (error) {
    console.error('Erreur lors de l\'authentification hybride:', error);
    res.status(500).json({ error: 'Erreur interne du serveur' });
  }
};

// Fonction pour générer une clé API unique
const generateApiKey = () => {
  const prefix = 'ak_';
  const randomBytes = crypto.randomBytes(32);
  const key = prefix + randomBytes.toString('hex');
  return key;
};

// Middleware pour vérifier les permissions (compatible avec l'ancien système)
const checkPermission = (permission) => {
  return async (req, res, next) => {
    try {
      // L'utilisateur doit être authentifié (vérifié par authenticateHybrid)
      if (!req.user) {
        return res.status(401).json({ error: 'Authentification requise' });
      }

      const role = req.user.role;

      // Vérifier la permission spécifique
      if (!role[permission]) {
        return res.status(403).json({ 
          error: `Permission refusée. Rôle '${role.nom}' n'a pas la permission '${permission}'` 
        });
      }

      next();

    } catch (error) {
      console.error('Erreur lors de la vérification des permissions:', error);
      res.status(500).json({ error: 'Erreur interne du serveur' });
    }
  };
};

module.exports = { authenticateHybrid, generateApiKey, checkPermission };
