import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;

  // Initialiser le token depuis le stockage local
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
    } catch (e) {
      debugPrint('Warning: Could not load token from SharedPreferences: $e');
      // Continue without token - user will need to login again
    }
  }

  // Sauvegarder le token
  Future<void> setToken(String? token) async {
    _token = token;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (token != null) {
        await prefs.setString('auth_token', token);
      } else {
        await prefs.remove('auth_token');
      }
    } catch (e) {
      debugPrint('Warning: Could not save token to SharedPreferences: $e');
      // Token is still set in memory, continue without persistence
    }
  }

  // Récupérer le token actuel
  String? get token => _token;

  // ==================== AUTH ENDPOINTS ====================

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.auth}/register'),
      headers: ApiConfig.headers,
      body: jsonEncode({
        'email': email,
        'password': password,
        'name': name,
      }),
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    // Gérer le format {success, message, data: {user, token}}
    if (data['data'] != null && data['data']['token'] != null) {
      await setToken(data['data']['token']);
    } else if (data['token'] != null) {
      await setToken(data['token']);
    }
    return data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.auth}/login'),
      headers: ApiConfig.headers,
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    // Gérer le format {success, message, data: {user, token}}
    if (data['data'] != null && data['data']['token'] != null) {
      await setToken(data['data']['token']);
    } else if (data['token'] != null) {
      await setToken(data['token']);
    }
    return data;
  }

  Future<Map<String, dynamic>> googleSignIn({
    required String googleToken,
    required String email,
    required String name,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.auth}/google-signin'),
      headers: ApiConfig.headers,
      body: jsonEncode({
        'googleToken': googleToken,
        'email': email,
        'name': name,
      }),
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    // Gérer le format {success, message, data: {user, token}}
    if (data['data'] != null && data['data']['token'] != null) {
      await setToken(data['data']['token']);
    } else if (data['token'] != null) {
      await setToken(data['token']);
    }
    return data;
  }

  Future<void> logout() async {
    try {
      if (_token != null) {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}${ApiConfig.auth}/logout'),
          headers: ApiConfig.headersWithAuth(_token!),
        ).timeout(ApiConfig.timeout);
      }
    } catch (e) {
      // Continuer même si l'appel échoue
    } finally {
      await setToken(null);
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    if (_token == null) {
      throw Exception('Not authenticated');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.auth}/me'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // ==================== CATEGORY ENDPOINTS ====================

  Future<List<dynamic>> getCategories() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}'),
      headers: _token != null 
          ? ApiConfig.headersWithAuth(_token!) 
          : ApiConfig.headers,
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    // Backend returns { success, count, data: [...] }
    return data['data'] ?? data['categories'] ?? [];
  }

  Future<Map<String, dynamic>> getCategory(String id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}/$id'),
      headers: _token != null 
          ? ApiConfig.headersWithAuth(_token!) 
          : ApiConfig.headers,
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createCategory({
    required String name,
    required String icon,
  }) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}'),
      headers: ApiConfig.headersWithAuth(_token!),
      body: jsonEncode({
        'name': name,
        'icon': icon,
        'isActive': true,
      }),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateCategory(String id, Map<String, dynamic> data) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}/$id'),
      headers: ApiConfig.headersWithAuth(_token!),
      body: jsonEncode(data),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<void> deleteCategory(String id) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.categories}/$id'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);

    _handleResponse(response);
  }

  // ==================== WORDPACK ENDPOINTS ====================

  Future<List<dynamic>> getWordPacks({String? categoryId, String? language}) async {
    var url = '${ApiConfig.baseUrl}${ApiConfig.wordpacks}';
    final queryParams = <String, String>{};
    
    if (categoryId != null) queryParams['categoryId'] = categoryId;
    if (language != null) queryParams['language'] = language;
    
    if (queryParams.isNotEmpty) {
      url += '?${Uri(queryParameters: queryParams).query}';
    }

    final response = await http.get(
      Uri.parse(url),
      headers: _token != null 
          ? ApiConfig.headersWithAuth(_token!) 
          : ApiConfig.headers,
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    // Backend returns { success, count, data: [...] }
    return data['data'] ?? data['wordPacks'] ?? [];
  }

  Future<Map<String, dynamic>> createWordPack({
    required String categoryId,
    required String language,
    required List<String> words,
    String difficulty = 'medium',
  }) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.wordpacks}'),
      headers: ApiConfig.headersWithAuth(_token!),
      body: jsonEncode({
        'categoryId': categoryId,
        'language': language,
        'words': words,
        'difficulty': difficulty,
      }),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateWordPack(String id, Map<String, dynamic> data) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.wordpacks}/$id'),
      headers: ApiConfig.headersWithAuth(_token!),
      body: jsonEncode(data),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<void> deleteWordPack(String id) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.wordpacks}/$id'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);

    _handleResponse(response);
  }

  // ==================== GAME ENDPOINTS ====================

  Future<Map<String, dynamic>> createGame({
    required String categoryId,
    required String language,
    required List<String> playerNames,
  }) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.games}/create'),
      headers: ApiConfig.headersWithAuth(_token!),
      body: jsonEncode({
        'categoryId': categoryId,
        'language': language,
        'playerNames': playerNames,
      }),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getGame(String id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.games}/$id'),
      headers: _token != null 
          ? ApiConfig.headersWithAuth(_token!) 
          : ApiConfig.headers,
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> startGame(String id) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.games}/$id/start'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> addQuestion({
    required String gameId,
    required Map<String, dynamic> question,
  }) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.games}/$gameId/question'),
      headers: ApiConfig.headersWithAuth(_token!),
      body: jsonEncode(question),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> addVote({
    required String gameId,
    required Map<String, dynamic> vote,
  }) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.games}/$gameId/vote'),
      headers: ApiConfig.headersWithAuth(_token!),
      body: jsonEncode(vote),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> nextRound(String gameId) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.games}/$gameId/next-round'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> finishGame(String gameId) async {
    if (_token == null) {
      throw Exception('Authentication required');
    }

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.games}/$gameId/finish'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<List<dynamic>> getUserGames(String userId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.games}/user/$userId'),
      headers: _token != null 
          ? ApiConfig.headersWithAuth(_token!) 
          : ApiConfig.headers,
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    // Backend returns { success, count, data: [...] }
    return data['data'] ?? data['games'] ?? [];
  }

  // ==================== PLAYER STATS ENDPOINTS ====================

  Future<Map<String, dynamic>> getPlayerStats(String playerId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.players}/$playerId/stats'),
      headers: _token != null 
          ? ApiConfig.headersWithAuth(_token!) 
          : ApiConfig.headers,
    ).timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  Future<List<dynamic>> getLeaderboard() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.players}/leaderboard'),
      headers: _token != null 
          ? ApiConfig.headersWithAuth(_token!) 
          : ApiConfig.headers,
    ).timeout(ApiConfig.timeout);

    final data = _handleResponse(response);
    // Backend returns { success, count, data: [...] }
    return data['data'] ?? data['leaderboard'] ?? [];
  }

  // ==================== USER MANAGEMENT ENDPOINTS ====================

  /// GET /api/users — admin only
  Future<List<dynamic>> getUsers() async {
    if (_token == null) throw Exception('Authentication required');
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.users}'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);
    final data = _handleResponse(response);
    return data['data'] ?? [];
  }

  /// GET /api/users/:id
  Future<Map<String, dynamic>> getUserById(String id) async {
    if (_token == null) throw Exception('Authentication required');
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.users}/$id'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);
    final data = _handleResponse(response);
    return data['data'] ?? data;
  }

  /// PUT /api/users/:id — update own profile or admin updating any user
  Future<Map<String, dynamic>> updateUserProfile(
    String id, {
    String? name,
    String? email,
    String? password,
  }) async {
    if (_token == null) throw Exception('Authentication required');
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;
    if (password != null) body['password'] = password;

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.users}/$id'),
      headers: ApiConfig.headersWithAuth(_token!),
      body: jsonEncode(body),
    ).timeout(ApiConfig.timeout);
    return _handleResponse(response);
  }

  /// PATCH /api/users/:id/toggle-admin — admin only
  Future<Map<String, dynamic>> toggleUserAdmin(String id) async {
    if (_token == null) throw Exception('Authentication required');
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.users}/$id/toggle-admin'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);
    return _handleResponse(response);
  }

  /// DELETE /api/users/:id — admin only
  Future<void> deleteUser(String id) async {
    if (_token == null) throw Exception('Authentication required');
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.users}/$id'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);
    _handleResponse(response);
  }

  // ==================== ADMIN STATS ENDPOINTS ====================

  /// GET /api/admin/stats — comprehensive admin statistics
  Future<Map<String, dynamic>> getAdminStats() async {
    if (_token == null) throw Exception('Authentication required');
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.admin}/stats'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);
    final data = _handleResponse(response);
    return data['data'] ?? data;
  }

  /// GET /api/admin/dashboard — dashboard summary data
  Future<Map<String, dynamic>> getDashboardSummary() async {
    if (_token == null) throw Exception('Authentication required');
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.admin}/dashboard'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);
    final data = _handleResponse(response);
    return data['data'] ?? data;
  }

  /// GET /api/admin/games — all games with filters
  Future<List<dynamic>> getAllGamesAdmin({
    String? status,
    String? categoryId,
    String? language,
    int limit = 50,
    int offset = 0,
  }) async {
    if (_token == null) throw Exception('Authentication required');
    
    var url = '${ApiConfig.baseUrl}${ApiConfig.admin}/games';
    final queryParams = <String, String>{
      'limit': limit.toString(),
      'offset': offset.toString(),
    };
    
    if (status != null) queryParams['status'] = status;
    if (categoryId != null) queryParams['categoryId'] = categoryId;
    if (language != null) queryParams['language'] = language;
    
    url += '?${Uri(queryParameters: queryParams).query}';

    final response = await http.get(
      Uri.parse(url),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);
    
    final data = _handleResponse(response);
    return data['data'] ?? [];
  }

  /// DELETE /api/admin/games/:id — delete a game (admin only)
  Future<void> deleteGameAdmin(String id) async {
    if (_token == null) throw Exception('Authentication required');
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.admin}/games/$id'),
      headers: ApiConfig.headersWithAuth(_token!),
    ).timeout(ApiConfig.timeout);
    _handleResponse(response);
  }

  // ==================== HELPER METHODS ====================

  Map<String, dynamic> _handleResponse(http.Response response) {
    debugPrint('Response status: ${response.statusCode}');
    debugPrint('Response body: ${response.body}');
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      // Vérifier si le body est vide
      if (response.body.isEmpty || response.body == 'null') {
        debugPrint('Warning: Empty response body');
        return {};
      }
      
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        } else {
          debugPrint('Warning: Response is not a Map, got: ${decoded.runtimeType}');
          return {'data': decoded};
        }
      } catch (e) {
        debugPrint('Error decoding JSON: $e');
        return {};
      }
    } else {
      try {
        final error = jsonDecode(response.body);
        throw ApiException(
          message: error['message'] ?? 'Une erreur est survenue',
          statusCode: response.statusCode,
        );
      } catch (e) {
        throw ApiException(
          message: 'Erreur ${response.statusCode}: ${response.body}',
          statusCode: response.statusCode,
        );
      }
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException({required this.message, required this.statusCode});

  @override
  String toString() => message;
}
