const express = require('express');
const crypto = require('crypto');
const supabase = require('../config/supabase');

const router = express.Router();

// Middleware pour vérifier la signature HMAC de Shopify
const verifyShopifyWebhook = (req, res, next) => {
  try {
    const hmac = req.get('X-Shopify-Hmac-Sha256');
    const shopifyWebhookSecret = process.env.SHOPIFY_WEBHOOK_SECRET;
    
    if (!hmac) {
      console.warn('⚠️ Signature HMAC manquante. Mode développement activé.');
      return next();
    }
    
    if (!shopifyWebhookSecret) {
      console.warn('⚠️ SHOPIFY_WEBHOOK_SECRET non configuré. Le webhook ne sera pas sécurisé.');
      return next();
    }

    // Récupérer le body brut pour la vérification
    const body = JSON.stringify(req.body);
    
    // Calculer la signature HMAC
    const calculatedHmac = crypto
      .createHmac('sha256', shopifyWebhookSecret)
      .update(body, 'utf8')
      .digest('base64');

    // Vérifier la signature
    if (hmac !== calculatedHmac) {
      console.error('❌ Signature HMAC invalide');
      return res.status(401).json({ error: 'Signature HMAC invalide' });
    }

    console.log('✅ Signature HMAC vérifiée');
    next();

  } catch (error) {
    console.error('Erreur lors de la vérification HMAC:', error);
    res.status(500).json({ error: 'Erreur lors de la vérification de la signature' });
  }
};

// POST /webhooks/shopify-sales - Traiter les ventes Shopify
router.post('/webhooks/shopify-sales', verifyShopifyWebhook, async (req, res) => {
  try {
    console.log('📦 Webhook Shopify reçu:', JSON.stringify(req.body, null, 2));

    const order = req.body;
    
    // Vérifier que c'est bien un événement de création de commande
    if (!order || !order.line_items) {
      return res.status(400).json({ error: 'Données de commande invalides' });
    }

    console.log(`🛒 Traitement de la commande #${order.order_number || order.id}`);

    // Traiter chaque article de la commande
    const updatePromises = [];
    
    for (const lineItem of order.line_items) {
      if (!lineItem.product_id) {
        console.log(`⚠️ Article sans product_id ignoré: ${lineItem.title}`);
        continue;
      }

      const productId = lineItem.product_id;
      const quantity = lineItem.quantity || 1;

      console.log(`📈 Mise à jour du produit ${productId} (+${quantity} ventes)`);

      // Incrémenter le sales_count pour ce produit
      const updatePromise = supabase
        .from('products')
        .select('id, sales_count')
        .eq('shopify_id', productId)
        .single()
        .then(({ data: product, error: fetchError }) => {
          if (fetchError || !product) {
            console.error(`❌ Produit avec shopify_id ${productId} introuvable`);
            return { success: false, productId, error: 'Produit introuvable' };
          }

          const newSalesCount = (product.sales_count || 0) + quantity;
          
          return supabase
            .from('products')
            .update({ 
              sales_count: newSalesCount,
              updated_at: new Date().toISOString()
            })
            .eq('id', product.id)
            .then(({ data, error }) => {
              if (error) {
                console.error(`❌ Erreur lors de la mise à jour du produit ${productId}:`, error);
                return { success: false, productId, error };
              } else {
                console.log(`✅ Produit ${productId} mis à jour: ${product.sales_count} → ${newSalesCount} ventes`);
                return { success: true, productId, quantity, newSalesCount };
              }
            });
        });

      updatePromises.push(updatePromise);
    }

    // Attendre que toutes les mises à jour soient terminées
    const results = await Promise.all(updatePromises);
    
    // Compter les succès et échecs
    const successful = results.filter(r => r.success).length;
    const failed = results.filter(r => !r.success).length;

    console.log(`📊 Résultats: ${successful} produits mis à jour, ${failed} échecs`);

    // Log des détails de la commande
    const orderSummary = {
      orderId: order.id,
      orderNumber: order.order_number,
      totalPrice: order.total_price,
      currency: order.currency,
      customerEmail: order.customer?.email,
      lineItemsCount: order.line_items?.length || 0,
      processedProducts: successful,
      failedProducts: failed
    };

    console.log('📋 Résumé de la commande:', orderSummary);

    // Retourner une réponse de succès à Shopify
    res.status(200).json({
      message: 'Webhook traité avec succès',
      orderId: order.id,
      processedProducts: successful,
      failedProducts: failed,
      summary: orderSummary
    });

  } catch (error) {
    console.error('❌ Erreur lors du traitement du webhook:', error);
    res.status(500).json({
      error: 'Erreur interne lors du traitement du webhook',
      details: error.message
    });
  }
});

// GET /webhooks/test - Endpoint de test pour vérifier la configuration
router.get('/webhooks/test', async (req, res) => {
  try {
    // Vérifier la configuration
    const config = {
      webhookSecret: !!process.env.SHOPIFY_WEBHOOK_SECRET,
      supabaseConnected: !!supabase,
      timestamp: new Date().toISOString()
    };

    res.json({
      message: 'Configuration du webhook',
      config: config,
      instructions: {
        webhookUrl: `${req.protocol}://${req.get('host')}/webhooks/shopify-sales`,
        requiredHeaders: ['X-Shopify-Hmac-Sha256'],
        requiredEnvVars: ['SHOPIFY_WEBHOOK_SECRET']
      }
    });

  } catch (error) {
    console.error('Erreur lors du test de configuration:', error);
    res.status(500).json({ error: 'Erreur lors du test de configuration' });
  }
});

module.exports = router;
