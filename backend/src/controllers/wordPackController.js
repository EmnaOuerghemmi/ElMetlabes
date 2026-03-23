const { WordPack, Category } = require('../models');
const { Op } = require('sequelize');

/**
 * @route   GET /api/wordpacks
 * @desc    Liste des packs avec filtres
 * @access  Public
 */
exports.getAllWordPacks = async (req, res, next) => {
  try {
    const { categoryId, language } = req.query;
    
    const where = {};
    if (categoryId) where.categoryId = categoryId;
    if (language) where.language = language;

    const wordPacks = await WordPack.findAll({
      where,
      include: [{
        model: Category,
        as: 'category'
      }],
      order: [['createdAt', 'DESC']]
    });

    res.json({
      success: true,
      count: wordPacks.length,
      data: wordPacks
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   GET /api/wordpacks/category/:categoryId
 * @desc    Packs par catégorie
 * @access  Public
 */
exports.getWordPacksByCategory = async (req, res, next) => {
  try {
    const { categoryId } = req.params;

    const wordPacks = await WordPack.findAll({
      where: { categoryId },
      include: [{
        model: Category,
        as: 'category'
      }]
    });

    res.json({
      success: true,
      count: wordPacks.length,
      data: wordPacks
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   GET /api/wordpacks/:id
 * @desc    Détails d'un pack
 * @access  Public
 */
exports.getWordPackById = async (req, res, next) => {
  try {
    const wordPack = await WordPack.findByPk(req.params.id, {
      include: [{
        model: Category,
        as: 'category'
      }]
    });

    if (!wordPack) {
      return res.status(404).json({
        success: false,
        message: 'Pack de mots non trouvé'
      });
    }

    res.json({
      success: true,
      data: wordPack
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   POST /api/wordpacks
 * @desc    Créer un pack de mots
 * @access  Private/Admin
 */
exports.createWordPack = async (req, res, next) => {
  try {
    const { categoryId, language, words, difficulty } = req.body;

    // Validation
    if (!categoryId || !words || words.length < 20) {
      return res.status(400).json({
        success: false,
        message: 'CategoryId et au moins 20 mots sont requis'
      });
    }

    // Vérifier que la catégorie existe
    const category = await Category.findByPk(categoryId);
    if (!category) {
      return res.status(404).json({
        success: false,
        message: 'Catégorie non trouvée'
      });
    }

    const wordPack = await WordPack.create({
      categoryId,
      language: language || 'fr',
      words,
      difficulty: difficulty || 'medium'
    });

    // Mettre à jour le compteur de mots de la catégorie
    const totalWords = await WordPack.sum('words.length', { where: { categoryId } });
    category.wordCount = totalWords || 0;
    await category.save();

    res.status(201).json({
      success: true,
      message: 'Pack de mots créé',
      data: wordPack
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   PUT /api/wordpacks/:id
 * @desc    Modifier un pack de mots
 * @access  Private/Admin
 */
exports.updateWordPack = async (req, res, next) => {
  try {
    const wordPack = await WordPack.findByPk(req.params.id);

    if (!wordPack) {
      return res.status(404).json({
        success: false,
        message: 'Pack de mots non trouvé'
      });
    }

    const { language, words, difficulty } = req.body;

    if (language) wordPack.language = language;
    if (words && words.length >= 20) wordPack.words = words;
    if (difficulty) wordPack.difficulty = difficulty;

    await wordPack.save();

    // Mettre à jour le compteur de la catégorie
    const category = await Category.findByPk(wordPack.categoryId);
    if (category) {
      const totalWords = await WordPack.sum('words.length', { 
        where: { categoryId: wordPack.categoryId } 
      });
      category.wordCount = totalWords || 0;
      await category.save();
    }

    res.json({
      success: true,
      message: 'Pack de mots mis à jour',
      data: wordPack
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   DELETE /api/wordpacks/:id
 * @desc    Supprimer un pack de mots
 * @access  Private/Admin
 */
exports.deleteWordPack = async (req, res, next) => {
  try {
    const wordPack = await WordPack.findByPk(req.params.id);

    if (!wordPack) {
      return res.status(404).json({
        success: false,
        message: 'Pack de mots non trouvé'
      });
    }

    const categoryId = wordPack.categoryId;
    await wordPack.destroy();

    // Mettre à jour le compteur de la catégorie
    const category = await Category.findByPk(categoryId);
    if (category) {
      const totalWords = await WordPack.sum('words.length', { 
        where: { categoryId } 
      });
      category.wordCount = totalWords || 0;
      await category.save();
    }

    res.json({
      success: true,
      message: 'Pack de mots supprimé'
    });
  } catch (error) {
    next(error);
  }
};
