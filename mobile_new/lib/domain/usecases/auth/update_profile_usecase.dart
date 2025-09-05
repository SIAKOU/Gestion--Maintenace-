import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';
import 'package:maintenance_pro/domain/repositories/auth_repository.dart';

/// Use case pour mettre à jour le profil utilisateur
class UpdateProfileUseCase {
  final AuthRepository repository;

  UpdateProfileUseCase({required this.repository});

  /// Met à jour le profil de l'utilisateur connecté
  Future<Either<Failure, UserEntity>> call({
    String? firstName,
    String? lastName,
    String? phone,
    String? avatar,
  }) async {
    // Validation du téléphone si fourni
    if (phone != null && phone.isNotEmpty && !_isValidPhone(phone)) {
      return const Left(ValidationFailure('Format de téléphone invalide'));
    }

    try {
      return await repository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        avatar: avatar,
      );
    } catch (e, stackTrace) {
      return Left(UnknownFailure('Erreur lors de la mise à jour du profil: ${e.toString()}', stackTrace));
    }
  }

  bool _isValidPhone(String phone) {
    // Format français basique
    return RegExp(r'^(?:\+33|0)[1-9](?:[0-9]{8})$').hasMatch(phone.replaceAll(' ', ''));
  }
}
