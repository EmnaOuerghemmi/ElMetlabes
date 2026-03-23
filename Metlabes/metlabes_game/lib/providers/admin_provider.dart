import 'package:flutter/foundation.dart' hide Category;
import '../core/game_models.dart';
import '../services/api_service.dart';

class AdminNotifier extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Local statistics (cache) - deprecated, kept for backward compatibility
  int _gamesPlayed = 0;
  int _totalPlayers = 0;
  final Map<String, int> _packUsageCount = {};
  final Map<String, int> _categoryUsageCount = {};
  final List<GameRecord> _gameHistory = [];
  final Set<String> _uniquePlayers = {};

  // Backend statistics (primary source)
  Map<String, dynamic>? _statsData;
  bool _statsLoading = false;
  String? _statsError;

  Map<String, dynamic>? _dashboardData;
  bool _dashboardLoading = false;

  List<dynamic> _allGames = [];
  bool _gamesLoading = false;

  // Categories and WordPacks from backend
  List<Category> _categories = [];
  Map<String, List<dynamic>> _wordPacks = {};

  // Getters
  int get gamesPlayed => _statsData?['overview']?['totalGames'] ?? _gamesPlayed;
  int get totalPlayers => _statsData?['overview']?['totalPlayers'] ?? _uniquePlayers.length;
  Map<String, int> get mostUsedPacks => Map.unmodifiable(_packUsageCount);
  List<GameRecord> get gameHistory => List.unmodifiable(_gameHistory);
  List<Category> get categories => List.unmodifiable(_categories);
  
  bool get statsLoading => _statsLoading;
  String? get statsError => _statsError;
  Map<String, dynamic>? get statsData => _statsData;
  
  bool get dashboardLoading => _dashboardLoading;
  Map<String, dynamic>? get dashboardData => _dashboardData;
  
  bool get gamesLoading => _gamesLoading;
  List<dynamic> get allGames => List.unmodifiable(_allGames);

  /// Track a completed game (local cache - deprecated)
  void trackGame(Game game) {
    _gamesPlayed++;

    // Track category usage
    final categoryId = game.category.id;
    _categoryUsageCount[categoryId] = (_categoryUsageCount[categoryId] ?? 0) + 1;

    // Track word packs usage
    for (var wordPack in game.category.wordPacks) {
      final packKey = '${wordPack.name}_${wordPack.language.name}';
      _packUsageCount[packKey] = (_packUsageCount[packKey] ?? 0) + 1;
    }

    // Track unique players
    for (var player in game.players) {
      _uniquePlayers.add(player.id);
    }

    // Add to history
    final record = GameRecord(
      gameId: game.id,
      categoryId: categoryId,
      categoryName: game.category.name,
      language: game.language,
      playerCount: game.players.length,
      rounds: game.currentRound,
      winner: _determineWinner(game),
      timestamp: DateTime.now(),
      players: game.players.map((p) => p.name).toList(),
      isInnovativeMode: game.isInnovativeMode,
    );

    _gameHistory.add(record);

    notifyListeners();
  }

  // ==================== BACKEND STATS METHODS ====================

  /// Load statistics from backend
  Future<void> loadStats() async {
    _statsLoading = true;
    _statsError = null;
    notifyListeners();

    try {
      _statsData = await _apiService.getAdminStats();
    } catch (e) {
      _statsError = 'Failed to load statistics: $e';
      debugPrint('Error loading admin stats: $e');
    } finally {
      _statsLoading = false;
      notifyListeners();
    }
  }

  /// Load dashboard summary
  Future<void> loadDashboard() async {
    _dashboardLoading = true;
    notifyListeners();

    try {
      _dashboardData = await _apiService.getDashboardSummary();
    } catch (e) {
      debugPrint('Error loading dashboard: $e');
    } finally {
      _dashboardLoading = false;
      notifyListeners();
    }
  }

  /// Load all games with filters
  Future<void> loadAllGames({
    String? status,
    String? categoryId,
    String? language,
    int limit = 50,
  }) async {
    _gamesLoading = true;
    notifyListeners();

    try {
      _allGames = await _apiService.getAllGamesAdmin(
        status: status,
        categoryId: categoryId,
        language: language,
        limit: limit,
      );
    } catch (e) {
      debugPrint('Error loading games: $e');
    } finally {
      _gamesLoading = false;
      notifyListeners();
    }
  }

  /// Delete a game (admin only)
  Future<bool> deleteGame(String gameId) async {
    try {
      await _apiService.deleteGameAdmin(gameId);
      // Remove from local cache if exists
      _allGames.removeWhere((game) => game['id'] == gameId || game['_id'] == gameId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting game: $e');
      return false;
    }
  }

  /// Get statistics summary (from backend data)
  Map<String, dynamic> getStats() {
    if (_statsData == null) {
      // Fallback to local cache
      return {
        'gamesPlayed': _gamesPlayed,
        'totalPlayers': _uniquePlayers.length,
        'averagePlayersPerGame': _gamesPlayed > 0
            ? (_totalPlayers / _gamesPlayed).toStringAsFixed(1)
            : '0',
        'mostUsedCategory': getMostUsedCategory(),
        'mostUsedPack': getPopularPacks().isNotEmpty
            ? getPopularPacks().first['name']
            : 'None',
      };
    }

    final overview = _statsData!['overview'] ?? {};
    return {
      'gamesPlayed': overview['totalGames'] ?? 0,
      'totalPlayers': overview['totalPlayers'] ?? 0,
      'totalUsers': overview['totalUsers'] ?? 0,
      'activeUsers': overview['activeUsers'] ?? 0,
      'averageRounds': overview['averageRounds'] ?? 0.0,
    };
  }

  /// Get most popular word packs (from backend data)
  List<Map<String, dynamic>> getPopularPacks({int limit = 5}) {
    if (_statsData == null || _statsData!['packUsage'] == null) {
      // Fallback to local cache
      final sortedPacks = _packUsageCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return sortedPacks.take(limit).map((entry) {
        return {
          'name': entry.key,
          'usageCount': entry.value,
        };
      }).toList();
    }

    final packUsage = List<Map<String, dynamic>>.from(_statsData!['packUsage'])
      ..sort((a, b) => (b['count'] ?? 0).compareTo(a['count'] ?? 0));

    return packUsage.take(limit).map((pack) {
      return {
        'name': '${pack['categoryName']} (${pack['language']})',
        'usageCount': pack['count'] ?? 0,
        'difficulty': pack['difficulty'],
      };
    }).toList();
  }

  /// Get active players (players who played recently)
  List<String> getActivePlayers({int daysAgo = 7}) {
    final cutoffDate = DateTime.now().subtract(Duration(days: daysAgo));
    final recentGames = _gameHistory.where(
      (game) => game.timestamp.isAfter(cutoffDate),
    );

    final activePlayers = <String>{};
    for (var game in recentGames) {
      activePlayers.addAll(game.players);
    }
    return activePlayers.toList();
  }

  /// Get most used category (from backend data)
  String? getMostUsedCategory() {
    if (_statsData != null && _statsData!['categoryUsage'] != null) {
      final categoryUsage = List<Map<String, dynamic>>.from(_statsData!['categoryUsage']);
      if (categoryUsage.isEmpty) return null;
      
      categoryUsage.sort((a, b) => (b['count'] ?? 0).compareTo(a['count'] ?? 0));
      return categoryUsage.first['categoryName'];
    }

    // Fallback to local cache
    if (_categoryUsageCount.isEmpty) return null;

    final sortedCategories = _categoryUsageCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedCategories.first.key;
  }

  /// Get games by language (from backend data)
  Map<Language, int> getGamesByLanguage() {
    if (_statsData == null || _statsData!['languageStats'] == null) {
      // Fallback to local cache
      final languageCount = <Language, int>{};

      for (var game in _gameHistory) {
        languageCount[game.language] = (languageCount[game.language] ?? 0) + 1;
      }

      return languageCount;
    }

    final languageStats = List<Map<String, dynamic>>.from(_statsData!['languageStats']);
    final languageCount = <Language, int>{};

    for (var stat in languageStats) {
      final langStr = stat['language'] as String?;
      if (langStr != null) {
        try {
          final lang = Language.values.firstWhere(
            (l) => l.name.toLowerCase() == langStr.toLowerCase(),
            orElse: () => Language.french,
          );
          languageCount[lang] = stat['count'] ?? 0;
        } catch (e) {
          debugPrint('Unknown language: $langStr');
        }
      }
    }

    return languageCount;
  }

  /// Get average rounds per game (from backend data)
  double getAverageRoundsPerGame() {
    if (_statsData != null && _statsData!['overview'] != null) {
      return (_statsData!['overview']['averageRounds'] ?? 0.0).toDouble();
    }

    // Fallback to local cache
    if (_gameHistory.isEmpty) return 0.0;

    final totalRounds = _gameHistory.fold<int>(
      0,
      (sum, game) => sum + game.rounds,
    );

    return totalRounds / _gameHistory.length;
  }

  /// Get recent games (from backend data)
  List<GameRecord> getRecentGames({int limit = 10}) {
    if (_statsData != null && _statsData!['recentGames'] != null) {
      final recentGamesData = List<Map<String, dynamic>>.from(_statsData!['recentGames']);
      
      return recentGamesData.take(limit).map((gameData) {
        // Convert backend game data to GameRecord
        return _mapBackendGameToRecord(gameData);
      }).toList();
    }

    // Fallback to local cache
    final sortedGames = List<GameRecord>.from(_gameHistory)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return sortedGames.take(limit).toList();
  }

  /// Map backend game data to GameRecord
  GameRecord _mapBackendGameToRecord(Map<String, dynamic> gameData) {
    final players = gameData['players'] as List<dynamic>? ?? [];
    
    return GameRecord(
      gameId: gameData['_id'] ?? gameData['id'] ?? '',
      categoryId: gameData['categoryId'] ?? gameData['category']?['id'] ?? '',
      categoryName: gameData['category']?['name'] ?? 'Unknown',
      language: _parseLanguage(gameData['language']),
      playerCount: players.length,
      rounds: gameData['currentRound'] ?? 0,
      winner: _determineWinnerFromData(gameData),
      timestamp: DateTime.parse(gameData['createdAt'] ?? DateTime.now().toIso8601String()),
      players: players.map((p) => p['name'] as String? ?? 'Unknown').toList(),
      isInnovativeMode: gameData['isInnovativeMode'] ?? false,
    );
  }

  /// Parse language string to Language enum
  Language _parseLanguage(String? langStr) {
    if (langStr == null) return Language.french;
    try {
      return Language.values.firstWhere(
        (l) => l.name.toLowerCase() == langStr.toLowerCase(),
        orElse: () => Language.french,
      );
    } catch (e) {
      return Language.french;
    }
  }

  /// Determine winner from backend game data
  String _determineWinnerFromData(Map<String, dynamic> gameData) {
    final players = gameData['players'] as List<dynamic>? ?? [];
    
    if (players.isEmpty) return 'Unknown';
    
    final metlabes = players.firstWhere(
      (p) => p['isMetlabes'] == true,
      orElse: () => null,
    );

    if (metlabes != null && metlabes['isEliminated'] == true) {
      return 'Players';
    }

    final activePlayers = players.where((p) => p['isEliminated'] != true).length;
    if (activePlayers == 1 && metlabes != null && metlabes['isEliminated'] != true) {
      return metlabes['name'] ?? 'Metlabes';
    }

    if (gameData['status'] == 'finished') {
      return gameData['winner'] ?? 'Unknown';
    }

    return 'In Progress';
  }

  /// Reset all statistics
  void resetStats() {
    _gamesPlayed = 0;
    _totalPlayers = 0;
    _packUsageCount.clear();
    _categoryUsageCount.clear();
    _gameHistory.clear();
    _uniquePlayers.clear();
    notifyListeners();
  }

  // ==================== USER MANAGEMENT (Admin) ====================

  List<Map<String, dynamic>> _users = [];
  bool _usersLoading = false;

  List<Map<String, dynamic>> get users => List.unmodifiable(_users);
  bool get usersLoading => _usersLoading;

  /// Load all users from backend (admin only)
  Future<void> loadUsers() async {
    _usersLoading = true;
    notifyListeners();
    try {
      final data = await _apiService.getUsers();
      _users = data.cast<Map<String, dynamic>>().toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading users: $e');
    } finally {
      _usersLoading = false;
      notifyListeners();
    }
  }

  /// Toggle admin role for a user
  Future<bool> toggleUserAdmin(String userId) async {
    try {
      final response = await _apiService.toggleUserAdmin(userId);
      final updated = response['data'] as Map<String, dynamic>?;
      if (updated != null) {
        final idx = _users.indexWhere((u) => u['id'] == userId);
        if (idx != -1) {
          _users[idx] = updated;
          notifyListeners();
        }
      }
      return true;
    } catch (e) {
      debugPrint('Error toggling admin: $e');
      return false;
    }
  }

  /// Delete a user (admin only)
  Future<bool> deleteUser(String userId) async {
    try {
      await _apiService.deleteUser(userId);
      _users.removeWhere((u) => u['id'] == userId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting user: $e');
      return false;
    }
  }

  // ==================== BACKEND INTEGRATION ====================

  /// Load categories from backend
  Future<void> loadCategories() async {
    try {
      final data = await _apiService.getCategories();
      _categories = data
          .cast<Map<String, dynamic>>()
          .map((cat) => _mapBackendCategory(cat))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading categories from backend: $e');
      // Garder les catégories locales existantes en cas d'erreur
    }
  }

  /// Create a new category (admin only)
  Future<bool> createCategory({
    required String name,
    required String icon,
  }) async {
    try {
      final response = await _apiService.createCategory(
        name: name,
        icon: icon,
      );
      // Backend returns { success, message, data: category }
      final rawCat = response['data'] ?? response['category'];
      if (rawCat != null) {
        final newCategory = _mapBackendCategory(rawCat as Map<String, dynamic>);
        _categories.add(newCategory);
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error creating category: $e');
      return false;
    }
  }

  /// Update a category (admin only)
  Future<bool> updateCategory(String id, Map<String, dynamic> data) async {
    try {
      await _apiService.updateCategory(id, data);
      await loadCategories(); // Recharger les catégories
      return true;
    } catch (e) {
      debugPrint('Error updating category: $e');
      return false;
    }
  }

  /// Delete a category (admin only)
  Future<bool> deleteCategory(String id) async {
    try {
      await _apiService.deleteCategory(id);
      _categories.removeWhere((cat) => cat.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting category: $e');
      return false;
    }
  }

  /// Load word packs for a category
  Future<List<dynamic>> loadWordPacks({String? categoryId, String? language}) async {
    try {
      final packs = await _apiService.getWordPacks(
        categoryId: categoryId,
        language: language,
      );
      
      if (categoryId != null) {
        _wordPacks[categoryId] = packs;
      }
      
      notifyListeners();
      return packs;
    } catch (e) {
      debugPrint('Error loading word packs: $e');
      return [];
    }
  }

  /// Create a new word pack (admin only)
  Future<bool> createWordPack({
    required String categoryId,
    required String language,
    required List<String> words,
    String difficulty = 'medium',
  }) async {
    try {
      await _apiService.createWordPack(
        categoryId: categoryId,
        language: language,
        words: words,
        difficulty: difficulty,
      );
      
      // Recharger les packs pour cette catégorie
      await loadWordPacks(categoryId: categoryId);
      return true;
    } catch (e) {
      debugPrint('Error creating word pack: $e');
      return false;
    }
  }

  /// Update a word pack (admin only)
  Future<bool> updateWordPack(String id, Map<String, dynamic> data) async {
    try {
      await _apiService.updateWordPack(id, data);
      return true;
    } catch (e) {
      debugPrint('Error updating word pack: $e');
      return false;
    }
  }

  /// Delete a word pack (admin only)
  Future<bool> deleteWordPack(String id) async {
    try {
      await _apiService.deleteWordPack(id);
      return true;
    } catch (e) {
      debugPrint('Error deleting word pack: $e');
      return false;
    }
  }

  /// Load game history from backend
  Future<void> loadGameHistory(String userId) async {
    try {
      final games = await _apiService.getUserGames(userId);
      // TODO: Mapper les jeux du backend vers GameRecord
      debugPrint('Loaded ${games.length} games from backend');
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading game history: $e');
    }
  }

  /// Load leaderboard
  Future<List<dynamic>> loadLeaderboard() async {
    try {
      return await _apiService.getLeaderboard();
    } catch (e) {
      debugPrint('Error loading leaderboard: $e');
      return [];
    }
  }

  /// Helper to map backend category to local model
  Category _mapBackendCategory(Map<String, dynamic> backendCat) {
    return Category(
      id: backendCat['_id'] ?? backendCat['id'],
      name: backendCat['name'],
      icon: backendCat['icon'],
      wordPacks: [], // Les word packs seront chargés séparément
    );
  }

  /// Helper to determine winner from game
  String _determineWinner(Game game) {
    final metlabes = game.players.firstWhere(
      (p) => p.isMetlabes,
      orElse: () => game.players.first,
    );

    if (metlabes.isEliminated) {
      return 'Players';
    }

    final activePlayers = game.players.where((p) => !p.isEliminated).length;
    if (activePlayers == 1 && !metlabes.isEliminated) {
      return metlabes.name;
    }

    return 'Unknown';
  }
}

/// Game record model for tracking history
class GameRecord {
  final String gameId;
  final String categoryId;
  final String categoryName;
  final Language language;
  final int playerCount;
  final int rounds;
  final String? winner;
  final DateTime timestamp;
  final List<String> players;
  final bool isInnovativeMode;

  GameRecord({
    required this.gameId,
    required this.categoryId,
    required this.categoryName,
    required this.language,
    required this.playerCount,
    required this.rounds,
    this.winner,
    required this.timestamp,
    required this.players,
    required this.isInnovativeMode,
  });
}
