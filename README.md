# 🚀 API Project - Multi-part API with Authentication & Shopify Integration

Un projet API complet avec authentification JWT, gestion des rôles, intégration Shopify, clés API et webhooks.

## 📋 Fonctionnalités

### Partie 1 - Base
- ✅ Endpoint `/health` - Vérification du statut
- ✅ Configuration Supabase
- ✅ Table `users` avec authentification

### Partie 2 - Authentification
- ✅ `POST /register` - Inscription utilisateur
- ✅ `POST /login` - Connexion avec JWT (1h)
- ✅ `GET /my-user` - Informations utilisateur
- ✅ `GET /users` - Liste des utilisateurs
- ✅ Rate limiting (1 tentative/5s)

### Partie 3 - Rôles et Permissions
- ✅ Table `roles` avec permissions
- ✅ Rôles : ADMIN, USER, BAN
- ✅ Middleware de vérification des permissions
- ✅ Endpoints d'administration

### Partie 4 - Intégration Shopify
- ✅ Table `products` avec `shopify_id`
- ✅ `POST /products` - Création produit Shopify
- ✅ `GET /products` - Liste des produits
- ✅ `GET /my-products` - Mes produits

### Partie 5 - Clés API
- ✅ Table `api_keys` pour authentification externe
- ✅ `POST /api-keys` - Génération de clé API
- ✅ `GET /api-keys` - Liste des clés
- ✅ `DELETE /api-keys/:id` - Suppression de clé
- ✅ Authentification hybride (JWT + API Key)

### Partie 6 - Webhooks
- ✅ `POST /webhooks/shopify-sales` - Réception webhook
- ✅ Vérification HMAC pour sécurité
- ✅ Incrémentation `sales_count` des produits

### Partie 7 - Fonctionnalités PREMIUM
- ✅ Rôle PREMIUM avec permissions étendues
- ✅ Upload d'images pour produits
- ✅ `GET /my-bestsellers` - Meilleures ventes
- ✅ Permissions exclusives PREMIUM

## 🛠️ Technologies

- **Backend** : Node.js + Express.js
- **Base de données** : Supabase (PostgreSQL)
- **Authentification** : JWT + API Keys
- **Intégration** : Shopify API
- **Upload** : Multer
- **Sécurité** : HMAC, Rate Limiting

## 🚀 Installation

1. **Cloner le repository**
```bash
git clone https://github.com/[votre-username]/api-project.git
cd api-project
```

2. **Installer les dépendances**
```bash
npm install
```

3. **Configuration des variables d'environnement**
```bash
cp env.example .env
# Éditer .env avec vos clés
```

4. **Démarrer le serveur**
```bash
npm start
```

## 📝 Variables d'environnement

```env
# Supabase
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key

# JWT
JWT_SECRET=your_jwt_secret

# Shopify
SHOPIFY_SHOP_DOMAIN=your_shop.myshopify.com
SHOPIFY_ACCESS_TOKEN=your_access_token
SHOPIFY_API_VERSION=2023-10
SHOPIFY_WEBHOOK_SECRET=your_webhook_secret

# Server
PORT=3000
```

## 🧪 Tests

### Tests PowerShell
```bash
# Test de base
.\test_simple.ps1

# Test des clés API
.\test_api_keys.ps1

# Test des fonctionnalités premium
.\test_premium.ps1
```

### Tests Postman
Importez la collection `postman_collection.json` dans Postman.

## 📊 Base de données

### Tables principales
- `users` - Utilisateurs
- `roles` - Rôles et permissions
- `products` - Produits Shopify
- `api_keys` - Clés API

### Scripts SQL
- `create_products_table.sql` - Création table produits
- `create_api_keys_table.sql` - Création table clés API

## 🔐 Authentification

### JWT Token
```bash
Authorization: Bearer <jwt_token>
```

### API Key
```bash
x-api-key: <api_key>
```

## 📡 Endpoints principaux

| Méthode | Endpoint | Description | Auth |
|---------|----------|-------------|------|
| GET | `/health` | Statut API | - |
| POST | `/register` | Inscription | - |
| POST | `/login` | Connexion | - |
| GET | `/my-user` | Mes infos | JWT/API |
| GET | `/users` | Liste utilisateurs | JWT/API |
| POST | `/products` | Créer produit | JWT/API |
| GET | `/my-products` | Mes produits | JWT/API |
| GET | `/my-bestsellers` | Meilleures ventes | PREMIUM |
| POST | `/api-keys` | Générer clé API | JWT/API |
| DELETE | `/api-keys/:id` | Supprimer clé | JWT/API |
| POST | `/webhooks/shopify-sales` | Webhook Shopify | HMAC |

## 🎯 Rôles et Permissions

### ADMIN
- Toutes les permissions
- Gestion des utilisateurs
- Administration complète

### USER
- Création de produits
- Gestion de ses clés API
- Accès à ses données

### PREMIUM
- Toutes les permissions USER
- Upload d'images
- Accès aux bestsellers

### BAN
- Aucune permission
- Compte bloqué

## 🚀 Déploiement

1. **Variables d'environnement** en production
2. **Base de données** Supabase configurée
3. **Shopify** intégration active
4. **Webhooks** configurés

## 📈 Monitoring

- Logs détaillés des webhooks
- Statistiques des ventes
- Monitoring des erreurs

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature
3. Commit vos changements
4. Push vers la branche
5. Ouvrir une Pull Request

## 📄 Licence

Ce projet est sous licence MIT.

## 👨‍💻 Auteur

Développé avec ❤️ pour l'apprentissage des APIs modernes.

---

**🎉 Projet complet avec toutes les fonctionnalités demandées !**