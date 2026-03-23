const { Player, User } = require('../models');
const { Op } = require('sequelize');

/**
 * @route   GET /api/players/:id/stats
 * @desc    Statistiques d'un joueur
 * @access  Public
 */
exports.getPlayerStats = async (req, res, next) => {
  try {
    const player = await Player.findByPk(req.params.id, {
      include: [{
        model: User,
        as: 'user',
        attributes: ['id', 'name', 'email']
      }]
    });

    if (!player) {
      return res.status(404).json({
        success: false,
        message: 'Joueur non trouvé'
      });
    }

    // Calculer le taux de victoire
    const winRate = player.gamesPlayed > 0 
      ? ((player.gamesWon / player.gamesPlayed) * 100).toFixed(2)
      : 0;

    // Calculer le score moyen
    const avgScore = player.gamesPlayed > 0
      ? (player.totalScore / player.gamesPlayed).toFixed(2)
      : 0;

    res.json({
      success: true,
      data: {
        player,
        stats: {
          winRate: parseFloat(winRate),
          avgScore: parseFloat(avgScore)
        }
      }
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   GET /api/players/leaderboard
 * @desc    Classement des meilleurs joueurs
 * @access  Public
 */
exports.getLeaderboard = async (req, res, next) => {
  try {
    const { limit = 10 } = req.query;

    const players = await Player.findAll({
      where: {
        gamesPlayed: {
          [Op.gt]: 0
        }
      },
      include: [{
        model: User,
        as: 'user',
        attributes: ['id', 'name', 'email']
      }],
      order: [
        ['totalScore', 'DESC'],
        ['gamesWon', 'DESC']
      ],
      limit: parseInt(limit)
    });

    // Calculer les stats pour chaque joueur
    const leaderboard = players.map((player, index) => ({
      rank: index + 1,
      player,
      winRate: ((player.gamesWon / player.gamesPlayed) * 100).toFixed(2),
      avgScore: (player.totalScore / player.gamesPlayed).toFixed(2)
    }));

    res.json({
      success: true,
      count: leaderboard.length,
      data: leaderboard
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   POST /api/players
 * @desc    Créer un joueur invité
 * @access  Public
 */
exports.createGuestPlayer = async (req, res, next) => {
  try {
    const { name } = req.body;

    if (!name) {
      return res.status(400).json({
        success: false,
        message: 'Le nom du joueur est requis'
      });
    }

    const player = await Player.create({
      name,
      userId: null // Joueur invité
    });

    res.status(201).json({
      success: true,
      message: 'Joueur invité créé',
      data: player
    });
  } catch (error) {
    next(error);
  }
};
