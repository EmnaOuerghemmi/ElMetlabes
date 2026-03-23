import 'package:flutter/foundation.dart' hide Category;
import '../core/game_models.dart';
import '../utils/game_logic.dart';
import '../services/api_service.dart';

class GameNotifier extends ChangeNotifier {
  Game? _currentGame;
  Language _selectedLanguage = Language.french;
  bool _useCustomWords = false;
  String? _currentGameId; // ID du jeu sur le backend
  final ApiService _apiService = ApiService();
  Category? _selectedCategory; // Catégorie sélectionnée avant le début du jeu

  // Getters
  Game? get currentGame => _currentGame;
  GameState get currentState => _currentGame?.gameState ?? GameState.waiting;
  List<Player> get currentPlayers => _currentGame?.players ?? [];
  Category? get selectedCategory => _currentGame?.category ?? _selectedCategory;
  Language get selectedLanguage => _selectedLanguage;
  int get currentRound => _currentGame?.currentRound ?? 0;
  List<Question> get questions => _currentGame?.questions ?? [];
  String? get currentGameId => _currentGameId;
  
  bool get isMetlabesFound {
    if (_currentGame == null) return false;
    final metlabes = GameLogic.getMetlabes(_currentGame!.players);
    return metlabes?.isEliminated ?? false;
  }

  Player? get metlabesPlayer {
    if (_currentGame == null) return null;
    return GameLogic.getMetlabes(_currentGame!.players);
  }

  int get activePlayersCount {
    if (_currentGame == null) return 0;
    return GameLogic.countActivePlayers(_currentGame!.players);
  }

  // Set language
  void setLanguage(Language language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  // Set category
  void setCategory(Category category, String categoryId) {
    _selectedCategory = category; // Stocker la catégorie temporairement
    if (_currentGame != null) {
      _currentGame = _currentGame!.copyWith(category: category);
    }
    notifyListeners();
  }

  // Set custom words option
  void setUseCustomWords(bool value) {
    _useCustomWords = value;
    notifyListeners();
  }

  /// Start a new game
  Future<void> startGame({
    required List<Player> players,
    required Category category,
    Language? language,
  }) async {
    if (players.length < 2) {
      throw Exception('At least 2 players are required to start the game');
    }

    try {
      // Essayer de créer le jeu sur le backend
      final playerNames = players.map((p) => p.name).toList();

      final response = await _apiService.createGame(
        categoryId: category.id,
        language: (language ?? _selectedLanguage).toString().split('.').last,
        playerNames: playerNames,
      );

      // Récupérer l'ID de la partie créée
      final gameId = response['data']['id'];

      // Démarrer le jeu sur le backend (distribuer les mots)
      final gameData = await _apiService.startGame(gameId);
      
      // Mapper les données du backend vers notre modèle local
      _currentGameId = gameData['data']['id'];
      _currentGame = _mapBackendGameToLocal(gameData['data'], category);
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error creating game on backend: $e');
      // Fallback: Logique locale si le backend échoue
      _startGameLocally(players, category, language);
    }
  }

  /// Logique locale pour démarrer le jeu (fallback)
  void _startGameLocally(List<Player> players, Category category, Language? language) {
    // Sélectionner le(s) Metlabes (1 pour 3-7 joueurs, 2 pour 8-12 joueurs)
    final playersWithMetlabes = GameLogic.selectMetlabes(players);

    // Distribuer les mots (même mot pour tous sauf les Metlabes)
    final playersWithWords = GameLogic.distributeWords(
      playersWithMetlabes,
      category.id,
      language ?? _selectedLanguage,
      useCustomWords: _useCustomWords,
      category: category,
    );

    // Créer le jeu
    _currentGame = Game(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      players: playersWithWords,
      category: category,
      language: language ?? _selectedLanguage,
      currentRound: 1,
      gameState: GameState.showingWords,
    );

    notifyListeners();
  }

  /// Mapper les données du backend vers notre modèle local
  Game _mapBackendGameToLocal(Map<String, dynamic> backendGame, Category category) {
    final playersData = backendGame['players'] as List;
    final players = playersData.map((p) => Player(
      id: p['playerId'] ?? p['id'] ?? '',
      name: p['name'],
      word: p['word'],
      isMetlabes: p['isMetlabes'] ?? false,
      isEliminated: p['isEliminated'] ?? false,
      hasVoted: false,
    )).toList();

    return Game(
      id: backendGame['id'] ?? backendGame['_id'],
      players: players,
      category: category,
      language: backendGame['language'] == 'fr' ? Language.french : Language.english,
      currentRound: backendGame['currentRound'] ?? 1,
      gameState: _mapBackendGameState(backendGame['gameState']),
      questions: [],
    );
  }

  GameState _mapBackendGameState(String? state) {
    switch (state) {
      case 'waiting':
        return GameState.waiting;
      case 'playing':
        return GameState.showingWords;
      case 'voting':
        return GameState.voting;
      case 'finished':
        return GameState.finished;
      default:
        return GameState.showingWords;
    }
  }

  /// Progress to next round
  void nextRound() {
    if (_currentGame == null) return;

    // Vérifier si le jeu est terminé
    if (GameLogic.checkGameEnd(_currentGame!)) {
      _currentGame = _currentGame!.copyWith(gameState: GameState.finished);
      notifyListeners();
      return;
    }

    // Réinitialiser les votes
    final resetPlayers = GameLogic.resetVotes(_currentGame!.players);

    // Passer au round suivant
    _currentGame = _currentGame!.copyWith(
      currentRound: _currentGame!.currentRound + 1,
      gameState: GameState.questioning,
      players: resetPlayers,
      questions: [],
    );

    notifyListeners();
  }

  /// Add a question to the current game
  Future<void> addQuestion(Question question) async {
    if (_currentGame == null) return;

    // Mettre à jour localement d'abord
    final updatedQuestions = List<Question>.from(_currentGame!.questions)
      ..add(question);
    _currentGame = _currentGame!.copyWith(questions: updatedQuestions);
    notifyListeners();

    // Synchroniser avec le backend si disponible
    if (_currentGameId != null) {
      try {
        // Trouver les noms des joueurs depuis les IDs
        final asker = _currentGame!.players.firstWhere(
          (p) => p.id == question.askerId,
          orElse: () => _currentGame!.players.first,
        );
        final target = _currentGame!.players.firstWhere(
          (p) => p.id == question.targetId,
          orElse: () => _currentGame!.players.first,
        );
        
        await _apiService.addQuestion(
          gameId: _currentGameId!,
          question: {
            'round': _currentGame!.currentRound,
            'askerName': asker.name,
            'targetName': target.name,
            'question': question.question,
          },
        );
      } catch (e) {
        debugPrint('Error syncing question with backend: $e');
      }
    }
  }

  /// Submit a vote for a player
  Future<void> submitVote(String voterId, String votedPlayerId) async {
    if (_currentGame == null) return;

    // Marquer le votant comme ayant voté localement
    final updatedPlayers = _currentGame!.players.map((p) {
      if (p.id == voterId) {
        return p.copyWith(hasVoted: true);
      }
      return p;
    }).toList();

    _currentGame = _currentGame!.copyWith(players: updatedPlayers);

    // Vérifier si le Metlabes a été trouvé
    final metlabesFound = GameLogic.processVote(updatedPlayers, votedPlayerId);

    if (metlabesFound) {
      // Éliminer le Metlabes
      final playersWithEliminatedMetlabes = GameLogic.eliminatePlayer(
        updatedPlayers,
        votedPlayerId,
      );
      _currentGame = _currentGame!.copyWith(
        players: playersWithEliminatedMetlabes,
        gameState: GameState.finished,
      );
    } else {
      // Éliminer le joueur normal qui a été voté
      final playersWithEliminated = GameLogic.eliminatePlayer(
        updatedPlayers,
        votedPlayerId,
      );
      _currentGame = _currentGame!.copyWith(players: playersWithEliminated);
    }

    notifyListeners();

    // Synchroniser avec le backend si disponible
    if (_currentGameId != null) {
      try {
        final voter = _currentGame!.players.firstWhere((p) => p.id == voterId);
        final voted = _currentGame!.players.firstWhere((p) => p.id == votedPlayerId);
        
        await _apiService.addVote(
          gameId: _currentGameId!,
          vote: {
            'round': _currentGame!.currentRound,
            'voterName': voter.name,
            'votedPlayerName': voted.name,
          },
        );

        // Si le jeu est terminé, le marquer sur le backend
        if (_currentGame!.gameState == GameState.finished) {
          await _apiService.finishGame(_currentGameId!);
        }
      } catch (e) {
        debugPrint('Error syncing vote with backend: $e');
      }
    }
  }

  /// Update game state
  void updateGameState(GameState newState) {
    if (_currentGame == null) return;
    _currentGame = _currentGame!.copyWith(gameState: newState);
    notifyListeners();
  }

  /// Generate questions for the current round
  void generateQuestionsForRound() {
    if (_currentGame == null) return;

    final generatedQuestions = GameLogic.generateQuestions(
      _currentGame!.players,
      _currentGame!.currentRound,
    );

    _currentGame = _currentGame!.copyWith(questions: generatedQuestions);
    notifyListeners();
  }

  /// Update a question with an answer
  void updateQuestionAnswer(int questionIndex, String answer) {
    if (_currentGame == null || questionIndex >= _currentGame!.questions.length) {
      return;
    }

    final updatedQuestions = List<Question>.from(_currentGame!.questions);
    updatedQuestions[questionIndex] = updatedQuestions[questionIndex].copyWith(
      answer: answer,
    );

    _currentGame = _currentGame!.copyWith(questions: updatedQuestions);
    notifyListeners();
  }

  /// Check if all players have voted
  bool get allPlayersVoted {
    if (_currentGame == null) return false;
    return GameLogic.allPlayersVoted(_currentGame!.players);
  }

  /// Get game winner
  String getWinner() {
    if (_currentGame == null) return 'No game in progress';
    return GameLogic.determineWinner(_currentGame!);
  }

  /// Reset the game
  void resetGame() {
    _currentGame = null;
    _useCustomWords = false;
    notifyListeners();
  }
}
