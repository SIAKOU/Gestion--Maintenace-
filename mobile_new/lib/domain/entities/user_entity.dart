import 'package:equatable/equatable.dart';

/// Entité représentant un utilisateur dans le domaine de l'application
class UserEntity extends Equatable {
  final String id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String role; // 'admin', 'technician', 'administration'
  final bool isActive;
  final String? phone;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? department;
  final List<String>? permissions;
  final DateTime? lastLogin;

  const UserEntity({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.phone,
    this.avatarUrl,
    this.department,
    this.permissions,
    this.lastLogin,
  });

  /// Nom complet de l'utilisateur
  String get fullName => '$firstName $lastName';

  /// Nom d'affichage pour compatibilité avec settings_page.dart
  String get name => fullName;

  /// URL de l'image de profil pour compatibilité avec settings_page.dart
  String? get profileImage => avatarUrl;

  /// Vérifie si l'utilisateur est un administrateur
  bool get isAdmin => role == 'admin';

  /// Vérifie si l'utilisateur est un technicien
  bool get isTechnician => role == 'technician';

  /// Vérifie si l'utilisateur est de l'administration
  bool get isAdministration => role == 'administration';
  
  /// Vérifie si l'utilisateur est un superviseur (alias pour administration)
  bool get isSupervisor => role == 'administration';

  /// Vérifie si l'utilisateur a une permission spécifique
  bool hasPermission(String permission) {
    return permissions?.contains(permission) ?? false;
  }

  /// Crée une copie de l'entité avec des modifications
  UserEntity copyWith({
    String? id,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? role,
    bool? isActive,
    String? phone,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? department,
    List<String>? permissions,
    DateTime? lastLogin,
  }) {
    return UserEntity(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      department: department ?? this.department,
      permissions: permissions ?? this.permissions,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        email,
        firstName,
        lastName,
        role,
        isActive,
        phone,
        avatarUrl,
        createdAt,
        updatedAt,
        department,
        permissions,
        lastLogin,
      ];

  /// Convertit l'entité en Map JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      'isActive': isActive,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'department': department,
      'permissions': permissions,
      'lastLogin': lastLogin?.toIso8601String(),
    };
  }

  /// Crée une entité depuis une Map JSON
  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['id'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      role: json['role'] as String,
      isActive: json['isActive'] as bool,
      phone: json['phone'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      department: json['department'] as String?,
      permissions: (json['permissions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      lastLogin: json['lastLogin'] != null 
          ? DateTime.parse(json['lastLogin'] as String) 
          : null,
    );
  }

  @override
  String toString() {
    return 'UserEntity{id: $id, username: $username, email: $email, fullName: $fullName, role: $role, isActive: $isActive}';
  }
}
