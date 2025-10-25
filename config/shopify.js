const axios = require('axios');

// Configuration Shopify
const SHOPIFY_SHOP_DOMAIN = process.env.SHOPIFY_SHOP_DOMAIN; // ex: your-shop.myshopify.com
const SHOPIFY_ACCESS_TOKEN = process.env.SHOPIFY_ACCESS_TOKEN;
const SHOPIFY_API_VERSION = process.env.SHOPIFY_API_VERSION || '2023-10';

if (!SHOPIFY_SHOP_DOMAIN || !SHOPIFY_ACCESS_TOKEN) {
  console.warn('⚠️ Variables d\'environnement Shopify manquantes. L\'intégration Shopify sera désactivée.');
}

// Client Shopify
const shopifyClient = axios.create({
  baseURL: `https://${SHOPIFY_SHOP_DOMAIN}/admin/api/${SHOPIFY_API_VERSION}`,
  headers: {
    'X-Shopify-Access-Token': SHOPIFY_ACCESS_TOKEN,
    'Content-Type': 'application/json',
  },
});

// Fonctions Shopify
const shopifyAPI = {
  // Créer un produit
  async createProduct(productData) {
    try {
      if (!SHOPIFY_SHOP_DOMAIN || !SHOPIFY_ACCESS_TOKEN) {
        throw new Error('Configuration Shopify manquante');
      }

      const response = await shopifyClient.post('/products.json', {
        product: {
          title: productData.title,
          body_html: productData.description || '',
          vendor: productData.vendor || 'API Store',
          product_type: productData.type || 'General',
          variants: [{
            price: productData.price,
            inventory_quantity: productData.inventory_quantity || 0,
            sku: productData.sku || `SKU-${Date.now()}`,
          }],
          status: 'active',
        }
      });

      return {
        success: true,
        product: response.data.product
      };
    } catch (error) {
      console.error('Erreur Shopify createProduct:', error.response?.data || error.message);
      return {
        success: false,
        error: error.response?.data?.errors || error.message
      };
    }
  },

  // Récupérer un produit par ID
  async getProduct(productId) {
    try {
      if (!SHOPIFY_SHOP_DOMAIN || !SHOPIFY_ACCESS_TOKEN) {
        throw new Error('Configuration Shopify manquante');
      }

      const response = await shopifyClient.get(`/products/${productId}.json`);
      return {
        success: true,
        product: response.data.product
      };
    } catch (error) {
      console.error('Erreur Shopify getProduct:', error.response?.data || error.message);
      return {
        success: false,
        error: error.response?.data?.errors || error.message
      };
    }
  },

  // Récupérer tous les produits
  async getAllProducts(limit = 50) {
    try {
      if (!SHOPIFY_SHOP_DOMAIN || !SHOPIFY_ACCESS_TOKEN) {
        throw new Error('Configuration Shopify manquante');
      }

      const response = await shopifyClient.get(`/products.json?limit=${limit}`);
      return {
        success: true,
        products: response.data.products
      };
    } catch (error) {
      console.error('Erreur Shopify getAllProducts:', error.response?.data || error.message);
      return {
        success: false,
        error: error.response?.data?.errors || error.message
      };
    }
  },

  // Mettre à jour un produit
  async updateProduct(productId, productData) {
    try {
      if (!SHOPIFY_SHOP_DOMAIN || !SHOPIFY_ACCESS_TOKEN) {
        throw new Error('Configuration Shopify manquante');
      }

      const response = await shopifyClient.put(`/products/${productId}.json`, {
        product: {
          id: productId,
          title: productData.title,
          body_html: productData.description || '',
          vendor: productData.vendor || 'API Store',
          variants: [{
            id: productData.variant_id,
            price: productData.price,
            inventory_quantity: productData.inventory_quantity || 0,
          }],
        }
      });

      return {
        success: true,
        product: response.data.product
      };
    } catch (error) {
      console.error('Erreur Shopify updateProduct:', error.response?.data || error.message);
      return {
        success: false,
        error: error.response?.data?.errors || error.message
      };
    }
  },

  // Supprimer un produit
  async deleteProduct(productId) {
    try {
      if (!SHOPIFY_SHOP_DOMAIN || !SHOPIFY_ACCESS_TOKEN) {
        throw new Error('Configuration Shopify manquante');
      }

      await shopifyClient.delete(`/products/${productId}.json`);
      return {
        success: true
      };
    } catch (error) {
      console.error('Erreur Shopify deleteProduct:', error.response?.data || error.message);
      return {
        success: false,
        error: error.response?.data?.errors || error.message
      };
    }
  }
};

module.exports = shopifyAPI;
