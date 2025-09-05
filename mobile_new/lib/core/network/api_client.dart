import 'dart:io';
import 'package:dio/dio.dart';
import 'package:maintenance_pro/core/errors/exceptions.dart';
import 'package:maintenance_pro/core/network/api_response.dart';
import 'package:maintenance_pro/core/network/dio_interceptor.dart';
import 'package:maintenance_pro/core/network/network_info.dart';
import 'package:maintenance_pro/data/datasources/local/secure_storage.dart';

/// Client API personnalisé pour gérer toutes les requêtes HTTP
class ApiClient {
  final Dio _dio;
  final SecureStorage _secureStorage;
  final NetworkInfo _networkInfo;

  ApiClient({
    required Dio dio,
    required SecureStorage secureStorage,
    required NetworkInfo networkInfo,
  })  : _dio = dio,
        _secureStorage = secureStorage,
        _networkInfo = networkInfo {
    _configureDio();
  }

  /// Configuration de base de Dio
  void _configureDio() {
    _dio.options.baseUrl = 'http://localhost:5000/api';
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.options.sendTimeout = const Duration(seconds: 30);
    
    // Ajout des intercepteurs
    _dio.interceptors.add(DioInterceptor(secureStorage: _secureStorage));
    _dio.interceptors.add(LogInterceptor(
      request: true,
      responseBody: true,
      error: true,
      requestHeader: true,
      requestBody: true,
    ));
  }

  /// Méthode GET générique
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
    Map<String, dynamic>? headers,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('Aucune connexion internet disponible');
    }

    try {
      final options = Options(headers: headers);
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      
      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Méthode POST générique
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    T Function(dynamic)? fromJson,
    Map<String, dynamic>? headers,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('Aucune connexion internet disponible');
    }

    try {
      final options = Options(headers: headers);
      final response = await _dio.post(
        path,
        data: data,
        options: options,
      );
      
      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Méthode PUT générique
  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    T Function(dynamic)? fromJson,
    Map<String, dynamic>? headers,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('Aucune connexion internet disponible');
    }

    try {
      final options = Options(headers: headers);
      final response = await _dio.put(
        path,
        data: data,
        options: options,
      );
      
      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Méthode PATCH générique
  Future<ApiResponse<T>> patch<T>(
    String path, {
    dynamic data,
    T Function(dynamic)? fromJson,
    Map<String, dynamic>? headers,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('Aucune connexion internet disponible');
    }

    try {
      final options = Options(headers: headers);
      final response = await _dio.patch(
        path,
        data: data,
        options: options,
      );
      
      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Méthode DELETE générique
  Future<ApiResponse<T>> delete<T>(
    String path, {
    T Function(dynamic)? fromJson,
    Map<String, dynamic>? headers,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('Aucune connexion internet disponible');
    }

    try {
      final options = Options(headers: headers);
      final response = await _dio.delete(
        path,
        options: options,
      );
      
      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Méthode pour uploader des fichiers
  Future<ApiResponse<T>> uploadFile<T>(
    String path,
    String filePath, {
    T Function(dynamic)? fromJson,
    String fieldName = 'file',
    Map<String, dynamic>? formData,
    Map<String, dynamic>? headers,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('Aucune connexion internet disponible');
    }

    try {
      // Créer FormData
      final formDataToSend = FormData();
      
      // Ajouter le fichier
      formDataToSend.files.add(MapEntry(
        fieldName,
        await MultipartFile.fromFile(filePath),
      ));
      
      // Ajouter les autres champs de formulaire
      if (formData != null) {
        formData.forEach((key, value) {
          formDataToSend.fields.add(MapEntry(key, value.toString()));
        });
      }

      final options = Options(
        headers: headers,
        contentType: 'multipart/form-data',
      );

      final response = await _dio.post(
        path,
        data: formDataToSend,
        options: options,
      );

      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Méthode pour uploader plusieurs fichiers
  Future<ApiResponse<T>> uploadMultipleFiles<T>(
    String path,
    List<String> filePaths, {
    T Function(dynamic)? fromJson,
    String fieldName = 'files',
    Map<String, dynamic>? formData,
    Map<String, dynamic>? headers,
  }) async {
    if (!await _networkInfo.isConnected) {
      throw NetworkException('Aucune connexion internet disponible');
    }

    try {
      final formDataToSend = FormData();
      
      // Ajouter tous les fichiers
      for (var filePath in filePaths) {
        formDataToSend.files.add(MapEntry(
          fieldName,
          await MultipartFile.fromFile(filePath),
        ));
      }
      
      // Ajouter les autres champs de formulaire
      if (formData != null) {
        formData.forEach((key, value) {
          formDataToSend.fields.add(MapEntry(key, value.toString()));
        });
      }

      final options = Options(
        headers: headers,
        contentType: 'multipart/form-data',
      );

      final response = await _dio.post(
        path,
        data: formDataToSend,
        options: options,
      );

      return ApiResponse<T>.fromJson(response.data, fromJson);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Gestion des erreurs Dio
  dynamic _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw NetworkException('Délai de connexion dépassé');
      case DioExceptionType.badResponse:
        return _handleBadResponse(e);
      case DioExceptionType.cancel:
        throw NetworkException('Requête annulée');
      case DioExceptionType.unknown:
        if (e.error is SocketException) {
          throw NetworkException('Erreur de connexion réseau');
        }
        throw NetworkException('Erreur réseau inconnue');
      case DioExceptionType.badCertificate:
        throw NetworkException('Certificat invalide');
      case DioExceptionType.connectionError:
        throw NetworkException('Erreur de connexion');
    }
  }

  /// Gestion des réponses d'erreur HTTP
  dynamic _handleBadResponse(DioException e) {
    final statusCode = e.response?.statusCode;
    final responseData = e.response?.data;
    final message = responseData is Map 
        ? responseData['message'] ?? 'Erreur inconnue'
        : 'Erreur inconnue';

    switch (statusCode) {
      case 400:
        throw BadRequestException(message);
      case 401:
        throw UnauthorizedException('Session expirée. Veuillez vous reconnecter.');
      case 403:
        throw ForbiddenException('Accès refusé');
      case 404:
        throw NotFoundException('Ressource non trouvée');
      case 409:
        throw ConflictException('Conflit de données');
      case 422:
        // ValidationException prend un Map<String, List<String>> en premier paramètre
        throw ValidationException(responseData is Map ? Map<String, List<String>>.from(responseData.map((key, value) => MapEntry(key, [value.toString()]))) : <String, List<String>>{});
      case 500:
        throw ServerException('Erreur interne du serveur', 500, responseData);
      case 502:
        throw ServerException('Mauvaise passerelle', 502, responseData);
      case 503:
        throw ServerException('Service indisponible', 503, responseData);
      default:
        throw NetworkException('Erreur HTTP: $statusCode - $message');
    }
  }

  /// Mettre à jour l'URL de base dynamiquement
  void updateBaseUrl(String baseUrl) {
    _dio.options.baseUrl = baseUrl;
  }

  /// Ajouter un intercepteur personnalisé
  void addInterceptor(Interceptor interceptor) {
    _dio.interceptors.add(interceptor);
  }

  /// Supprimer tous les intercepteurs
  void clearInterceptors() {
    _dio.interceptors.clear();
  }
}
