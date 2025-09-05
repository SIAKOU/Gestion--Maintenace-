import 'package:dartz/dartz.dart';
import 'package:maintenance_pro/core/errors/failures.dart';
import 'package:maintenance_pro/domain/entities/auth_entity.dart';
import 'package:maintenance_pro/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase({required this.repository});

  Future<Either<Failure, AuthEntity>> call(
    String email,
    String password,
  ) async {
    // Validation des entrées
    if (email.isEmpty || password.isEmpty) {
      return const Left(ValidationFailure('Email et mot de passe sont requis'));
    }

    if (!_isValidEmail(email)) {
      return const Left(ValidationFailure('Format d\'email invalide'));
    }

    return await repository.login(email, password);
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
    );
    return emailRegex.hasMatch(email);
  }
}
