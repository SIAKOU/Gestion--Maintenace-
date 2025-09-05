// lib/domain/entities/auth_result_entity.dart

import 'package:equatable/equatable.dart';
import 'user_entity.dart';

/// Entité représentant le résultat d'une authentification
class AuthResult extends Equatable {
  final UserEntity user;
  final String token;
  final DateTime expiresAt;
  final String? refreshToken;

  const AuthResult({
    required this.user,
    required this.token,
    required this.expiresAt,
    this.refreshToken,
  });

  /// Vérifie si le token est expiré
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Vérifie si le token expire bientôt (dans les 5 minutes)
  bool get isExpiringSoon {
    final now = DateTime.now();
    final fiveMinutesFromNow = now.add(const Duration(minutes: 5));
    return expiresAt.isBefore(fiveMinutesFromNow);
  }

  /// Temps restant avant expiration
  Duration get timeUntilExpiry {
    final now = DateTime.now();
    return expiresAt.difference(now);
  }

  /// Crée une copie avec des modifications
  AuthResult copyWith({
    UserEntity? user,
    String? token,
    DateTime? expiresAt,
    String? refreshToken,
  }) {
    return AuthResult(
      user: user ?? this.user,
      token: token ?? this.token,
      expiresAt: expiresAt ?? this.expiresAt,
      refreshToken: refreshToken ?? this.refreshToken,
    );
  }

  @override
  List<Object?> get props => [user, token, expiresAt, refreshToken];

  @override
  String toString() {
    return 'AuthResult{user: ${user.fullName}, tokenLength: ${token.length}, expiresAt: $expiresAt, hasRefreshToken: ${refreshToken != null}}';
  }
}
