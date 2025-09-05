// lib/presentation/blocs/user/user_event.dart
import 'package:equatable/equatable.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserProfile extends UserEvent {
  final String userId;

  const LoadUserProfile(this.userId);

  @override
  List<Object?> get props => [userId];
}

class LoadUsersList extends UserEvent {
  final int page;
  final int limit;
  final String? searchQuery;
  final String? role;
  final bool? isActive;

  const LoadUsersList({
    this.page = 1,
    this.limit = 20,
    this.searchQuery,
    this.role,
    this.isActive,
  });

  @override
  List<Object?> get props => [page, limit, searchQuery, role, isActive];
}

class UpdateUserProfile extends UserEvent {
  final UserEntity user;

  const UpdateUserProfile(this.user);

  @override
  List<Object?> get props => [user];
}

class UpdateUserStatus extends UserEvent {
  final String userId;
  final bool isActive;

  const UpdateUserStatus(this.userId, this.isActive);

  @override
  List<Object?> get props => [userId, isActive];
}

class UpdateUserRole extends UserEvent {
  final String userId;
  final String role;

  const UpdateUserRole(this.userId, this.role);

  @override
  List<Object?> get props => [userId, role];
}

class CreateUser extends UserEvent {
  final UserEntity user;
  final String password;

  const CreateUser(this.user, this.password);

  @override
  List<Object?> get props => [user, password];
}

class DeleteUser extends UserEvent {
  final String userId;

  const DeleteUser(this.userId);

  @override
  List<Object?> get props => [userId];
}

class ResetUserPassword extends UserEvent {
  final String userId;

  const ResetUserPassword(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UploadUserAvatar extends UserEvent {
  final String userId;
  final String imagePath;

  const UploadUserAvatar(this.userId, this.imagePath);

  @override
  List<Object?> get props => [userId, imagePath];
}

class SearchUsers extends UserEvent {
  final String query;

  const SearchUsers(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterUsers extends UserEvent {
  final String? role;
  final bool? isActive;
  final String? department;

  const FilterUsers({
    this.role,
    this.isActive,
    this.department,
  });

  @override
  List<Object?> get props => [role, isActive, department];
}

class RefreshUsers extends UserEvent {
  const RefreshUsers();
}

class ClearUserData extends UserEvent {
  const ClearUserData();
}
