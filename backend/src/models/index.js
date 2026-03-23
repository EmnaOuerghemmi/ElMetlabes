const { sequelize } = require('../config/db');
const User = require('./User');
const Player = require('./Player');
const Category = require('./Category');
const WordPack = require('./WordPack');
const Game = require('./Game');

// Définition des associations

// User - Player (1:N)
User.hasMany(Player, {
  foreignKey: 'userId',
  as: 'players'
});
Player.belongsTo(User, {
  foreignKey: 'userId',
  as: 'user'
});

// User - Game (1:N) - Hôte de la partie
User.hasMany(Game, {
  foreignKey: 'hostUserId',
  as: 'hostedGames'
});
Game.belongsTo(User, {
  foreignKey: 'hostUserId',
  as: 'host'
});

// Category - WordPack (1:N)
Category.hasMany(WordPack, {
  foreignKey: 'categoryId',
  as: 'wordPacks'
});
WordPack.belongsTo(Category, {
  foreignKey: 'categoryId',
  as: 'category'
});

// Category - Game (1:N)
Category.hasMany(Game, {
  foreignKey: 'categoryId',
  as: 'games'
});
Game.belongsTo(Category, {
  foreignKey: 'categoryId',
  as: 'category'
});

// WordPack - Game (1:N)
WordPack.hasMany(Game, {
  foreignKey: 'wordPackId',
  as: 'games'
});
Game.belongsTo(WordPack, {
  foreignKey: 'wordPackId',
  as: 'wordPack'
});

// Player - Game (N:M via winner)
Player.hasMany(Game, {
  foreignKey: 'winnerId',
  as: 'wonGames'
});
Game.belongsTo(Player, {
  foreignKey: 'winnerId',
  as: 'winner'
});

/**
 * Synchronise tous les modèles avec la base de données
 * @param {Boolean} force - Si true, supprime et recrée les tables
 */
const syncDatabase = async (force = false) => {
  try {
    await sequelize.sync({ force, alter: !force });
    console.log('✅ Base de données synchronisée');
  } catch (error) {
    console.error('❌ Erreur lors de la synchronisation:', error.message);
    throw error;
  }
};

module.exports = {
  sequelize,
  User,
  Player,
  Category,
  WordPack,
  Game,
  syncDatabase
};
