const express = require('express');
const router = express.Router();
const userController = require('../controllers/userController');
const auth = require('../middlewares/auth');
const admin = require('../middlewares/admin');

/**
 * @route   GET /api/users
 * @desc    Liste des utilisateurs
 * @access  Private/Admin
 */
router.get('/', auth, admin, userController.getAllUsers);

/**
 * @route   GET /api/users/:id
 * @desc    Détails utilisateur
 * @access  Private
 */
router.get('/:id', auth, userController.getUserById);

/**
 * @route   PUT /api/users/:id
 * @desc    Modifier utilisateur
 * @access  Private
 */
router.put('/:id', auth, userController.updateUser);

/**
 * @route   PATCH /api/users/:id/toggle-admin
 * @desc    Promouvoir/Révoquer admin
 * @access  Private/Admin
 */
router.patch('/:id/toggle-admin', auth, admin, userController.toggleAdmin);

/**
 * @route   DELETE /api/users/:id
 * @desc    Supprimer utilisateur
 * @access  Private/Admin
 */
router.delete('/:id', auth, admin, userController.deleteUser);

module.exports = router;
