const express = require('express');
const router = express.Router();
const categoryController = require('../controllers/categoryController');
const auth = require('../middlewares/auth');
const admin = require('../middlewares/admin');

/**
 * @route   GET /api/categories
 * @desc    Liste des catégories
 * @access  Public
 */
router.get('/', categoryController.getAllCategories);

/**
 * @route   GET /api/categories/:id
 * @desc    Détails catégorie
 * @access  Public
 */
router.get('/:id', categoryController.getCategoryById);

/**
 * @route   POST /api/categories
 * @desc    Créer catégorie
 * @access  Private/Admin
 */
router.post('/', auth, admin, categoryController.createCategory);

/**
 * @route   PUT /api/categories/:id
 * @desc    Modifier catégorie
 * @access  Private/Admin
 */
router.put('/:id', auth, admin, categoryController.updateCategory);

/**
 * @route   DELETE /api/categories/:id
 * @desc    Supprimer catégorie
 * @access  Private/Admin
 */
router.delete('/:id', auth, admin, categoryController.deleteCategory);

module.exports = router;
