import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/game_models.dart';

class StorageService {
  static const String _gameHistoryKey = 'game_history';
  static const String _playerStatsKey = 'player_stats';
  static const String _settingsKey = 'settings';
  static const String _customWordsKey = 'custom_words';

  static SharedPreferences? _prefs;

  /// Initialize storage service
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Get SharedPreferences instance
  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('StorageService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  /// Save game history
  static Future<bool> saveGameHistory(List<Map<String, dynamic>> history) async {
    final jsonString = jsonEncode(history);
    return await prefs.setString(_gameHistoryKey, jsonString);
  }

  /// Load game history
  static List<Map<String, dynamic>> loadGameHistory() {
    final jsonString = prefs.getString(_gameHistoryKey);
    if (jsonString == null) return [];
    
    try {
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  /// Save player statistics
  static Future<bool> savePlayerStats(Map<String, dynamic> stats) async {
    final jsonString = jsonEncode(stats);
    return await prefs.setString(_playerStatsKey, jsonString);
  }

  /// Load player statistics
  static Map<String, dynamic> loadPlayerStats() {
    final jsonString = prefs.getString(_playerStatsKey);
    if (jsonString == null) return {};
    
    try {
      return jsonDecode(jsonString);
    } catch (e) {
      return {};
    }
  }

  /// Save custom words
  static Future<bool> saveCustomWords(List<String> words) async {
    return await prefs.setStringList(_customWordsKey, words);
  }

  /// Load custom words
  static List<String> loadCustomWords() {
    return prefs.getStringList(_customWordsKey) ?? [];
  }

  /// Save game settings
  static Future<bool> saveSettings(Map<String, dynamic> settings) async {
    final jsonString = jsonEncode(settings);
    return await prefs.setString(_settingsKey, jsonString);
  }

  /// Load game settings
  static Map<String, dynamic> loadSettings() {
    final jsonString = prefs.getString(_settingsKey);
    if (jsonString == null) return {};
    
    try {
      return jsonDecode(jsonString);
    } catch (e) {
      return {};
    }
  }

  /// Clear all data
  static Future<bool> clearAll() async {
    return await prefs.clear();
  }

  /// Clear specific key
  static Future<bool> clearKey(String key) async {
    return await prefs.remove(key);
  }

  /// Save player data
  static Future<bool> savePlayer(Player player) async {
    final key = 'player_${player.id}';
    final jsonString = jsonEncode(player.toJson());
    return await prefs.setString(key, jsonString);
  }

  /// Load player data
  static Player? loadPlayer(String playerId) {
    final key = 'player_$playerId';
    final jsonString = prefs.getString(key);
    if (jsonString == null) return null;
    
    try {
      final json = jsonDecode(jsonString);
      return Player.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  /// Check if data exists
  static bool hasData(String key) {
    return prefs.containsKey(key);
  }
}
