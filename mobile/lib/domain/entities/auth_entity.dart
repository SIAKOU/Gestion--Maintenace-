import 'package:equatable/equatable.dart';

class AuthEntity extends Equatable {
  final String token;
  final UserEntity user;

  const AuthEntity({
    required this.token,
    required this.user,
  });

  @override
  List<Object?> get props => [token, user];
}

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String? phone;
  final String? avatar;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final bool isActive;
  final String? loginIp;

  const UserEntity({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.phone,
    this.avatar,
    required this.createdAt,
    this.lastLogin,
    required this.isActive,
    this.loginIp,
  });

  String get fullName => '$firstName $lastName';

  bool get isAdmin => role == 'admin';
  bool get isTechnician => role == 'technician';
  bool get isAdministration => role == 'administration';

  @override
  List<Object?> get props => [
        id,
        email,
        firstName,
        lastName,
        role,
        phone,
        avatar,
        createdAt,
        lastLogin,
        isActive,
        loginIp,
      ];

  UserEntity copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? role,
    String? phone,
    String? avatar,
    DateTime? createdAt,
    DateTime? lastLogin,
    bool? isActive,
    String? loginIp,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
      loginIp: loginIp ?? this.loginIp,
    );
  }
}
