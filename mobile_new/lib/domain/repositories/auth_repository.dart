import 'package:dartz/dartz.dart';
import '../entities/auth_entity.dart';
import '../entities/user_entity.dart';
import '../../core/errors/failures.dart';

abstract class AuthRepository {
  /// Authentifie un utilisateur avec email et mot de passe
  Future<Either<Failure, AuthEntity>> login(String email, String password);

  /// Déconnecte l'utilisateur courant
  Future<Either<Failure, void>> logout();

  /// Récupère les informations de l'utilisateur connecté
  Future<Either<Failure, UserEntity>> getCurrentUser();

  /// Rafraîchit le token d'authentification
  Future<Either<Failure, String>> refreshToken();

  /// Vérifie si l'utilisateur est connecté
  Future<bool> isLoggedIn();

  /// Change le mot de passe de l'utilisateur
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Met à jour le profil utilisateur
  Future<Either<Failure, UserEntity>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? avatar,
  });

  /// Demande une réinitialisation de mot de passe
  Future<Either<Failure, void>> requestPasswordReset(String email);

  /// Réinitialise le mot de passe avec un token
  Future<Either<Failure, void>> resetPassword({
    required String token,
    required String newPassword,
  });
}
