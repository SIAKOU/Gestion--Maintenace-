// lib/presentation/blocs/auth/auth_event.dart

part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

// Événement de connexion
class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object> get props => [email, password];
}

// Événement de vérification du statut d'authentification
class CheckAuthStatus extends AuthEvent {}

// Événement de déconnexion
class LogoutRequested extends AuthEvent {}

// Événement de rafraîchissement du token
class RefreshTokenRequested extends AuthEvent {}

// Événement de mise à jour du profil utilisateur
class UpdateUserProfile extends AuthEvent {
  final String firstName;
  final String lastName;
  final String? phone;
  final String? avatarPath;

  const UpdateUserProfile({
    required this.firstName,
    required this.lastName,
    this.phone,
    this.avatarPath,
  });

  @override
  List<Object> get props => [firstName, lastName];
}
