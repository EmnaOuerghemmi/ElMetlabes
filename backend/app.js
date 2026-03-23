const express = require('express');
const cors = require('cors');
const path = require('path');
const { errorHandler, notFound } = require('./src/middlewares/errorHandler');

// Importer les routes
const authRoutes = require('./src/routes/auth');
const userRoutes = require('./src/routes/users');
const categoryRoutes = require('./src/routes/categories');
const wordPackRoutes = require('./src/routes/wordpacks');
const gameRoutes = require('./src/routes/games');
const playerRoutes = require('./src/routes/players');
const adminRoutes = require('./src/routes/admin');

const app = express();

// Middlewares
app.use(cors({
  origin: process.env.CORS_ORIGIN || '*',
  credentials: true
}));

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static(path.join(__dirname, 'public')));

// Route de base
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'Bienvenue sur l\'API Metlabes ',
    version: '1.0.0',
    endpoints: {
      auth: '/api/auth',
      users: '/api/users',
      categories: '/api/categories',
      wordpacks: '/api/wordpacks',
      games: '/api/games',
      players: '/api/players',
      admin: '/api/admin'
    }
  });
});

// Routes API
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/categories', categoryRoutes);
app.use('/api/wordpacks', wordPackRoutes);
app.use('/api/games', gameRoutes);
app.use('/api/players', playerRoutes);
app.use('/api/admin', adminRoutes);

// Gestion des erreurs 404
app.use(notFound);

// Gestion des erreurs globales
app.use(errorHandler);

module.exports = app;
