// lib/presentation/blocs/auth/auth_state.dart

part of 'auth_bloc.dart';

@immutable
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

// État initial
class AuthInitial extends AuthState {}

// État de chargement
class AuthLoading extends AuthState {}

// État authentifié
class Authenticated extends AuthState {
  final UserEntity user;

  const Authenticated(this.user);

  @override
  List<Object> get props => [user];
}

// État non authentifié
class Unauthenticated extends AuthState {}

// État d'erreur
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object> get props => [message];
}

// État de token expiré
class TokenExpired extends AuthState {
  final String message;

  const TokenExpired(this.message);

  @override
  List<Object> get props => [message];
}

// État de token rafraîchi
class TokenRefreshed extends AuthState {
  final String token;

  const TokenRefreshed(this.token);

  @override
  List<Object> get props => [token];
}

// État de profil mis à jour
class ProfileUpdated extends AuthState {
  final UserEntity user;

  const ProfileUpdated(this.user);

  @override
  List<Object> get props => [user];
}
