const express = require('express');
const router = express.Router();
const playerController = require('../controllers/playerController');

/**
 * @route   GET /api/players/:id/stats
 * @desc    Statistiques joueur
 * @access  Public
 */
router.get('/:id/stats', playerController.getPlayerStats);

/**
 * @route   GET /api/players/leaderboard
 * @desc    Classement
 * @access  Public
 */
router.get('/leaderboard', playerController.getLeaderboard);

/**
 * @route   POST /api/players
 * @desc    Créer joueur invité
 * @access  Public
 */
router.post('/', playerController.createGuestPlayer);

module.exports = router;
