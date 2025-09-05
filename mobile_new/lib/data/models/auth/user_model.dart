import 'package:json_annotation/json_annotation.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String? phone;
  final bool isActive;
  final DateTime? lastLogin;
  final String? avatar;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    this.phone,
    required this.isActive,
    this.lastLogin,
    this.avatar,
  });

  String get fullName => '$firstName $lastName';

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserEntity toEntity() {
    // Derive a basic username from email if not provided in the model
    final derivedUsername = email.contains('@') ? email.split('@').first : email;
    final now = DateTime.now();
    return UserEntity(
      id: id.toString(),
      username: derivedUsername,
      email: email,
      firstName: firstName,
      lastName: lastName,
      role: role,
      isActive: isActive,
      createdAt: now,
      updatedAt: now,
      phone: phone,
      avatarUrl: avatar,
      department: null,
      permissions: null,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $fullName, email: $email, role: $role)';
  }
}
