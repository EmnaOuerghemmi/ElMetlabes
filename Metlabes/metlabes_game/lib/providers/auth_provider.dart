import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/auth_models.dart';
import '../services/api_service.dart'; // also exports ApiException

class AuthNotifier extends ChangeNotifier {
  AppUser? _currentUser;
  String? _lastError;
  final ApiService _apiService = ApiService();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    // Client ID Web OAuth 2.0 depuis Google Cloud Console
    clientId: kIsWeb 
        ? '398804037338-1e69tmlqlsu4v9ihl8v0vkm811igtdl0.apps.googleusercontent.com'
        : null,
    scopes: ['email', 'profile'],
  );

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  String? get lastError => _lastError;

  AuthNotifier() {
    _init();
  }

  Future<void> _init() async {
    await _apiService.init();
    await _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      // Tenter de récupérer l'utilisateur depuis le backend
      if (_apiService.token != null) {
        final response = await _apiService.getCurrentUser();
        // Backend returns { success: true, data: user }
        final userData = response['data'] ?? response['user'] ?? response;
        _currentUser = AppUser.fromJson(userData as Map<String, dynamic>);
        await _saveUserLocally();
        notifyListeners();
      } else {
        // Sinon, charger depuis le cache local
        final prefs = await SharedPreferences.getInstance();
        final userJson = prefs.getString('current_user');
        if (userJson != null) {
          _currentUser = AppUser.fromJson(json.decode(userJson));
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
      // En cas d'erreur, essayer de charger depuis le cache
      try {
        final prefs = await SharedPreferences.getInstance();
        final userJson = prefs.getString('current_user');
        if (userJson != null) {
          _currentUser = AppUser.fromJson(json.decode(userJson));
          notifyListeners();
        }
      } catch (localError) {
        debugPrint('Error loading user from cache: $localError');
      }
    }
  }

  Future<void> _saveUserLocally() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_currentUser != null) {
        await prefs.setString('current_user', json.encode(_currentUser!.toJson()));
      } else {
        await prefs.remove('current_user');
      }
    } catch (e) {
      debugPrint('Error saving user locally: $e');
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      _lastError = null;
      final response = await _apiService.login(
        email: email,
        password: password,
      );

      debugPrint('Login response: $response');

      // Gérer différents formats de réponse du backend
      Map<String, dynamic> userData;
      if (response['data'] != null && response['data']['user'] != null) {
        // Format: { success: true, message: "...", data: { user: {...}, token: "..." } }
        userData = response['data']['user'];
      } else if (response['user'] != null) {
        userData = response['user'];
      } else if (response['email'] != null) {
        userData = response;
      } else {
        debugPrint('Login: Invalid response format: $response');
        _lastError = 'Erreur serveur: format de réponse invalide';
        return false;
      }

      _currentUser = AppUser.fromJson(userData);

      // Sauvegarder localement (ignorer les erreurs de SharedPreferences)
      try {
        await _saveUserLocally();
      } catch (e) {
        debugPrint('Warning: Could not save user locally: $e');
        // On continue quand même - le login a réussi
      }

      notifyListeners();
      return true;
    } on ApiException catch (e) {
      debugPrint('Login API error: ${e.message}');
      _lastError = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      // Vérifier si c'est une erreur de stockage local
      if (e.toString().contains('SharedPreferences') ||
          e.toString().contains('channel-error')) {
        // Si le user est déjà défini, le login a réussi
        if (_currentUser != null) {
          notifyListeners();
          return true;
        }
      }
      _lastError = 'Email ou mot de passe incorrect';
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    try {
      _lastError = null;
      final response = await _apiService.register(
        email: email,
        password: password,
        name: name,
      );

      // Debug: voir la structure de la réponse
      debugPrint('Register response: $response');

      // Gérer différents formats de réponse du backend
      Map<String, dynamic> userData;
      if (response['data'] != null && response['data']['user'] != null) {
        // Format: { success: true, message: "...", data: { user: {...}, token: "..." } }
        userData = response['data']['user'];
      } else if (response['user'] != null) {
        // Format: { user: {...}, token: "..." }
        userData = response['user'];
      } else if (response['email'] != null) {
        // Format: { email: "...", name: "...", ... }
        userData = response;
      } else {
        debugPrint('Register: Invalid response format: $response');
        _lastError = 'Erreur serveur: format de réponse invalide';
        return false;
      }

      _currentUser = AppUser.fromJson(userData);

      // Sauvegarder localement (ignorer les erreurs de SharedPreferences)
      try {
        await _saveUserLocally();
      } catch (e) {
        debugPrint('Warning: Could not save user locally: $e');
        // On continue quand même - l'inscription a réussi
      }

      notifyListeners();
      return true;
    } on ApiException catch (e) {
      debugPrint('Register API error: ${e.message}');
      _lastError = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('Register error: $e');
      // Vérifier si c'est une erreur de stockage local
      if (e.toString().contains('SharedPreferences') ||
          e.toString().contains('channel-error')) {
        if (_currentUser != null) {
          notifyListeners();
          return true;
        }
      }
      _lastError = 'Erreur lors de l\'inscription: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Logout error: $e');
    } finally {
      _currentUser = null;
      await _saveUserLocally();
      notifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        return false; // User cancelled
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final email = googleUser.email;
      final name = googleUser.displayName ?? 'User';
      // Send googleId (the user's Google sub ID) AND token for backend verification
      final googleId = googleUser.id;
      
      // Envoyer au backend pour créer/récupérer l'utilisateur
      final response = await _apiService.googleSignIn(
        googleToken: googleAuth.idToken ?? googleId,
        email: email,
        name: name,
      );
      
      // Gérer différents formats de réponse du backend
      Map<String, dynamic> userData;
      if (response['data'] != null && response['data']['user'] != null) {
        userData = response['data']['user'];
      } else if (response['data'] != null && response['data']['email'] != null) {
        userData = response['data'];
      } else if (response['user'] != null) {
        userData = response['user'];
      } else if (response['email'] != null) {
        userData = response;
      } else {
        _lastError = 'Erreur serveur: format de réponse invalide';
        return false;
      }
      
      _currentUser = AppUser.fromJson(userData);
      await _saveUserLocally();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error signing in with Google: $e');
      _lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update the current user's profile
  Future<bool> updateProfile({String? name, String? email, String? password}) async {
    try {
      if (_currentUser == null) return false;
      _lastError = null;
      final response = await _apiService.updateUserProfile(
        _currentUser!.id,
        name: name,
        email: email,
        password: password,
      );
      final userData = response['data'] ?? response['user'] ?? response;
      _currentUser = AppUser.fromJson(userData as Map<String, dynamic>);
      await _saveUserLocally();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _lastError = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return false;
    }
  }
}
