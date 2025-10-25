const express = require('express');
const bcrypt = require('bcryptjs');
const supabase = require('../config/supabase');
const { authenticateToken } = require('../middleware/auth');
const { checkPermission } = require('../middleware/permissions');

const router = express.Router();

// Middleware pour vérifier que l'utilisateur est ADMIN
const requireAdmin = [authenticateToken, checkPermission('can_get_users')];

// GET /admin/roles - Lister tous les rôles
router.get('/roles', requireAdmin, async (req, res) => {
  try {
    const { data: roles, error } = await supabase
      .from('roles')
      .select('*')
      .order('id');

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({ error: 'Erreur lors de la récupération des rôles' });
    }

    res.json({
      message: 'Rôles récupérés avec succès',
      roles: roles
    });

  } catch (error) {
    console.error('Erreur lors de la récupération des rôles:', error);
    res.status(500).json({ error: 'Erreur interne du serveur' });
  }
});

// GET /admin/users - Lister tous les utilisateurs avec leurs rôles
router.get('/users', requireAdmin, async (req, res) => {
  try {
    const { data: users, error } = await supabase
      .from('users')
      .select(`
        id,
        nom,
        email,
        created_at,
        role_id,
        roles (
          id,
          nom,
          can_post_login,
          can_get_my_user,
          can_get_users
        )
      `)
      .order('created_at', { ascending: false });

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({ error: 'Erreur lors de la récupération des utilisateurs' });
    }

    res.json({
      message: 'Utilisateurs récupérés avec succès',
      users: users,
      count: users.length
    });

  } catch (error) {
    console.error('Erreur lors de la récupération des utilisateurs:', error);
    res.status(500).json({ error: 'Erreur interne du serveur' });
  }
});

// POST /admin/create-user - Créer un utilisateur avec un rôle spécifique
router.post('/create-user', requireAdmin, async (req, res) => {
  try {
    const { nom, email, motDePasse, roleId } = req.body;

    // Validation des données
    if (!nom || !email || !motDePasse || !roleId) {
      return res.status(400).json({
        error: 'Tous les champs sont requis (nom, email, motDePasse, roleId)'
      });
    }

    // Vérifier si l'utilisateur existe déjà
    const { data: existingUser, error: checkError } = await supabase
      .from('users')
      .select('id')
      .eq('email', email)
      .single();

    if (existingUser) {
      return res.status(409).json({
        error: 'Un utilisateur avec cet email existe déjà'
      });
    }

    // Vérifier que le rôle existe
    const { data: role, error: roleError } = await supabase
      .from('roles')
      .select('id, nom')
      .eq('id', roleId)
      .single();

    if (roleError || !role) {
      return res.status(400).json({
        error: 'Rôle invalide'
      });
    }

    // Hasher le mot de passe
    const saltRounds = 10;
    const hashedPassword = await bcrypt.hash(motDePasse, saltRounds);

    // Insérer le nouvel utilisateur
    const { data, error } = await supabase
      .from('users')
      .insert([
        {
          nom: nom,
          email: email,
          mot_de_passe: hashedPassword,
          role_id: roleId,
          created_at: new Date().toISOString()
        }
      ])
      .select(`
        id,
        nom,
        email,
        created_at,
        role_id,
        roles (
          id,
          nom,
          can_post_login,
          can_get_my_user,
          can_get_users
        )
      `);

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la création de l\'utilisateur'
      });
    }

    res.status(201).json({
      message: 'Utilisateur créé avec succès',
      user: data[0]
    });

  } catch (error) {
    console.error('Erreur lors de la création de l\'utilisateur:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// PUT /admin/change-role - Changer le rôle d'un utilisateur
router.put('/change-role', requireAdmin, async (req, res) => {
  try {
    const { userId, newRoleId } = req.body;

    // Validation des données
    if (!userId || !newRoleId) {
      return res.status(400).json({
        error: 'userId et newRoleId sont requis'
      });
    }

    // Vérifier que l'utilisateur existe
    const { data: user, error: userError } = await supabase
      .from('users')
      .select('id, nom, email')
      .eq('id', userId)
      .single();

    if (userError || !user) {
      return res.status(404).json({
        error: 'Utilisateur introuvable'
      });
    }

    // Vérifier que le nouveau rôle existe
    const { data: role, error: roleError } = await supabase
      .from('roles')
      .select('id, nom')
      .eq('id', newRoleId)
      .single();

    if (roleError || !role) {
      return res.status(400).json({
        error: 'Rôle invalide'
      });
    }

    // Mettre à jour le rôle
    const { data, error } = await supabase
      .from('users')
      .update({ role_id: newRoleId })
      .eq('id', userId)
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
          can_get_users
        )
      `);

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la mise à jour du rôle'
      });
    }

    res.json({
      message: `Rôle de ${user.nom} changé vers ${role.nom}`,
      user: data[0]
    });

  } catch (error) {
    console.error('Erreur lors du changement de rôle:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

module.exports = router;
