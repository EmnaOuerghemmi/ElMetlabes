const express = require('express');
const router = express.Router();
const wordPackController = require('../controllers/wordPackController');
const auth = require('../middlewares/auth');
const admin = require('../middlewares/admin');

/**
 * @route   GET /api/wordpacks
 * @desc    Liste des packs de mots
 * @access  Public
 */
router.get('/', wordPackController.getAllWordPacks);

/**
 * @route   GET /api/wordpacks/category/:categoryId
 * @desc    Packs par catégorie
 * @access  Public
 */
router.get('/category/:categoryId', wordPackController.getWordPacksByCategory);

/**
 * @route   GET /api/wordpacks/:id
 * @desc    Détails pack
 * @access  Public
 */
router.get('/:id', wordPackController.getWordPackById);

/**
 * @route   POST /api/wordpacks
 * @desc    Créer pack
 * @access  Private/Admin
 */
router.post('/', auth, admin, wordPackController.createWordPack);

/**
 * @route   PUT /api/wordpacks/:id
 * @desc    Modifier pack
 * @access  Private/Admin
 */
router.put('/:id', auth, admin, wordPackController.updateWordPack);

/**
 * @route   DELETE /api/wordpacks/:id
 * @desc    Supprimer pack
 * @access  Private/Admin
 */
router.delete('/:id', auth, admin, wordPackController.deleteWordPack);

module.exports = router;
