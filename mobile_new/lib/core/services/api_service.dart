// lib/core/services/api_service.dart

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../network/api_response.dart';
import '../errors/exceptions.dart';

/// Service API principal pour communiquer avec le backend Node.js/Express
class ApiService {
  static ApiService? _instance;
  late final Dio _dio;
  late final Logger _logger;
  String? _authToken;

  ApiService._() {
    _logger = Logger();
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _setupInterceptors();
  }

  static ApiService get instance {
    _instance ??= ApiService._();
    return _instance!;
  }

  void _setupInterceptors() {
    // Intercepteur de requête pour ajouter le token d'authentification
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_authToken != null) {
          options.headers['Authorization'] = 'Bearer $_authToken';
        }
        _logger.d('📤 REQUEST: ${options.method} ${options.uri}');
        if (options.data != null) {
          _logger.d('📤 DATA: ${options.data}');
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        _logger.d('📥 RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
        handler.next(response);
      },
      onError: (error, handler) {
        _logger.e('❌ ERROR: ${error.message}');
        if (error.response != null) {
          _logger.e('❌ ERROR DATA: ${error.response?.data}');
        }
        handler.next(error);
      },
    ));
  }

  /// Définit le token d'authentification
  void setAuthToken(String? token) {
    _authToken = token;
  }

  /// Charge le token depuis SharedPreferences
  Future<void> loadAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _authToken = prefs.getString('auth_token');
      _logger.d('🔑 Token chargé: ${_authToken != null ? 'OK' : 'NULL'}');
    } catch (e) {
      _logger.e('❌ Erreur lors du chargement du token: $e');
    }
  }

  /// Sauvegarde le token dans SharedPreferences
  Future<void> saveAuthToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      _authToken = token;
      _logger.d('🔑 Token sauvegardé avec succès');
    } catch (e) {
      _logger.e('❌ Erreur lors de la sauvegarde du token: $e');
    }
  }

  /// Supprime le token
  Future<void> clearAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      _authToken = null;
      _logger.d('🔑 Token supprimé');
    } catch (e) {
      _logger.e('❌ Erreur lors de la suppression du token: $e');
    }
  }

  /// Méthode GET générique
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
      );
      
      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Méthode POST générique
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      
      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Méthode PUT générique
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      
      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Méthode PATCH générique
  Future<ApiResponse<T>> patch<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      
      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Méthode DELETE générique
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      
      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Upload de fichier
  Future<ApiResponse<T>> upload<T>(
    String endpoint,
    String filePath, {
    String fieldName = 'file',
    Map<String, dynamic>? additionalData,
    T Function(dynamic)? fromJson,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final formData = FormData();
      formData.files.add(MapEntry(
        fieldName,
        await MultipartFile.fromFile(filePath),
      ));

      if (additionalData != null) {
        additionalData.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      final response = await _dio.post(
        endpoint,
        data: formData,
        onSendProgress: onSendProgress,
      );

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Gestion des réponses
  ApiResponse<T> _handleResponse<T>(
    Response response,
    T Function(dynamic)? fromJson,
  ) {
    if (response.statusCode! >= 200 && response.statusCode! < 300) {
      final data = response.data;
      
      if (fromJson != null && data != null) {
        try {
          // Si c'est une réponse avec une structure {success: true, data: ...}
          if (data is Map<String, dynamic> && data.containsKey('data')) {
            return ApiResponse.success(data: fromJson(data['data']));
          }
          // Si c'est directement les données
          return ApiResponse.success(data: fromJson(data));
        } catch (e) {
          _logger.e('❌ Erreur de parsing JSON: $e');
          throw FormatException('Erreur lors de l\'analyse des données: $e');
        }
      }
      
      return ApiResponse.success(data: data as T);
    } else {
      throw ServerException(
        'Erreur serveur: ${response.statusCode}',
        response.statusCode!,
      );
    }
  }

  /// Gestion des erreurs
  Exception _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return NetworkException('Timeout de connexion');
        
        case DioExceptionType.connectionError:
          return NetworkException('Erreur de connexion réseau');
        
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode ?? 0;
          final message = _extractErrorMessage(error.response?.data) ?? 
                         'Erreur serveur: $statusCode';
          
          if (statusCode == 401) {
            // Token expiré ou invalide
            clearAuthToken();
            return AuthException('Session expirée');
          } else if (statusCode == 403) {
            return AuthException('Accès non autorisé');
          } else if (statusCode >= 400 && statusCode < 500) {
            return ClientException(message, statusCode);
          } else if (statusCode >= 500) {
            return ServerException(message, statusCode);
          }
          
          return ServerException(message, statusCode);
        
        case DioExceptionType.cancel:
          return NetworkException('Requête annulée');
        
        case DioExceptionType.unknown:
          // Vérification d'erreur réseau compatible Web
          final errorString = error.error.toString();
          if (errorString.contains('SocketException') || 
              errorString.contains('Network Error') ||
              errorString.contains('Connection failed')) {
            return NetworkException('Pas de connexion internet');
          }
          return NetworkException('Erreur inconnue: ${error.message}');
        
        default:
          return NetworkException('Erreur réseau: ${error.message}');
      }
    }
    
    return NetworkException('Erreur inattendue: $error');
  }

  /// Extrait le message d'erreur de la réponse
  String? _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['error'] ?? data['message'] ?? data['details']?.toString();
    } else if (data is String) {
      return data;
    }
    return null;
  }

  /// Test de connexion à l'API
  Future<bool> testConnection() async {
    try {
      final response = await _dio.get('/health');
      return response.statusCode == 200;
    } catch (e) {
      _logger.e('❌ Test de connexion échoué: $e');
      return false;
    }
  }

  /// Met à jour l'URL de base de l'API
  void updateBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
    _logger.d('🔄 URL de base mise à jour: $newBaseUrl');
  }
}
