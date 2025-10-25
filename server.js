const express = require('express');
const cors = require('cors');
require('dotenv').config();

const authRoutes = require('./routes/auth');
const adminRoutes = require('./routes/admin');
const productRoutes = require('./routes/products');
const apiKeyRoutes = require('./routes/apiKeys');
const webhookRoutes = require('./routes/webhooks');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Routes
app.get('/health', (req, res) => {
  res.json({ test: "hello world" });
});

// Routes d'authentification
app.use('/', authRoutes);

// Routes d'administration
app.use('/admin', adminRoutes);

// Routes des produits
app.use('/', productRoutes);

// Routes des clés API
app.use('/', apiKeyRoutes);

// Routes des webhooks
app.use('/', webhookRoutes);

// Démarrer le serveur
app.listen(PORT, () => {
  console.log(`Serveur démarré sur le port ${PORT}`);
});
