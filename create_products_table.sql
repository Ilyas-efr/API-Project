-- Créer la table products
CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  shopify_id BIGINT UNIQUE NOT NULL,
  created_by INTEGER REFERENCES users(id) NOT NULL,
  sales_count INTEGER DEFAULT 0,
  title VARCHAR(255) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  description TEXT,
  vendor VARCHAR(255),
  product_type VARCHAR(255),
  sku VARCHAR(255),
  inventory_quantity INTEGER DEFAULT 0,
  shopify_handle VARCHAR(255),
  shopify_variant_id BIGINT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Ajouter la colonne can_post_products à la table roles
ALTER TABLE roles ADD COLUMN can_post_products BOOLEAN DEFAULT false;

-- Mettre à jour les rôles existants
UPDATE roles SET can_post_products = true WHERE nom = 'ADMIN';
UPDATE roles SET can_post_products = true WHERE nom = 'USER';
UPDATE roles SET can_post_products = false WHERE nom = 'BAN';

-- Créer un index sur shopify_id pour les performances
CREATE INDEX idx_products_shopify_id ON products(shopify_id);

-- Créer un index sur created_by pour les performances
CREATE INDEX idx_products_created_by ON products(created_by);

-- Créer un index sur sales_count pour les performances
CREATE INDEX idx_products_sales_count ON products(sales_count);
