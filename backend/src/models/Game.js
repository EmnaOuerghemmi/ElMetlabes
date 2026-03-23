const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const Game = sequelize.define('Game', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  hostUserId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'users',
      key: 'id'
    },
    onDelete: 'CASCADE'
  },
  categoryId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'categories',
      key: 'id'
    },
    onDelete: 'RESTRICT'
  },
  wordPackId: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'wordpacks',
      key: 'id'
    },
    onDelete: 'SET NULL',
    comment: 'Pack de mots utilisé pour cette partie'
  },
  language: {
    type: DataTypes.ENUM('fr', 'en'),
    allowNull: false,
    defaultValue: 'fr'
  },
  players: {
    type: DataTypes.JSONB,
    allowNull: false,
    defaultValue: [],
    comment: 'Array of {playerId, name, word, isMetlabes, score, isEliminated}'
  },
  currentRound: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
    validate: {
      min: 0
    }
  },
  maxRounds: {
    type: DataTypes.INTEGER,
    defaultValue: 3,
    validate: {
      min: 1
    }
  },
  gameState: {
    type: DataTypes.ENUM('waiting', 'playing', 'voting', 'finished'),
    defaultValue: 'waiting'
  },
  questions: {
    type: DataTypes.JSONB,
    allowNull: false,
    defaultValue: [],
    comment: 'Array of {round, askerName, targetName, question}'
  },
  votes: {
    type: DataTypes.JSONB,
    allowNull: false,
    defaultValue: [],
    comment: 'Array of {round, voterName, votedPlayerName}'
  },
  winnerId: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'players',
      key: 'id'
    },
    onDelete: 'SET NULL'
  },
  finishedAt: {
    type: DataTypes.DATE,
    allowNull: true
  }
}, {
  timestamps: true,
  tableName: 'games'
});

module.exports = Game;
