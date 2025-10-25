const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const supabase = require('../config/supabase');
const { authenticateToken } = require('../middleware/auth');
const { loginRateLimit } = require('../middleware/rateLimiter');
const { checkPermission, checkNotBanned } = require('../middleware/permissions');

const router = express.Router();

// POST /register
router.post('/register', async (req, res) => {
  try {
    const { nom, email, motDePasse } = req.body;

    // Validation des données
    if (!nom || !email || !motDePasse) {
      return res.status(400).json({
        error: 'Tous les champs sont requis (nom, email, motDePasse)'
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
          created_at: new Date().toISOString()
        }
      ])
      .select();

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la création de l\'utilisateur'
      });
    }

    // Retourner les données de l'utilisateur (sans le mot de passe)
    const { mot_de_passe, ...userData } = data[0];
    res.status(201).json({
      message: 'Utilisateur créé avec succès',
      user: userData
    });

  } catch (error) {
    console.error('Erreur lors de l\'inscription:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// POST /login
router.post('/login', loginRateLimit, async (req, res) => {
  try {
    const { email, motDePasse } = req.body;

    // Validation des données
    if (!email || !motDePasse) {
      return res.status(400).json({
        error: 'Email et mot de passe requis'
      });
    }

    // Récupérer l'utilisateur avec son rôle
    const { data: user, error } = await supabase
      .from('users')
      .select(`
        id, 
        nom, 
        email, 
        mot_de_passe,
        role_id,
        roles (
          id,
          nom,
          can_post_login,
          can_get_my_user,
          can_get_users
        )
      `)
      .eq('email', email)
      .single();

    if (error || !user) {
      return res.status(401).json({
        error: 'Email ou mot de passe incorrect'
      });
    }

    // Vérifier le mot de passe
    const isValidPassword = await bcrypt.compare(motDePasse, user.mot_de_passe);
    if (!isValidPassword) {
      return res.status(401).json({
        error: 'Email ou mot de passe incorrect'
      });
    }

    // Vérifier si l'utilisateur est banni
    if (user.roles && user.roles.nom === 'BAN') {
      return res.status(403).json({
        error: 'Compte banni. Accès refusé.'
      });
    }

    // Générer le token JWT (valable 1 heure)
    const token = jwt.sign(
      { userId: user.id, email: user.email },
      process.env.JWT_SECRET,
      { expiresIn: '1h' }
    );

    // Retourner le token et les infos utilisateur
    const { mot_de_passe, ...userData } = user;
    res.json({
      message: 'Connexion réussie',
      token: token,
      user: userData
    });

  } catch (error) {
    console.error('Erreur lors de la connexion:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// GET /my-user
router.get('/my-user', authenticateToken, (req, res) => {
  res.json({
    message: 'Informations utilisateur récupérées avec succès',
    user: req.user
  });
});

// GET /users
router.get('/users', authenticateToken, async (req, res) => {
  try {
    const { data: users, error } = await supabase
      .from('users')
      .select('id, nom, email, created_at')
      .order('created_at', { ascending: false });

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la récupération des utilisateurs'
      });
    }

    res.json({
      message: 'Liste des utilisateurs récupérée avec succès',
      users: users,
      count: users.length
    });

  } catch (error) {
    console.error('Erreur lors de la récupération des utilisateurs:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// POST /change-password
router.post('/change-password', authenticateToken, async (req, res) => {
  try {
    const { ancienMotDePasse, nouveauMotDePasse } = req.body;

    // Validation des données
    if (!ancienMotDePasse || !nouveauMotDePasse) {
      return res.status(400).json({
        error: 'Ancien et nouveau mot de passe requis'
      });
    }

    // Récupérer l'utilisateur avec le mot de passe
    const { data: user, error: fetchError } = await supabase
      .from('users')
      .select('mot_de_passe')
      .eq('id', req.user.id)
      .single();

    if (fetchError || !user) {
      return res.status(404).json({
        error: 'Utilisateur introuvable'
      });
    }

    // Vérifier l'ancien mot de passe
    const isValidPassword = await bcrypt.compare(ancienMotDePasse, user.mot_de_passe);
    if (!isValidPassword) {
      return res.status(401).json({
        error: 'Ancien mot de passe incorrect'
      });
    }

    // Hasher le nouveau mot de passe
    const saltRounds = 10;
    const hashedNewPassword = await bcrypt.hash(nouveauMotDePasse, saltRounds);

    // Mettre à jour le mot de passe
    const { error: updateError } = await supabase
      .from('users')
      .update({ mot_de_passe: hashedNewPassword })
      .eq('id', req.user.id);

    if (updateError) {
      console.error('Erreur Supabase:', updateError);
      return res.status(500).json({
        error: 'Erreur lors de la mise à jour du mot de passe'
      });
    }

    res.json({
      message: 'Mot de passe modifié avec succès. Veuillez vous reconnecter.'
    });

  } catch (error) {
    console.error('Erreur lors du changement de mot de passe:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

module.exports = router;