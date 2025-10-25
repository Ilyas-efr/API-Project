const rateLimit = require('express-rate-limit');

// Limitation des tentatives de connexion (1 tentative toutes les 5 secondes)
const loginRateLimit = rateLimit({
  windowMs: 5 * 1000, // 5 secondes
  max: 1, // 1 tentative par fenêtre
  message: {
    error: 'Trop de tentatives de connexion. Veuillez attendre 5 secondes.'
  },
  standardHeaders: true,
  legacyHeaders: false,
});

module.exports = { loginRateLimit };
