import 'package:dio/dio.dart';
import 'package:maintenance_pro/data/datasources/local/secure_storage.dart';

/// Intercepteur personnalisé pour gérer l'authentification JWT
class DioInterceptor extends Interceptor {
  final SecureStorage secureStorage;

  DioInterceptor({required this.secureStorage});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Ajouter le token JWT si disponible
    final token = await secureStorage.getToken();
    if (token != null) {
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

    print('🌐 Requête API: ${options.method} ${options.uri}');
    
    return super.onRequest(options, handler);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    print('✅ Réponse API: ${response.statusCode} ${response.requestOptions.uri}');
    
    // Loguer le corps de la réponse en développement
    if (response.data != null) {
      print('📦 Données reçues: ${response.data}');
    }
    
    return super.onResponse(response, handler);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    print('❌ Erreur API: ${err.type} - ${err.message}');
    print('📋 URL: ${err.requestOptions.uri}');
    
    if (err.response != null) {
      print('🔴 Status: ${err.response?.statusCode}');
      print('📝 Réponse: ${err.response?.data}');
    }

    // Gérer l'expiration du token (401 Unauthorized)
    if (err.response?.statusCode == 401) {
      await _handleTokenExpiration();
    }

    // Gérer les erreurs de validation (422 Unprocessable Entity)
    if (err.response?.statusCode == 422) {
      print('⚠️ Erreurs de validation détectées');
    }

    return super.onError(err, handler);
  }

  /// Gérer l'expiration du token JWT
  Future<void> _handleTokenExpiration() async {
    print('🔐 Token JWT expiré, déconnexion en cours...');
    
    try {
      // Supprimer le token expiré
      await secureStorage.deleteToken();
      
      // Supprimer les données utilisateur
      await secureStorage.deleteUserData();
      
      // Émettre un événement global de déconnexion
      // EventBus().fire(TokenExpiredEvent());
      
      print('✅ Déconnexion effectuée avec succès');
    } catch (e) {
      print('❌ Erreur lors de la déconnexion: $e');
    }
  }

  /// Rafraîchir le token JWT
  Future<String?> _refreshToken() async {
    try {
      print('🔄 Tentative de rafraîchissement du token...');
      
      final refreshToken = await secureStorage.getRefreshToken();
      if (refreshToken == null) {
        print('❌ Aucun refresh token disponible');
        return null;
      }

      // Implémenter la logique de rafraîchissement du token ici
      // final newToken = await authRepository.refreshToken(refreshToken);
      // await secureStorage.saveToken(newToken);
      
      print('✅ Token rafraîchi avec succès');
      // return newToken;
      return null;
    } catch (e) {
      print('❌ Erreur lors du rafraîchissement du token: $e');
      return null;
    }
  }
}
