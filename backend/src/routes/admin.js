const express = require('express');
const router = express.Router();
const adminController = require('../controllers/adminController');
const auth = require('../middlewares/auth');
const admin = require('../middlewares/admin');

/**
 * @route   GET /api/admin/stats
 * @desc    Get comprehensive admin statistics
 * @access  Private/Admin
 */
router.get('/stats', auth, admin, adminController.getAdminStats);

/**
 * @route   GET /api/admin/dashboard
 * @desc    Get dashboard summary data
 * @access  Private/Admin
 */
router.get('/dashboard', auth, admin, adminController.getDashboardSummary);

/**
 * @route   GET /api/admin/games
 * @desc    Get all games with filters
 * @access  Private/Admin
 */
router.get('/games', auth, admin, adminController.getAllGames);

/**
 * @route   DELETE /api/admin/games/:id
 * @desc    Delete a game
 * @access  Private/Admin
 */
router.delete('/games/:id', auth, admin, adminController.deleteGame);

module.exports = router;
