const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const WordPack = sequelize.define('WordPack', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  categoryId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'categories',
      key: 'id'
    },
    onDelete: 'CASCADE'
  },
  language: {
    type: DataTypes.ENUM('fr', 'en'),
    allowNull: false,
    defaultValue: 'fr'
  },
  words: {
    type: DataTypes.ARRAY(DataTypes.STRING),
    allowNull: false,
    defaultValue: [],
    validate: {
      minWords(value) {
        if (!value || value.length < 20) {
          throw new Error('Un pack doit contenir au moins 20 mots');
        }
      }
    }
  },
  difficulty: {
    type: DataTypes.ENUM('easy', 'medium', 'hard'),
    defaultValue: 'medium'
  }
}, {
  timestamps: true,
  tableName: 'wordpacks'
});

module.exports = WordPack;
