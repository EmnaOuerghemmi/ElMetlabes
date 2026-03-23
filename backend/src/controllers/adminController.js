const { Game, Player, User, Category, WordPack } = require('../models');
const { Op } = require('sequelize');

/**
 * @route   GET /api/admin/stats
 * @desc    Get comprehensive admin statistics
 * @access  Private/Admin
 */
exports.getAdminStats = async (req, res, next) => {
  try {
    // Total games played
    const totalGames = await Game.count();

    // Total unique players
    const totalPlayers = await Player.count({
      distinct: true,
      col: 'name'
    });

    // Total registered users
    const totalUsers = await User.count();

    // Active users (users who have played at least one game)
    const activeUsers = await User.count({
      include: [{
        model: Player,
        as: 'players',
        required: true
      }]
    });

    // Games by category
    const gamesByCategory = await Game.findAll({
      attributes: [
        'categoryId',
        [Game.sequelize.fn('COUNT', Game.sequelize.col('Game.id')), 'count']
      ],
      include: [{
        model: Category,
        as: 'category',
        attributes: ['id', 'name', 'icon']
      }],
      group: ['categoryId', 'category.id', 'category.name', 'category.icon']
    });

    // Format category usage
    const categoryUsage = gamesByCategory.map(game => ({
      categoryId: game.categoryId,
      categoryName: game.category?.name || 'Unknown',
      categoryIcon: game.category?.icon || '❓',
      count: parseInt(game.get('count'))
    }));

    // Word packs usage - Now we track wordPackId in Game model
    const wordPacksUsage = await Game.findAll({
      attributes: [
        'wordPackId',
        [Game.sequelize.fn('COUNT', Game.sequelize.col('Game.id')), 'count']
      ],
      include: [{
        model: WordPack,
        as: 'wordPack',
        attributes: ['id', 'language', 'difficulty', 'categoryId'],
        include: [{
          model: Category,
          as: 'category',
          attributes: ['name', 'icon']
        }]
      }],
      where: {
        wordPackId: {
          [Op.not]: null
        }
      },
      group: [
        'wordPackId',
        'wordPack.id',
        'wordPack.language',
        'wordPack.difficulty',
        'wordPack.categoryId',
        'wordPack->category.id',
        'wordPack->category.name',
        'wordPack->category.icon'
      ]
    });

    // Format word pack usage
    const packUsage = wordPacksUsage.map(game => ({
      packId: game.wordPackId,
      language: game.wordPack?.language || 'unknown',
      difficulty: game.wordPack?.difficulty || 'medium',
      categoryName: game.wordPack?.category?.name || 'Unknown',
      categoryIcon: game.wordPack?.category?.icon || '❓',
      count: parseInt(game.get('count'))
    }));

    // Games by language
    const gamesByLanguage = await Game.findAll({
      attributes: [
        'language',
        [Game.sequelize.fn('COUNT', Game.sequelize.col('id')), 'count']
      ],
      group: ['language']
    });

    const languageStats = gamesByLanguage.map(game => ({
      language: game.language,
      count: parseInt(game.get('count'))
    }));

    // Games by status
    const gamesByStatus = await Game.findAll({
      attributes: [
        'gameState',
        [Game.sequelize.fn('COUNT', Game.sequelize.col('id')), 'count']
      ],
      group: ['gameState']
    });

    const statusStats = gamesByStatus.map(game => ({
      status: game.gameState,
      count: parseInt(game.get('count'))
    }));

    // Recent games (last 10)
    const recentGames = await Game.findAll({
      limit: 10,
      order: [['createdAt', 'DESC']],
      include: [
        {
          model: Category,
          as: 'category',
          attributes: ['id', 'name', 'icon']
        }
      ]
    });

    // Average rounds per game
    const avgRounds = await Game.findAll({
      attributes: [
        [Game.sequelize.fn('AVG', Game.sequelize.col('currentRound')), 'avgRounds']
      ],
      where: {
        gameState: 'finished'
      }
    });

    const averageRounds = parseFloat(avgRounds[0]?.get('avgRounds') || 0).toFixed(2);

    res.json({
      success: true,
      data: {
        overview: {
          totalGames,
          totalPlayers,
          totalUsers,
          activeUsers,
          averageRounds: parseFloat(averageRounds)
        },
        categoryUsage,
        packUsage,
        languageStats,
        statusStats,
        recentGames
      }
    });
  } catch (error) {
    console.error('Error in getAdminStats:', error);
    next(error);
  }
};

/**
 * @route   GET /api/admin/games
 * @desc    Get all games with filters
 * @access  Private/Admin
 */
exports.getAllGames = async (req, res, next) => {
  try {
    const { 
      status, 
      categoryId, 
      language, 
      limit = 50, 
      offset = 0 
    } = req.query;

    const where = {};
    if (status) where.gameState = status;
    if (categoryId) where.categoryId = categoryId;
    if (language) where.language = language;

    const games = await Game.findAll({
      where,
      limit: parseInt(limit),
      offset: parseInt(offset),
      order: [['createdAt', 'DESC']],
      include: [
        {
          model: Category,
          as: 'category',
          attributes: ['id', 'name', 'icon']
        },
        {
          model: User,
          as: 'host',
          attributes: ['id', 'name', 'email']
        }
      ]
    });

    const totalCount = await Game.count({ where });

    res.json({
      success: true,
      count: games.length,
      total: totalCount,
      data: games
    });
  } catch (error) {
    console.error('Error in getAllGames:', error);
    next(error);
  }
};

/**
 * @route   DELETE /api/admin/games/:id
 * @desc    Delete a game (admin only)
 * @access  Private/Admin
 */
exports.deleteGame = async (req, res, next) => {
  try {
    const game = await Game.findByPk(req.params.id);

    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Game not found'
      });
    }

    // Players are stored in Game's JSONB field, no separate records to delete
    await game.destroy();

    res.json({
      success: true,
      message: 'Game deleted successfully'
    });
  } catch (error) {
    console.error('Error in deleteGame:', error);
    next(error);
  }
};

/**
 * @route   GET /api/admin/dashboard
 * @desc    Get dashboard summary data
 * @access  Private/Admin
 */
exports.getDashboardSummary = async (req, res, next) => {
  try {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const thisWeek = new Date();
    thisWeek.setDate(thisWeek.getDate() - 7);

    const thisMonth = new Date();
    thisMonth.setDate(1);

    // Games today
    const gamesToday = await Game.count({
      where: {
        createdAt: {
          [Op.gte]: today
        }
      }
    });

    // Games this week
    const gamesThisWeek = await Game.count({
      where: {
        createdAt: {
          [Op.gte]: thisWeek
        }
      }
    });

    // Games this month
    const gamesThisMonth = await Game.count({
      where: {
        createdAt: {
          [Op.gte]: thisMonth
        }
      }
    });

    // New users this week
    const newUsersThisWeek = await User.count({
      where: {
        createdAt: {
          [Op.gte]: thisWeek
        }
      }
    });

    // Active games
    const activeGames = await Game.count({
      where: {
        gameState: 'playing'
      }
    });

    // Most popular category this month
    const popularCategory = await Game.findAll({
      attributes: [
        'categoryId',
        [Game.sequelize.fn('COUNT', Game.sequelize.col('Game.id')), 'count']
      ],
      where: {
        createdAt: {
          [Op.gte]: thisMonth
        }
      },
      include: [{
        model: Category,
        as: 'category',
        attributes: ['name', 'icon']
      }],
      group: ['categoryId', 'category.id', 'category.name', 'category.icon'],
      order: [[Game.sequelize.literal('count'), 'DESC']],
      limit: 1
    });

    res.json({
      success: true,
      data: {
        gamesToday,
        gamesThisWeek,
        gamesThisMonth,
        newUsersThisWeek,
        activeGames,
        popularCategory: popularCategory[0] ? {
          name: popularCategory[0].category?.name || 'Unknown',
          icon: popularCategory[0].category?.icon || '❓',
          count: parseInt(popularCategory[0].get('count'))
        } : null
      }
    });
  } catch (error) {
    console.error('Error in getDashboardSummary:', error);
    next(error);
  }
};

module.exports = exports;
