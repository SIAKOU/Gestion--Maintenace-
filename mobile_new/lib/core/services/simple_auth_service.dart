import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/logger.dart';

class SimpleAuthService {
  static SimpleAuthService? _instance;
  static SimpleAuthService get instance {
    _instance ??= SimpleAuthService._();
    return _instance!;
  }
  
  SimpleAuthService._();

  final Dio _dio = Dio();
  final String _baseUrl = 'http://localhost:5000/api';
  
  // Clés de stockage
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';

  Map<String, dynamic>? _currentUser;
  String? _token;
  bool _isLoggedIn = false;

  /// Initialise le service
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(_tokenKey);
      _isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
      
      final userJson = prefs.getString(_userKey);
      if (userJson != null) {
        _currentUser = jsonDecode(userJson);
      }
      
      Logger.info('Service d\'authentification initialisé', 'SimpleAuth');
    } catch (e) {
      Logger.error('Erreur d\'initialisation', 'SimpleAuth', e);
    }
  }

  /// Connecte l'utilisateur
  Future<bool> login(String email, String password) async {
    try {
      Logger.info('Tentative de connexion pour $email', 'SimpleAuth');
      
      final response = await _dio.post(
        '$_baseUrl/auth/login',
        data: {
          'email': email,
          'password': password,
        },
        options: Options(
          headers: {'Content-Type': 'application/json'},
          validateStatus: (status) => true, // Accepter toutes les réponses
        ),
      );

      Logger.info('Réponse du serveur: ${response.statusCode}', 'SimpleAuth');
      Logger.info('Données reçues: ${response.data}', 'SimpleAuth');

      if (response.statusCode == 200 && response.data['success'] == true) {
        // Sauvegarder les données d'authentification
        _token = response.data['token'];
        _currentUser = response.data['user'];
        _isLoggedIn = true;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, _token!);
        await prefs.setString(_userKey, jsonEncode(_currentUser));
        await prefs.setBool(_isLoggedInKey, true);

        Logger.info('Connexion réussie pour ${_currentUser!['email']}', 'SimpleAuth');
        return true;
      } else {
        Logger.warning('Échec de connexion: ${response.data['error'] ?? 'Erreur inconnue'}', 'SimpleAuth');
        return false;
      }
    } catch (e) {
      Logger.error('Erreur lors de la connexion', 'SimpleAuth', e);
      return false;
    }
  }

  /// Déconnecte l'utilisateur
  Future<void> logout() async {
    try {
      if (_token != null) {
        await _dio.post(
          '$_baseUrl/auth/logout',
          options: Options(
            headers: {
              'Authorization': 'Bearer $_token',
              'Content-Type': 'application/json',
            },
          ),
        );
      }
    } catch (e) {
      Logger.warning('Erreur lors de la déconnexion côté serveur', 'SimpleAuth');
    } finally {
      // Nettoyer les données locales même en cas d'erreur
      _token = null;
      _currentUser = null;
      _isLoggedIn = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
      await prefs.setBool(_isLoggedInKey, false);
      
      Logger.info('Déconnexion effectuée', 'SimpleAuth');
    }
  }

  /// Vérifie si l'utilisateur est connecté
  bool get isLoggedIn => _isLoggedIn;

  /// Retourne l'utilisateur actuel
  Map<String, dynamic>? get currentUser => _currentUser;

  /// Retourne le token actuel
  String? get token => _token;

  /// Retourne le nom complet de l'utilisateur
  String get userName {
    if (_currentUser != null) {
      return '${_currentUser!['firstName']} ${_currentUser!['lastName']}';
    }
    return 'Utilisateur';
  }

  /// Retourne l'email de l'utilisateur
  String get userEmail => _currentUser?['email'] ?? '';

  /// Retourne le rôle de l'utilisateur
  String get userRole => _currentUser?['role'] ?? 'technician';

  /// Méthodes de connexion rapide pour les tests
  Future<bool> loginAsTest() => login('test@example.com', 'password123');
  Future<bool> loginAsAdmin() => login('admin@maintenance.com', 'admin123');
  Future<bool> loginAsTechnician() => login('technicien@maintenance.com', 'tech123');
}
