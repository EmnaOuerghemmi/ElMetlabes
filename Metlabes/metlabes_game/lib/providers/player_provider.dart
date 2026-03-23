import 'package:flutter/foundation.dart';
import '../core/game_models.dart';

class PlayerNotifier extends ChangeNotifier {
  final List<Player> _players = [];

  // Getters
  List<Player> get players => List.unmodifiable(_players);
  int get playerCount => _players.length;

  /// Add a new player
  void addPlayer(String name) {
    if (name.trim().isEmpty) {
      throw Exception('Player name cannot be empty');
    }

    // Vérifier les doublons
    if (_players.any((p) => p.name.toLowerCase() == name.trim().toLowerCase())) {
      throw Exception('A player with this name already exists');
    }

    final player = Player(
      id: '${DateTime.now().millisecondsSinceEpoch}_${_players.length}',
      name: name.trim(),
    );

    _players.add(player);
    notifyListeners();
  }

  /// Add multiple players at once
  void addPlayers(List<String> names) {
    for (var name in names) {
      if (name.trim().isNotEmpty) {
        try {
          addPlayer(name);
        } catch (e) {
          // Skip duplicates
          continue;
        }
      }
    }
  }

  /// Remove a player by ID
  void removePlayer(String playerId) {
    _players.removeWhere((p) => p.id == playerId);
    notifyListeners();
  }

  /// Update player name
  void updatePlayerName(String playerId, String newName) {
    if (newName.trim().isEmpty) {
      throw Exception('Player name cannot be empty');
    }

    final index = _players.indexWhere((p) => p.id == playerId);
    if (index != -1) {
      _players[index] = _players[index].copyWith(name: newName.trim());
      notifyListeners();
    }
  }

  /// Get player by ID
  Player? getPlayerById(String playerId) {
    try {
      return _players.firstWhere((p) => p.id == playerId);
    } catch (e) {
      return null;
    }
  }

  /// Get player by name
  Player? getPlayerByName(String name) {
    try {
      return _players.firstWhere(
        (p) => p.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Clear all players
  void clearPlayers() {
    _players.clear();
    notifyListeners();
  }

  /// Check if a player name exists
  bool playerNameExists(String name) {
    return _players.any(
      (p) => p.name.toLowerCase() == name.trim().toLowerCase(),
    );
  }

  /// Get non-eliminated players
  List<Player> getActivePlayers() {
    return _players.where((p) => !p.isEliminated).toList();
  }

  /// Update player
  void updatePlayer(Player updatedPlayer) {
    final index = _players.indexWhere((p) => p.id == updatedPlayer.id);
    if (index != -1) {
      _players[index] = updatedPlayer;
      notifyListeners();
    }
  }

  /// Set all players (useful for loading saved game)
  void setPlayers(List<Player> players) {
    _players.clear();
    _players.addAll(players);
    notifyListeners();
  }

  /// Validate player count for game start
  bool canStartGame({int minPlayers = 3, int maxPlayers = 12}) {
    return _players.length >= minPlayers && _players.length <= maxPlayers;
  }
}
