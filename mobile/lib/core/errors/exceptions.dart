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
  NetworkException(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'NetworkException: $message';
}

/// Exception pour les erreurs serveur (500, 404, etc.)
class ServerException extends AppException {
  final int statusCode;
  final dynamic responseData;

  ServerException(
    String message,
    this.statusCode,
    this.responseData, [
    StackTrace? stackTrace,
  ]) : super(message, stackTrace);

  @override
  String toString() => 'ServerException: $message (Status: $statusCode)';
}

/// Exception pour les requêtes invalides (400)
class BadRequestException extends AppException {
  final dynamic validationErrors;

  BadRequestException(String message, [this.validationErrors, StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'BadRequestException: $message';
}

/// Exception pour les accès non autorisés (401)
class UnauthorizedException extends AppException {
  UnauthorizedException(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'UnauthorizedException: $message';
}

/// Exception pour les accès interdits (403)
class ForbiddenException extends AppException {
  ForbiddenException(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'ForbiddenException: $message';
}

/// Exception pour les ressources non trouvées (404)
class NotFoundException extends AppException {
  NotFoundException(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'NotFoundException: $message';
}

/// Exception pour les conflits de données (409)
class ConflictException extends AppException {
  ConflictException(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'ConflictException: $message';
}

/// Exception pour les timeouts
class TimeoutException extends AppException {
  TimeoutException(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'TimeoutException: $message';
}

/// Exception pour les erreurs de cache
class CacheException extends AppException {
  CacheException(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'CacheException: $message';
}

/// Exception pour les erreurs de validation de données
class ValidationException extends AppException {
  final Map<String, List<String>> errors;

  ValidationException(this.errors, [StackTrace? stackTrace])
      : super('Validation failed', stackTrace);

  @override
  String toString() => 'ValidationException: $errors';
}

/// Exception pour les erreurs de permissions
class PermissionException extends AppException {
  PermissionException(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'PermissionException: $message';
}

/// Exception pour les erreurs de fichiers
class FileException extends AppException {
  FileException(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'FileException: $message';
}
