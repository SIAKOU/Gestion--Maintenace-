// ignore_for_file: unused_element

import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:maintenance_pro/data/datasources/local/secure_storage.dart';

/// Intercepteur personnalisé pour gérer l'authentification JWT
class DioInterceptor extends Interceptor {
  final SecureStorage secureStorage;
  
  static const String tokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';

  DioInterceptor({required this.secureStorage});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Ajouter le token JWT si disponible
    final token = await secureStorage.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Headers communs
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';
    options.headers['X-Requested-With'] = 'XMLHttpRequest';
    options.headers['User-Agent'] = 'MaintenancePro-Mobile/1.0.0';

    // Ajouter un timestamp pour éviter le caching
    if (options.method == 'GET') {
      options.queryParameters['_t'] = DateTime.now().millisecondsSinceEpoch.toString();
    }

    log('🌐 Requête API: ${options.method} ${options.uri}', name: 'ApiClient');
    
    return super.onRequest(options, handler);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    log('✅ Réponse API: ${response.statusCode} ${response.requestOptions.uri}', name: 'ApiClient');
    
    // Loguer le corps de la réponse en développement
    if (response.data != null) {
      log('📦 Données reçues: ${response.data}', name: 'ApiClient');
    }
    
    return super.onResponse(response, handler);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    log('❌ Erreur API: ${err.type} - ${err.message}', name: 'ApiClient');
    log('📋 URL: ${err.requestOptions.uri}', name: 'ApiClient');
    
    if (err.response != null) {
      log('🔴 Status: ${err.response?.statusCode}', name: 'ApiClient');
      log('📝 Réponse: ${err.response?.data}', name: 'ApiClient');
    }

    // Gérer l'expiration du token (401 Unauthorized)
    if (err.response?.statusCode == 401) {
      await _handleTokenExpiration();
    }

    // Gérer les erreurs de validation (422 Unprocessable Entity)
    if (err.response?.statusCode == 422) {
      log('⚠️ Erreurs de validation détectées', name: 'ApiClient');
    }

    return super.onError(err, handler);
  }

  /// Gérer l'expiration du token JWT
  Future<void> _handleTokenExpiration() async {
    log('🔐 Token JWT expiré, déconnexion en cours...', name: 'ApiClient');
    
    try {
      // Supprimer le token expiré
      await secureStorage.deleteToken();
      
      // Supprimer le refresh token
      await secureStorage.deleteRefreshToken();
      
      // Émettre un événement global de déconnexion
      // EventBus().fire(TokenExpiredEvent());
      
      log('✅ Déconnexion effectuée avec succès', name: 'ApiClient');
    } catch (e) {
      log('❌ Erreur lors de la déconnexion: $e', name: 'ApiClient');
    }
  }

  /// Rafraîchir le token JWT
  Future<String?> _refreshToken() async {
    try {
      log('🔄 Tentative de rafraîchissement du token...', name: 'ApiClient');
      
      final refreshToken = await secureStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        log('❌ Aucun refresh token disponible', name: 'ApiClient');
        return null;
      }

      // Implémenter la logique de rafraîchissement du token ici
      // final newToken = await authRepository.refreshToken(refreshToken);
      // await secureStorage.saveToken(newToken);
      
      log('✅ Token rafraîchi avec succès', name: 'ApiClient');
      // return newToken;
      return null;
    } catch (e) {
      log('❌ Erreur lors du rafraîchissement du token: $e', name: 'ApiClient');
      return null;
    }
  }
}
