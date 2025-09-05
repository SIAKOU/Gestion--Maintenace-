// lib/presentation/blocs/user/user_state.dart
import 'package:equatable/equatable.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';

abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {
  const UserInitial();
}

class UserLoading extends UserState {
  const UserLoading();
}

class UserProfileLoaded extends UserState {
  final UserEntity user;

  const UserProfileLoaded(this.user);

  @override
  List<Object?> get props => [user];
}

class UsersListLoaded extends UserState {
  final List<UserEntity> users;
  final int totalCount;
  final int currentPage;
  final bool hasReachedMax;

  const UsersListLoaded({
    required this.users,
    required this.totalCount,
    required this.currentPage,
    this.hasReachedMax = false,
  });

  @override
  List<Object?> get props => [users, totalCount, currentPage, hasReachedMax];

  UsersListLoaded copyWith({
    List<UserEntity>? users,
    int? totalCount,
    int? currentPage,
    bool? hasReachedMax,
  }) {
    return UsersListLoaded(
      users: users ?? this.users,
      totalCount: totalCount ?? this.totalCount,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

class UserOperationSuccess extends UserState {
  final String message;

  const UserOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class UserError extends UserState {
  final String message;

  const UserError(this.message);

  @override
  List<Object?> get props => [message];
}

class UserUpdating extends UserState {
  const UserUpdating();
}

class UserUpdated extends UserState {
  final UserEntity user;

  const UserUpdated(this.user);

  @override
  List<Object?> get props => [user];
}

class UserDeleting extends UserState {
  const UserDeleting();
}

class UserDeleted extends UserState {
  final String userId;

  const UserDeleted(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UserCreating extends UserState {
  const UserCreating();
}

class UserCreated extends UserState {
  final UserEntity user;

  const UserCreated(this.user);

  @override
  List<Object?> get props => [user];
}

class UserSearchResults extends UserState {
  final List<UserEntity> users;
  final String query;

  const UserSearchResults({
    required this.users,
    required this.query,
  });

  @override
  List<Object?> get props => [users, query];
}

class UserAvatarUploading extends UserState {
  const UserAvatarUploading();
}

class UserAvatarUploaded extends UserState {
  final String userId;
  final String avatarUrl;

  const UserAvatarUploaded(this.userId, this.avatarUrl);

  @override
  List<Object?> get props => [userId, avatarUrl];
}

class UserPasswordResetting extends UserState {
  const UserPasswordResetting();
}

class UserPasswordReset extends UserState {
  final String userId;
  final String temporaryPassword;

  const UserPasswordReset(this.userId, this.temporaryPassword);

  @override
  List<Object?> get props => [userId, temporaryPassword];
}

class UsersFiltered extends UserState {
  final List<UserEntity> users;
  final String? role;
  final bool? isActive;
  final String? department;

  const UsersFiltered({
    required this.users,
    this.role,
    this.isActive,
    this.department,
  });

  @override
  List<Object?> get props => [users, role, isActive, department];
}

class UserDataCleared extends UserState {
  const UserDataCleared();
}
