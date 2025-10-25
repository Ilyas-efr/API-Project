const express = require('express');
const supabase = require('../config/supabase');
const { authenticateHybrid, generateApiKey } = require('../middleware/hybridAuth');

const router = express.Router();

// POST /api-keys - Générer une nouvelle clé API
router.post('/api-keys', authenticateHybrid, async (req, res) => {
  try {
    const { name } = req.body;

    // Validation des données
    if (!name || name.trim().length === 0) {
      return res.status(400).json({
        error: 'Le nom de la clé API est requis'
      });
    }

    // Vérifier que le nom n'existe pas déjà pour cet utilisateur
    const { data: existingKey, error: checkError } = await supabase
      .from('api_keys')
      .select('id')
      .eq('user_id', req.user.id)
      .eq('name', name.trim())
      .single();

    if (existingKey) {
      return res.status(409).json({
        error: 'Une clé API avec ce nom existe déjà'
      });
    }

    // Générer une nouvelle clé API
    const apiKey = generateApiKey();

    // Insérer la nouvelle clé API
    const { data, error } = await supabase
      .from('api_keys')
      .insert([
        {
          user_id: req.user.id,
          name: name.trim(),
          key_value: apiKey,
          is_active: true,
          created_at: new Date().toISOString()
        }
      ])
      .select();

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la création de la clé API'
      });
    }

    res.status(201).json({
      message: 'Clé API créée avec succès',
      apiKey: {
        id: data[0].id,
        name: data[0].name,
        key_value: data[0].key_value,
        is_active: data[0].is_active,
        created_at: data[0].created_at
      }
    });

  } catch (error) {
    console.error('Erreur lors de la création de la clé API:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// GET /api-keys - Lister les clés API de l'utilisateur
router.get('/api-keys', authenticateHybrid, async (req, res) => {
  try {
    const { data: apiKeys, error } = await supabase
      .from('api_keys')
      .select('id, name, is_active, last_used_at, created_at')
      .eq('user_id', req.user.id)
      .order('created_at', { ascending: false });

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la récupération des clés API'
      });
    }

    res.json({
      message: 'Clés API récupérées avec succès',
      apiKeys: apiKeys,
      count: apiKeys.length
    });

  } catch (error) {
    console.error('Erreur lors de la récupération des clés API:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// GET /api-keys/:id - Récupérer une clé API spécifique
router.get('/api-keys/:id', authenticateHybrid, async (req, res) => {
  try {
    const { id } = req.params;

    const { data: apiKey, error } = await supabase
      .from('api_keys')
      .select('id, name, is_active, last_used_at, created_at')
      .eq('id', id)
      .eq('user_id', req.user.id)
      .single();

    if (error || !apiKey) {
      return res.status(404).json({
        error: 'Clé API introuvable'
      });
    }

    res.json({
      message: 'Clé API récupérée avec succès',
      apiKey: apiKey
    });

  } catch (error) {
    console.error('Erreur lors de la récupération de la clé API:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// PUT /api-keys/:id - Activer/Désactiver une clé API
router.put('/api-keys/:id', authenticateHybrid, async (req, res) => {
  try {
    const { id } = req.params;
    const { is_active } = req.body;

    if (typeof is_active !== 'boolean') {
      return res.status(400).json({
        error: 'Le paramètre is_active doit être un booléen'
      });
    }

    // Vérifier que la clé API appartient à l'utilisateur
    const { data: existingKey, error: checkError } = await supabase
      .from('api_keys')
      .select('id, name')
      .eq('id', id)
      .eq('user_id', req.user.id)
      .single();

    if (checkError || !existingKey) {
      return res.status(404).json({
        error: 'Clé API introuvable'
      });
    }

    // Mettre à jour le statut
    const { data, error } = await supabase
      .from('api_keys')
      .update({ 
        is_active: is_active,
        updated_at: new Date().toISOString()
      })
      .eq('id', id)
      .select();

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la mise à jour de la clé API'
      });
    }

    res.json({
      message: `Clé API "${existingKey.name}" ${is_active ? 'activée' : 'désactivée'} avec succès`,
      apiKey: data[0]
    });

  } catch (error) {
    console.error('Erreur lors de la mise à jour de la clé API:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// DELETE /api-keys/:id - Supprimer une clé API
router.delete('/api-keys/:id', authenticateHybrid, async (req, res) => {
  try {
    const { id } = req.params;

    // Vérifier que la clé API appartient à l'utilisateur
    const { data: existingKey, error: checkError } = await supabase
      .from('api_keys')
      .select('id, name')
      .eq('id', id)
      .eq('user_id', req.user.id)
      .single();

    if (checkError || !existingKey) {
      return res.status(404).json({
        error: 'Clé API introuvable'
      });
    }

    // Supprimer la clé API
    const { error } = await supabase
      .from('api_keys')
      .delete()
      .eq('id', id);

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la suppression de la clé API'
      });
    }

    res.json({
      message: `Clé API "${existingKey.name}" supprimée avec succès`
    });

  } catch (error) {
    console.error('Erreur lors de la suppression de la clé API:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

module.exports = router;
