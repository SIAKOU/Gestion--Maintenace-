// lib/domain/usecases/auth/auth_params.dart

import '../../../core/usecases/usecase.dart';

/// Paramètres pour la connexion
class LoginParams extends Params {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginParams({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });

  @override
  List<Object?> get props => [email, password, rememberMe];
}

/// Paramètres pour la mise à jour du profil
class UpdateProfileParams extends Params {
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? avatar;
  final Map<String, dynamic>? settings;

  const UpdateProfileParams({
    this.firstName,
    this.lastName,
    this.phone,
    this.avatar,
    this.settings,
  });

  @override
  List<Object?> get props => [firstName, lastName, phone, avatar, settings];
}

/// Paramètres pour la réinitialisation du mot de passe
class RequestPasswordResetParams extends Params {
  final String email;

  const RequestPasswordResetParams({
    required this.email,
  });

  @override
  List<Object?> get props => [email];
}

/// Paramètres pour le changement de mot de passe
class ChangePasswordParams extends Params {
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  const ChangePasswordParams({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  @override
  List<Object?> get props => [currentPassword, newPassword, confirmPassword];
}
