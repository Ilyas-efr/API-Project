const express = require('express');
const supabase = require('../config/supabase');
const shopifyAPI = require('../config/shopify');
const { authenticateHybrid, checkPermission } = require('../middleware/hybridAuth');
const { uploadSingleImage, handleUploadError } = require('../middleware/upload');

const router = express.Router();

// POST /products - Créer un produit
router.post('/products', authenticateHybrid, checkPermission('can_post_products'), uploadSingleImage, handleUploadError, async (req, res) => {
  try {
    const { title, price, description, vendor, type, inventory_quantity } = req.body;
    const imagePath = req.file ? req.file.path : null;

    // Validation des données
    if (!title || !price) {
      return res.status(400).json({
        error: 'Le titre et le prix sont requis'
      });
    }

    // Vérifier si l'utilisateur a la permission d'uploader des images
    if (imagePath && !req.user.role.can_upload_images) {
      // Supprimer le fichier uploadé si l'utilisateur n'a pas la permission
      if (req.file) {
        const fs = require('fs');
        fs.unlinkSync(req.file.path);
      }
      return res.status(403).json({
        error: 'Permission refusée. Vous devez avoir un compte PREMIUM pour uploader des images'
      });
    }

    // Validation du prix
    if (isNaN(price) || parseFloat(price) <= 0) {
      return res.status(400).json({
        error: 'Le prix doit être un nombre positif'
      });
    }

    // Créer le produit dans Shopify
    const shopifyResult = await shopifyAPI.createProduct({
      title,
      price: parseFloat(price),
      description,
      vendor,
      type,
      inventory_quantity: inventory_quantity || 0
    });

    if (!shopifyResult.success) {
      return res.status(500).json({
        error: 'Erreur lors de la création du produit dans Shopify',
        details: shopifyResult.error
      });
    }

    const shopifyProduct = shopifyResult.product;

    // Enregistrer le produit dans Supabase
    const { data, error } = await supabase
      .from('products')
      .insert([
        {
          shopify_id: shopifyProduct.id,
          created_by: req.user.id,
          sales_count: 0,
          title: shopifyProduct.title,
          price: parseFloat(shopifyProduct.variants[0].price),
          description: shopifyProduct.body_html,
          vendor: shopifyProduct.vendor,
          product_type: shopifyProduct.product_type,
          sku: shopifyProduct.variants[0].sku,
          inventory_quantity: shopifyProduct.variants[0].inventory_quantity,
          shopify_handle: shopifyProduct.handle,
          image_path: imagePath || null,
          created_at: new Date().toISOString()
        }
      ])
      .select(`
        *,
        users (
          id,
          nom,
          email
        )
      `);

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la sauvegarde du produit en base de données'
      });
    }

    res.status(201).json({
      message: 'Produit créé avec succès',
      product: data[0],
      shopify_product: shopifyProduct
    });

  } catch (error) {
    console.error('Erreur lors de la création du produit:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// GET /my-products - Récupérer mes produits
router.get('/my-products', authenticateHybrid, async (req, res) => {
  try {
    const { data: products, error } = await supabase
      .from('products')
      .select(`
        *,
        users (
          id,
          nom,
          email
        )
      `)
      .eq('created_by', req.user.id)
      .order('created_at', { ascending: false });

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la récupération des produits'
      });
    }

    res.json({
      message: 'Mes produits récupérés avec succès',
      products: products,
      count: products.length
    });

  } catch (error) {
    console.error('Erreur lors de la récupération des produits:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// GET /products - Récupérer tous les produits
router.get('/products', authenticateHybrid, async (req, res) => {
  try {
    const { data: products, error } = await supabase
      .from('products')
      .select(`
        *,
        users (
          id,
          nom,
          email
        )
      `)
      .order('created_at', { ascending: false });

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la récupération des produits'
      });
    }

    res.json({
      message: 'Produits récupérés avec succès',
      products: products,
      count: products.length
    });

  } catch (error) {
    console.error('Erreur lors de la récupération des produits:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// GET /products/:id - Récupérer un produit par ID
router.get('/products/:id', authenticateHybrid, async (req, res) => {
  try {
    const { id } = req.params;

    const { data: product, error } = await supabase
      .from('products')
      .select(`
        *,
        users (
          id,
          nom,
          email
        )
      `)
      .eq('id', id)
      .single();

    if (error || !product) {
      return res.status(404).json({
        error: 'Produit introuvable'
      });
    }

    res.json({
      message: 'Produit récupéré avec succès',
      product: product
    });

  } catch (error) {
    console.error('Erreur lors de la récupération du produit:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// PUT /products/:id - Mettre à jour un produit
router.put('/products/:id', authenticateHybrid, async (req, res) => {
  try {
    const { id } = req.params;
    const { title, price, description, vendor, type, inventory_quantity } = req.body;

    // Récupérer le produit existant
    const { data: existingProduct, error: fetchError } = await supabase
      .from('products')
      .select('*')
      .eq('id', id)
      .single();

    if (fetchError || !existingProduct) {
      return res.status(404).json({
        error: 'Produit introuvable'
      });
    }

    // Vérifier que l'utilisateur est le créateur du produit
    if (existingProduct.created_by !== req.user.id) {
      return res.status(403).json({
        error: 'Vous ne pouvez modifier que vos propres produits'
      });
    }

    // Mettre à jour dans Shopify
    const shopifyResult = await shopifyAPI.updateProduct(existingProduct.shopify_id, {
      title: title || existingProduct.title,
      price: price || existingProduct.price,
      description: description || existingProduct.description,
      vendor: vendor || existingProduct.vendor,
      type: type || existingProduct.product_type,
      inventory_quantity: inventory_quantity || existingProduct.inventory_quantity,
      variant_id: existingProduct.shopify_variant_id
    });

    if (!shopifyResult.success) {
      return res.status(500).json({
        error: 'Erreur lors de la mise à jour du produit dans Shopify',
        details: shopifyResult.error
      });
    }

    // Mettre à jour dans Supabase
    const { data, error } = await supabase
      .from('products')
      .update({
        title: title || existingProduct.title,
        price: price ? parseFloat(price) : existingProduct.price,
        description: description || existingProduct.description,
        vendor: vendor || existingProduct.vendor,
        product_type: type || existingProduct.product_type,
        inventory_quantity: inventory_quantity || existingProduct.inventory_quantity,
        updated_at: new Date().toISOString()
      })
      .eq('id', id)
      .select(`
        *,
        users (
          id,
          nom,
          email
        )
      `);

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la mise à jour du produit en base de données'
      });
    }

    res.json({
      message: 'Produit mis à jour avec succès',
      product: data[0]
    });

  } catch (error) {
    console.error('Erreur lors de la mise à jour du produit:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// DELETE /products/:id - Supprimer un produit
router.delete('/products/:id', authenticateHybrid, async (req, res) => {
  try {
    const { id } = req.params;

    // Récupérer le produit existant
    const { data: existingProduct, error: fetchError } = await supabase
      .from('products')
      .select('*')
      .eq('id', id)
      .single();

    if (fetchError || !existingProduct) {
      return res.status(404).json({
        error: 'Produit introuvable'
      });
    }

    // Vérifier que l'utilisateur est le créateur du produit
    if (existingProduct.created_by !== req.user.id) {
      return res.status(403).json({
        error: 'Vous ne pouvez supprimer que vos propres produits'
      });
    }

    // Supprimer de Shopify
    const shopifyResult = await shopifyAPI.deleteProduct(existingProduct.shopify_id);

    if (!shopifyResult.success) {
      return res.status(500).json({
        error: 'Erreur lors de la suppression du produit dans Shopify',
        details: shopifyResult.error
      });
    }

    // Supprimer de Supabase
    const { error } = await supabase
      .from('products')
      .delete()
      .eq('id', id);

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la suppression du produit en base de données'
      });
    }

    res.json({
      message: 'Produit supprimé avec succès'
    });

  } catch (error) {
    console.error('Erreur lors de la suppression du produit:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

// GET /my-bestsellers - Récupérer les meilleures ventes de l'utilisateur
router.get('/my-bestsellers', authenticateHybrid, checkPermission('can_get_bestsellers'), async (req, res) => {
  try {
    const { data: products, error } = await supabase
      .from('products')
      .select(`
        *,
        users (
          id,
          nom,
          email
        )
      `)
      .eq('created_by', req.user.id)
      .order('sales_count', { ascending: false })
      .order('created_at', { ascending: false });

    if (error) {
      console.error('Erreur Supabase:', error);
      return res.status(500).json({
        error: 'Erreur lors de la récupération des meilleures ventes'
      });
    }

    // Calculer les statistiques
    const totalProducts = products.length;
    const totalSales = products.reduce((sum, product) => sum + (product.sales_count || 0), 0);
    const bestSeller = products.length > 0 ? products[0] : null;

    res.json({
      message: 'Meilleures ventes récupérées avec succès',
      products: products,
      statistics: {
        totalProducts: totalProducts,
        totalSales: totalSales,
        bestSeller: bestSeller ? {
          title: bestSeller.title,
          sales: bestSeller.sales_count,
          price: bestSeller.price
        } : null
      },
      count: totalProducts
    });

  } catch (error) {
    console.error('Erreur lors de la récupération des meilleures ventes:', error);
    res.status(500).json({
      error: 'Erreur interne du serveur'
    });
  }
});

module.exports = router;
