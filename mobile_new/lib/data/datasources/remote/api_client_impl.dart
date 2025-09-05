import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import 'api_client.dart';
import '../../../core/errors/exceptions.dart';

class ApiClientImpl implements ApiClient {
  final Dio dio;
  final Logger logger;
  final FlutterSecureStorage secureStorage;

  static const String baseUrl = 'http://localhost:8000/api';

  ApiClientImpl({
    required this.dio,
    required this.logger,
    required this.secureStorage,
  }) {
    _configureDio();
  }

  void _configureDio() {
    dio.options.baseUrl = baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 30);
    dio.options.receiveTimeout = const Duration(seconds: 30);
    dio.options.headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  @override
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      logger.d('GET Request: $path');
      final response = await dio.get(path, queryParameters: queryParameters);
      logger.d('GET Response: ${response.statusCode} - ${response.data}');
      return response;
    } on DioException catch (e) {
      logger.e('GET Error: ${e.message}');
      throw _handleDioError(e);
    }
  }

  @override
  Future<Response> post(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      logger.d('POST Request: $path - Data: $data');
      final response = await dio.post(path, data: data, queryParameters: queryParameters);
      logger.d('POST Response: ${response.statusCode} - ${response.data}');
      return response;
    } on DioException catch (e) {
      logger.e('POST Error: ${e.message}');
      throw _handleDioError(e);
    }
  }

  @override
  Future<Response> put(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      logger.d('PUT Request: $path - Data: $data');
      final response = await dio.put(path, data: data, queryParameters: queryParameters);
      logger.d('PUT Response: ${response.statusCode} - ${response.data}');
      return response;
    } on DioException catch (e) {
      logger.e('PUT Error: ${e.message}');
      throw _handleDioError(e);
    }
  }

  @override
  Future<Response> delete(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      logger.d('DELETE Request: $path');
      final response = await dio.delete(path, queryParameters: queryParameters);
      logger.d('DELETE Response: ${response.statusCode} - ${response.data}');
      return response;
    } on DioException catch (e) {
      logger.e('DELETE Error: ${e.message}');
      throw _handleDioError(e);
    }
  }

  @override
  Future<Response> patch(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      logger.d('PATCH Request: $path - Data: $data');
      final response = await dio.patch(path, data: data, queryParameters: queryParameters);
      logger.d('PATCH Response: ${response.statusCode} - ${response.data}');
      return response;
    } on DioException catch (e) {
      logger.e('PATCH Error: ${e.message}');
      throw _handleDioError(e);
    }
  }

  @override
  Future<Response> upload(String path, FormData formData) async {
    try {
      logger.d('UPLOAD Request: $path');
      final response = await dio.post(path, data: formData);
      logger.d('UPLOAD Response: ${response.statusCode} - ${response.data}');
      return response;
    } on DioException catch (e) {
      logger.e('UPLOAD Error: ${e.message}');
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ServerException('Connection timeout: ${e.message}');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? e.message;
        
        switch (statusCode) {
          case 400:
            return ValidationException(message);
          case 401:
            return AuthException('Unauthorized: $message');
          case 403:
            return AuthException('Forbidden: $message');
          case 404:
            return NotFoundException('Not found: $message');
          case 422:
            return ValidationException(message);
          case 500:
            return ServerException('Internal server error: $message');
          default:
            return ServerException('Server error ($statusCode): $message');
        }
      case DioExceptionType.cancel:
        return CancelException('Request cancelled');
      case DioExceptionType.unknown:
        if (e.message?.contains('SocketException') == true) {
          return NetworkException('No internet connection');
        }
        return ServerException('Unknown error: ${e.message}');
      default:
        return ServerException('Unexpected error: ${e.message}');
    }
  }
}
