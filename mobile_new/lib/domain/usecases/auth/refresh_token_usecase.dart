import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/repositories/auth_repository.dart';

/// Use case pour rafraîchir le token d'authentification
class RefreshTokenUseCase {
  final AuthRepository repository;

  RefreshTokenUseCase({required this.repository});

  /// Rafraîchit le token d'authentification
  Future<Either<Failure, String>> call() async {
    try {
      return await repository.refreshToken();
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors du rafraîchissement du token: ${e.toString()}', stackTrace));
    }
  }
}
