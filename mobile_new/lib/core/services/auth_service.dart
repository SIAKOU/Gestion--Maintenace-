// lib/core/services/auth_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dartz/dartz.dart';
import '../errors/failures.dart';
import '../errors/failures_extended.dart';
import '../../domain/entities/user_entity.dart';
import '../../data/repositories/auth_repository_impl_real.dart';
import 'api_service.dart';
import '../utils/logger.dart';

/// Service d'authentification réel intégré avec le backend Node.js/Express
class AuthService {
  static const String _authTokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';
  
  static AuthService? _instance;
  late SharedPreferences _prefs;
  late AuthRepositoryImpl _authRepository;
  UserEntity? _currentUser;
  
  AuthService._() {
    _authRepository = AuthRepositoryImpl(ApiService.instance);
  }
  
  static AuthService get instance {
    _instance ??= AuthService._();
    return _instance!;
  }
  
  /// Initialise le service d'authentification
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadUserFromStorage();
  }
  
  /// Charge les données utilisateur depuis le stockage local
  Future<void> _loadUserFromStorage() async {
    try {
      final userJson = _prefs.getString(_userDataKey);
      if (userJson != null) {
        _currentUser = UserEntity.fromJson(jsonDecode(userJson));
      }
    } catch (e) {
      Logger.error('Erreur lors du chargement de l\'utilisateur', 'AuthService', e);
    }
  }
  
  /// Sauvegarde les données utilisateur dans le stockage local
  Future<void> _saveUserToStorage(UserEntity user) async {
    try {
      final userJson = jsonEncode(user.toJson());
      await _prefs.setString(_userDataKey, userJson);
      _currentUser = user;
    } catch (e) {
      Logger.error('Erreur lors de la sauvegarde de l\'utilisateur', 'AuthService', e);
    }
  }
  
  /// Retourne l'utilisateur actuel
  UserEntity? get currentUser => _currentUser;
  
  /// Retourne l'ID de l'utilisateur connecté
  String? get currentUserId => _currentUser?.id;
  
  /// Retourne le nom de l'utilisateur connecté
  String get currentUserName => _currentUser?.fullName ?? 'Utilisateur';
  
  /// Retourne le rôle de l'utilisateur connecté
  String get currentUserRole => _currentUser?.role ?? 'technician';
  
  /// Vérifie si l'utilisateur est connecté
  bool get isLoggedIn {
    return _prefs.getBool(_isLoggedInKey) ?? false;
  }
  
  /// Connecte un utilisateur avec email/mot de passe
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final result = await _authRepository.login(
        email,
        password,
      );
      
      return result.fold(
        (failure) => Left(failure),
        (authEntity) async {
          // Sauvegarder les informations d'authentification
          await _prefs.setString(_authTokenKey, authEntity.token);
          await _prefs.setBool(_isLoggedInKey, true);
          await _saveUserToStorage(authEntity.user);
          
          return Right(authEntity.user);
        },
      );
    } catch (e) {
      return Left(UnexpectedFailure('Erreur lors de la connexion: $e'));
    }
  }
  
  /// Déconnecte l'utilisateur
  Future<Either<Failure, void>> logout() async {
    try {
      // Appeler l'API de déconnexion
      await _authRepository.logout();
      
      // Nettoyer le stockage local
      await _prefs.remove(_authTokenKey);
      await _prefs.remove(_userDataKey);
      await _prefs.setBool(_isLoggedInKey, false);
      
      _currentUser = null;
      
      return const Right(null);
    } catch (e) {
      // Même en cas d'erreur, nettoyer le stockage local
      await _prefs.remove(_authTokenKey);
      await _prefs.remove(_userDataKey);
      await _prefs.setBool(_isLoggedInKey, false);
      
      _currentUser = null;
      
      return Left(UnexpectedFailure('Erreur lors de la déconnexion: $e'));
    }
  }
  
  /// Vérifie si l'utilisateur est authentifié auprès du serveur
  Future<Either<Failure, bool>> checkAuthStatus() async {
    try {
      return await _authRepository.isAuthenticated();
    } catch (e) {
      return Left(UnexpectedFailure('Erreur lors de la vérification: $e'));
    }
  }
  
  /// Rafraîchit le token d'authentification
  Future<Either<Failure, void>> refreshToken() async {
    try {
      return await _authRepository.refreshToken();
    } catch (e) {
      return Left(UnexpectedFailure('Erreur lors du rafraîchissement: $e'));
    }
  }
  
  /// Récupère le profil utilisateur actuel depuis le serveur
  Future<Either<Failure, UserEntity>> getCurrentUserProfile() async {
    try {
      final result = await _authRepository.getCurrentUser();
      
      return result.fold(
        (failure) => Left(failure),
        (user) async {
          await _saveUserToStorage(user);
          return Right(user);
        },
      );
    } catch (e) {
      return Left(UnexpectedFailure('Erreur lors de la récupération du profil: $e'));
    }
  }
  
  /// Demande une réinitialisation de mot de passe
  Future<Either<Failure, void>> requestPasswordReset(String email) async {
    try {
      return await _authRepository.requestPasswordReset(email);
    } catch (e) {
      return Left(UnexpectedFailure('Erreur lors de la demande: $e'));
    }
  }
  
  /// Change le mot de passe utilisateur
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      return await _authRepository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } catch (e) {
      return Left(UnexpectedFailure('Erreur lors du changement: $e'));
    }
  }
  
  // ========== Méthodes utilitaires ==========
  
  /// Retourne l'ID de l'utilisateur connecté (version méthode)
  String? getCurrentUserId() {
    return currentUserId;
  }
  
  /// Retourne le nom de l'utilisateur connecté (version méthode)
  String getCurrentUserName() {
    return currentUserName;
  }
  
  /// Retourne le rôle de l'utilisateur connecté (version méthode)
  String getCurrentUserRole() {
    return currentUserRole;
  }
  
  // ========== Méthodes de connexion rapide pour le développement ==========
  
  /// Connecte l'utilisateur par défaut (pour développement/test)
  Future<Either<Failure, UserEntity>> loginAsDefaultUser() async {
    // Utiliser des credentials par défaut pour le développement
    return await login(
      email: 'user@example.com',
      password: 'password123',
    );
  }
  
  /// Connecte en tant qu'administrateur (pour développement/test)
  Future<Either<Failure, UserEntity>> loginAsAdmin() async {
    return await login(
      email: 'admin@example.com',
      password: 'admin123',
    );
  }
  
  /// Connecte en tant que superviseur (pour développement/test)
  Future<Either<Failure, UserEntity>> loginAsSupervisor() async {
    return await login(
      email: 'supervisor@example.com',
      password: 'supervisor123',
    );
  }
}
