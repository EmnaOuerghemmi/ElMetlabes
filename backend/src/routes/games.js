const express = require('express');
const router = express.Router();
const gameController = require('../controllers/gameController');
const auth = require('../middlewares/auth');

/**
 * @route   POST /api/games/create
 * @desc    Créer une partie
 * @access  Private
 */
router.post('/create', auth, gameController.createGame);

/**
 * @route   GET /api/games/:id
 * @desc    Détails partie
 * @access  Public
 */
router.get('/:id', gameController.getGameById);

/**
 * @route   PUT /api/games/:id/start
 * @desc    Démarrer partie
 * @access  Private
 */
router.put('/:id/start', auth, gameController.startGame);

/**
 * @route   PUT /api/games/:id/question
 * @desc    Ajouter question
 * @access  Public
 */
router.put('/:id/question', gameController.addQuestion);

/**
 * @route   PUT /api/games/:id/vote
 * @desc    Ajouter vote
 * @access  Public
 */
router.put('/:id/vote', gameController.addVote);

/**
 * @route   PUT /api/games/:id/next-round
 * @desc    Round suivant
 * @access  Private
 */
router.put('/:id/next-round', auth, gameController.nextRound);

/**
 * @route   PUT /api/games/:id/finish
 * @desc    Terminer partie
 * @access  Private
 */
router.put('/:id/finish', auth, gameController.finishGame);

/**
 * @route   GET /api/games/user/:userId
 * @desc    Historique utilisateur
 * @access  Public
 */
router.get('/user/:userId', gameController.getUserGames);

/**
 * @route   DELETE /api/games/:id
 * @desc    Supprimer partie
 * @access  Private
 */
router.delete('/:id', auth, gameController.deleteGame);

module.exports = router;
