const { Game, Category, WordPack, Player, User } = require('../models');
const { Op } = require('sequelize');

/**
 * Sélectionne des mots aléatoires depuis un pack
 */
const getRandomWords = (wordPack, count) => {
  const shuffled = [...wordPack.words].sort(() => 0.5 - Math.random());
  return shuffled.slice(0, count);
};

/**
 * Détermine le nombre de Metlabes selon le nombre de joueurs
 * 3-7 joueurs = 1 Metlabes
 * 8-12 joueurs = 2 Metlabes
 */
const getMetlabesCount = (playerCount) => {
  if (playerCount >= 3 && playerCount <= 7) {
    return 1;
  } else if (playerCount >= 8 && playerCount <= 12) {
    return 2;
  }
  return 1; // Par défaut
};

/**
 * Sélectionne aléatoirement les Metlabes parmi les joueurs
 * Retourne un tableau d'indices
 */
const selectMetlabes = (players) => {
  const metlabesCount = getMetlabesCount(players.length);
  const indices = [];
  const availableIndices = [...Array(players.length).keys()];
  
  for (let i = 0; i < metlabesCount; i++) {
    const randomIndex = Math.floor(Math.random() * availableIndices.length);
    indices.push(availableIndices[randomIndex]);
    availableIndices.splice(randomIndex, 1);
  }
  
  return indices;
};

/**
 * @route   POST /api/games/create
 * @desc    Créer une nouvelle partie
 * @access  Private
 */
exports.createGame = async (req, res, next) => {
  try {
    const { categoryId, language, maxRounds, playerNames } = req.body;

    // Validation
    if (!categoryId || !playerNames || playerNames.length < 3) {
      return res.status(400).json({
        success: false,
        message: 'CategoryId et minimum 3 joueurs requis'
      });
    }

    // Vérifier le nombre maximum de joueurs
    if (playerNames.length > 12) {
      return res.status(400).json({
        success: false,
        message: 'Maximum 12 joueurs autorisés'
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

    // Créer les objets joueurs initiaux
    const players = playerNames.map(name => ({
      playerId: null,
      name,
      word: null,
      isMetlabes: false,
      score: 0,
      isEliminated: false
    }));

    // Créer la partie
    const game = await Game.create({
      hostUserId: req.user.id,
      categoryId,
      language: language || 'fr',
      maxRounds: maxRounds || 3,
      players,
      currentRound: 0,
      gameState: 'waiting'
    });

    res.status(201).json({
      success: true,
      message: 'Partie créée avec succès',
      data: game
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   GET /api/games/:id
 * @desc    Détails d'une partie
 * @access  Public
 */
exports.getGameById = async (req, res, next) => {
  try {
    const game = await Game.findByPk(req.params.id, {
      include: [
        { model: User, as: 'host', attributes: ['id', 'name', 'email'] },
        { model: Category, as: 'category' },
        { model: Player, as: 'winner' }
      ]
    });

    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Partie non trouvée'
      });
    }

    res.json({
      success: true,
      data: game
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   PUT /api/games/:id/start
 * @desc    Démarrer la partie (distribuer les mots)
 * @access  Private
 */
exports.startGame = async (req, res, next) => {
  try {
    const game = await Game.findByPk(req.params.id);

    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Partie non trouvée'
      });
    }

    // Vérifier que c'est l'hôte
    if (game.hostUserId !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Seul l\'hôte peut démarrer la partie'
      });
    }

    // Vérifier l'état de la partie
    if (game.gameState !== 'waiting') {
      return res.status(400).json({
        success: false,
        message: 'La partie a déjà démarré'
      });
    }

    // Récupérer un pack de mots pour cette catégorie et langue
    const wordPack = await WordPack.findOne({
      where: {
        categoryId: game.categoryId,
        language: game.language
      }
    });

    if (!wordPack || wordPack.words.length < 2) {
      return res.status(400).json({
        success: false,
        message: 'Pas assez de mots disponibles pour cette catégorie'
      });
    }

    // Sélectionner les Metlabes
    const metlabesIndices = selectMetlabes(game.players);
    
    // Sélectionner 2 mots : un pour les joueurs normaux, un pour les Metlabes
    const randomWords = getRandomWords(wordPack, 2);
    const normalWord = randomWords[0];  // Le même mot pour tous les joueurs normaux
    const metlabesWord = randomWords[1]; // Le mot différent pour le(s) Metlabes

    // Distribuer les mots
    const updatedPlayers = game.players.map((player, index) => ({
      ...player,
      word: metlabesIndices.includes(index) ? metlabesWord : normalWord,
      isMetlabes: metlabesIndices.includes(index)
    }));

    // Mettre à jour la partie
    game.players = updatedPlayers;
    game.wordPackId = wordPack.id; // Sauvegarder le pack utilisé
    game.currentRound = 1;
    game.gameState = 'playing';

    await game.save();

    res.json({
      success: true,
      message: 'Partie démarrée',
      data: game
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   PUT /api/games/:id/question
 * @desc    Ajouter une question
 * @access  Public
 */
exports.addQuestion = async (req, res, next) => {
  try {
    const game = await Game.findByPk(req.params.id);

    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Partie non trouvée'
      });
    }

    const { askerName, targetName, question } = req.body;

    if (!askerName || !targetName || !question) {
      return res.status(400).json({
        success: false,
        message: 'Tous les champs sont requis'
      });
    }

    // Ajouter la question
    const newQuestion = {
      round: game.currentRound,
      askerName,
      targetName,
      question,
      timestamp: new Date()
    };

    game.questions = [...game.questions, newQuestion];
    await game.save();

    res.json({
      success: true,
      message: 'Question ajoutée',
      data: game
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   PUT /api/games/:id/vote
 * @desc    Ajouter un vote
 * @access  Public
 */
exports.addVote = async (req, res, next) => {
  try {
    const game = await Game.findByPk(req.params.id);

    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Partie non trouvée'
      });
    }

    const { voterName, votedPlayerName } = req.body;

    if (!voterName || !votedPlayerName) {
      return res.status(400).json({
        success: false,
        message: 'VoterName et votedPlayerName requis'
      });
    }

    // Vérifier si le joueur a déjà voté ce round
    const alreadyVoted = game.votes.some(
      vote => vote.round === game.currentRound && vote.voterName === voterName
    );

    if (alreadyVoted) {
      return res.status(400).json({
        success: false,
        message: 'Ce joueur a déjà voté pour ce round'
      });
    }

    // Ajouter le vote
    const newVote = {
      round: game.currentRound,
      voterName,
      votedPlayerName,
      timestamp: new Date()
    };

    game.votes = [...game.votes, newVote];
    game.gameState = 'voting';
    await game.save();

    res.json({
      success: true,
      message: 'Vote enregistré',
      data: game
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   PUT /api/games/:id/next-round
 * @desc    Passer au round suivant
 * @access  Private
 */
exports.nextRound = async (req, res, next) => {
  try {
    const game = await Game.findByPk(req.params.id);

    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Partie non trouvée'
      });
    }

    // Vérifier que c'est l'hôte
    if (game.hostUserId !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Seul l\'hôte peut passer au round suivant'
      });
    }

    // Calculer les scores basés sur les votes du round actuel
    const currentRoundVotes = game.votes.filter(v => v.round === game.currentRound);
    
    // Compter les votes pour chaque joueur
    const voteCount = {};
    currentRoundVotes.forEach(vote => {
      voteCount[vote.votedPlayerName] = (voteCount[vote.votedPlayerName] || 0) + 1;
    });

    // Trouver le joueur le plus voté (supposé Metlabes)
    let mostVotedPlayer = null;
    let maxVotes = 0;
    
    Object.entries(voteCount).forEach(([playerName, votes]) => {
      if (votes > maxVotes) {
        maxVotes = votes;
        mostVotedPlayer = playerName;
      }
    });

    // Mettre à jour les joueurs
    const updatedPlayers = game.players.map(player => {
      if (player.name === mostVotedPlayer) {
        return {
          ...player,
          isEliminated: true,
          score: player.score + (player.isMetlabes ? 0 : 10) // Bonus si ce n'est pas le Metlabes
        };
      }
      return player;
    });

    game.players = updatedPlayers;

    // Vérifier si on doit terminer ou continuer
    if (game.currentRound >= game.maxRounds) {
      game.gameState = 'finished';
      game.finishedAt = new Date();
    } else {
      game.currentRound += 1;
      game.gameState = 'playing';
    }

    await game.save();

    res.json({
      success: true,
      message: game.gameState === 'finished' ? 'Partie terminée' : 'Round suivant',
      data: game
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   PUT /api/games/:id/finish
 * @desc    Terminer la partie et calculer les scores finaux
 * @access  Private
 */
exports.finishGame = async (req, res, next) => {
  try {
    const game = await Game.findByPk(req.params.id);

    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Partie non trouvée'
      });
    }

    // Vérifier que c'est l'hôte
    if (game.hostUserId !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Seul l\'hôte peut terminer la partie'
      });
    }

    // Trouver le gagnant (score le plus élevé)
    let winner = game.players[0];
    game.players.forEach(player => {
      if (player.score > winner.score) {
        winner = player;
      }
    });

    // Mettre à jour les statistiques des joueurs
    for (const player of game.players) {
      if (player.playerId) {
        const playerRecord = await Player.findByPk(player.playerId);
        if (playerRecord) {
          playerRecord.gamesPlayed += 1;
          playerRecord.totalScore += player.score;
          if (player.name === winner.name) {
            playerRecord.gamesWon += 1;
          }
          await playerRecord.save();
        }
      }
    }

    game.gameState = 'finished';
    game.finishedAt = new Date();
    
    // Essayer de trouver le winnerId si c'est un joueur enregistré
    const winnerPlayer = await Player.findOne({ where: { name: winner.name } });
    if (winnerPlayer) {
      game.winnerId = winnerPlayer.id;
    }

    await game.save();

    res.json({
      success: true,
      message: 'Partie terminée',
      data: {
        game,
        winner
      }
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   GET /api/games/user/:userId
 * @desc    Historique des parties d'un utilisateur
 * @access  Public
 */
exports.getUserGames = async (req, res, next) => {
  try {
    const games = await Game.findAll({
      where: { hostUserId: req.params.userId },
      include: [
        { model: Category, as: 'category' },
        { model: Player, as: 'winner' }
      ],
      order: [['createdAt', 'DESC']]
    });

    res.json({
      success: true,
      count: games.length,
      data: games
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   DELETE /api/games/:id
 * @desc    Supprimer une partie
 * @access  Private
 */
exports.deleteGame = async (req, res, next) => {
  try {
    const game = await Game.findByPk(req.params.id);

    if (!game) {
      return res.status(404).json({
        success: false,
        message: 'Partie non trouvée'
      });
    }

    // Vérifier que c'est l'hôte ou un admin
    if (game.hostUserId !== req.user.id && !req.user.isAdmin) {
      return res.status(403).json({
        success: false,
        message: 'Accès refusé'
      });
    }

    await game.destroy();

    res.json({
      success: true,
      message: 'Partie supprimée'
    });
  } catch (error) {
    next(error);
  }
};
