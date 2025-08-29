// lib/core/errors/failures.dart

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

/// Failure de base pour les erreurs de l'application
abstract class Failure extends Equatable {
  final String message;
  final StackTrace? stackTrace;

  const Failure(this.message, [this.stackTrace]);

  @override
  List<Object?> get props => [message, stackTrace];

  @override
  String toString() => 'Failure: $message';
}

/// Failure pour les erreurs réseau
class NetworkFailure extends Failure {
  const NetworkFailure(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'NetworkFailure: $message';
}

/// Failure pour les erreurs serveur
class ServerFailure extends Failure {
  final int statusCode;

  const ServerFailure(String message, this.statusCode, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  List<Object?> get props => [message, statusCode, stackTrace];

  @override
  String toString() => 'ServerFailure: $message (Status: $statusCode)';
}

/// Failure pour les erreurs de cache
class CacheFailure extends Failure {
  const CacheFailure(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'CacheFailure: $message';
}

/// Failure pour les erreurs de validation
class ValidationFailure extends Failure {
  final Map<String, List<String>> errors;

  const ValidationFailure(this.errors, [StackTrace? stackTrace])
      : super('Validation failed', stackTrace);

  @override
  List<Object?> get props => [errors, stackTrace];

  @override
  String toString() => 'ValidationFailure: $errors';
}

/// Failure pour les erreurs d'authentification
class AuthFailure extends Failure {
  const AuthFailure(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'AuthFailure: $message';
}

/// Failure pour les erreurs d'autorisation
class PermissionFailure extends Failure {
  const PermissionFailure(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'PermissionFailure: $message';
}

/// Failure pour les erreurs de fichiers
class FileFailure extends Failure {
  const FileFailure(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'FileFailure: $message';
}

/// Failure pour les erreurs inconnues
class UnknownFailure extends Failure {
  const UnknownFailure(String message, [StackTrace? stackTrace])
      : super(message, stackTrace);

  @override
  String toString() => 'UnknownFailure: $message';
}

/// Type de retour standard pour les use cases
typedef FutureEither<T> = Future<Either<Failure, T>>;

/// Type de retour standard pour les use cases sans valeur de retour
typedef FutureEitherVoid = Future<Either<Failure, void>>;

/// Extension pour faciliter la gestion des Either
extension EitherExtension<L, R> on Either<L, R> {
  /// Retourne la valeur droite si elle existe, sinon null
  R? get rightOrNull => fold((_) => null, (r) => r);

  /// Retourne la valeur gauche si elle existe, sinon null
  L? get leftOrNull => fold((l) => l, (_) => null);

  /// Exécute une fonction si c'est une Right
  void onRight(void Function(R) action) {
    fold((_) {}, action);
  }

  /// Exécute une fonction si c'est une Left
  void onLeft(void Function(L) action) {
    fold(action, (_) {});
  }
}
