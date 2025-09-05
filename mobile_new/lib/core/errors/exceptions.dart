// lib/core/errors/exceptions.dart

/// Exception de base pour les erreurs d'application
class AppException implements Exception {
  final String message;
  final StackTrace? stackTrace;

  AppException(this.message, [this.stackTrace]);

  @override
  String toString() => 'AppException: $message';
}

/// Exception pour les erreurs réseau
class NetworkException extends AppException {
  NetworkException(super.message, [super.stackTrace]);

  @override
  String toString() => 'NetworkException: $message';
}

/// Exception pour les erreurs serveur (500, 404, etc.)
class ServerException extends AppException {
  final int? statusCode;
  final dynamic responseData;

  ServerException(
    super.message, [
    this.statusCode,
    this.responseData, 
    super.stackTrace,
  ]);

  @override
  String toString() => statusCode != null 
    ? 'ServerException: $message (Status: $statusCode)'
    : 'ServerException: $message';
}

/// Exception pour les requêtes invalides (400)
class BadRequestException extends AppException {
  final dynamic validationErrors;

  BadRequestException(super.message, [this.validationErrors, super.stackTrace]);

  @override
  String toString() => 'BadRequestException: $message';
}

/// Exception pour les erreurs côté client (4xx)
class ClientException extends AppException {
  final int statusCode;
  final dynamic responseData;

  ClientException(
    super.message,
    this.statusCode, [
    this.responseData,
    super.stackTrace,
  ]);

  @override
  String toString() => 'ClientException: $message (Status: $statusCode)';
}

/// Exception pour les accès non autorisés (401)
class UnauthorizedException extends AppException {
  UnauthorizedException(super.message, [super.stackTrace]);

  @override
  String toString() => 'UnauthorizedException: $message';
}

/// Exception pour les accès interdits (403)
class ForbiddenException extends AppException {
  ForbiddenException(super.message, [super.stackTrace]);

  @override
  String toString() => 'ForbiddenException: $message';
}

/// Exception pour les ressources non trouvées (404)
class NotFoundException extends AppException {
  NotFoundException(super.message, [super.stackTrace]);

  @override
  String toString() => 'NotFoundException: $message';
}

/// Exception pour les conflits de données (409)
class ConflictException extends AppException {
  ConflictException(super.message, [super.stackTrace]);

  @override
  String toString() => 'ConflictException: $message';
}

/// Exception pour les timeouts
class TimeoutException extends AppException {
  TimeoutException(super.message, [super.stackTrace]);

  @override
  String toString() => 'TimeoutException: $message';
}

/// Exception pour les erreurs de cache
class CacheException extends AppException {
  CacheException(super.message, [super.stackTrace]);

  @override
  String toString() => 'CacheException: $message';
}

/// Exception pour les erreurs de validation de données
class ValidationException extends AppException {
  final dynamic errors;

  ValidationException(dynamic errorsOrMessage, [StackTrace? stackTrace])
      : errors = errorsOrMessage,
        super(
          errorsOrMessage is String 
            ? errorsOrMessage 
            : 'Validation failed',
          stackTrace
        );

  @override
  String toString() => 'ValidationException: ${errors is String ? errors : errors}';
}

/// Exception pour les erreurs de permissions
class PermissionException extends AppException {
  PermissionException(super.message, [super.stackTrace]);

  @override
  String toString() => 'PermissionException: $message';
}

/// Exception pour les erreurs de fichiers
class FileException extends AppException {
  FileException(super.message, [super.stackTrace]);

  @override
  String toString() => 'FileException: $message';
}

/// Exception pour les erreurs de stockage sécurisé
class SecureStorageException extends AppException {
  SecureStorageException(super.message, [super.stackTrace]);

  @override
  String toString() => 'SecureStorageException: $message';
}

/// Exception pour les erreurs d'authentification
class AuthException extends AppException {
  AuthException(super.message, [super.stackTrace]);

  @override
  String toString() => 'AuthException: $message';
}

/// Exception pour les requêtes annulées
class CancelException extends AppException {
  CancelException(super.message, [super.stackTrace]);

  @override
  String toString() => 'CancelException: $message';
}

/// Exception pour les erreurs inconnues
class UnknownException extends AppException {
  UnknownException(super.message, [super.stackTrace]);

  @override
  String toString() => 'UnknownException: $message';
}
