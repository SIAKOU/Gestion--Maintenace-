// lib/presentation/blocs/user/user_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';
import 'package:maintenance_pro/presentation/blocs/user/user_event.dart';
import 'package:maintenance_pro/presentation/blocs/user/user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc() : super(const UserInitial()) {
    on<LoadUserProfile>(_onLoadUserProfile);
    on<LoadUsersList>(_onLoadUsersList);
    on<UpdateUserProfile>(_onUpdateUserProfile);
    on<UpdateUserStatus>(_onUpdateUserStatus);
    on<UpdateUserRole>(_onUpdateUserRole);
    on<CreateUser>(_onCreateUser);
    on<DeleteUser>(_onDeleteUser);
    on<ResetUserPassword>(_onResetUserPassword);
    on<UploadUserAvatar>(_onUploadUserAvatar);
    on<SearchUsers>(_onSearchUsers);
    on<FilterUsers>(_onFilterUsers);
    on<RefreshUsers>(_onRefreshUsers);
    on<ClearUserData>(_onClearUserData);
  }

  Future<void> _onLoadUserProfile(
    LoadUserProfile event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserLoading());
      
      // Simulation de chargement d'un profil utilisateur
      await Future.delayed(const Duration(seconds: 1));
      
      // Créer un utilisateur fictif pour la démo
      final user = UserEntity(
        id: event.userId,
        username: 'john.doe',
        email: 'john.doe@maintenancepro.com',
        firstName: 'John',
        lastName: 'Doe',
        role: 'technician',
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
        updatedAt: DateTime.now(),
        phone: '+33 1 23 45 67 89',
        avatarUrl: null,
        department: 'Maintenance Électrique',
        permissions: const ['maintenance', 'reports'],
      );
      
      emit(UserProfileLoaded(user));
    } catch (e) {
      emit(UserError('Erreur lors du chargement du profil: ${e.toString()}'));
    }
  }

  Future<void> _onLoadUsersList(
    LoadUsersList event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserLoading());
      
      await Future.delayed(const Duration(milliseconds: 800));
      
      // Liste d'utilisateurs fictifs pour la démo
      final users = [
        UserEntity(
          id: '1',
          username: 'admin',
          email: 'admin@maintenancepro.com',
          firstName: 'Admin',
          lastName: 'System',
          role: 'admin',
          isActive: true,
          createdAt: DateTime.now().subtract(const Duration(days: 365)),
          updatedAt: DateTime.now(),
          department: 'Administration',
        ),
        UserEntity(
          id: '2',
          username: 'john.doe',
          email: 'john.doe@maintenancepro.com',
          firstName: 'John',
          lastName: 'Doe',
          role: 'technician',
          isActive: true,
          createdAt: DateTime.now().subtract(const Duration(days: 90)),
          updatedAt: DateTime.now(),
          phone: '+33 1 23 45 67 89',
          department: 'Maintenance Électrique',
        ),
        UserEntity(
          id: '3',
          username: 'jane.smith',
          email: 'jane.smith@maintenancepro.com',
          firstName: 'Jane',
          lastName: 'Smith',
          role: 'administration',
          isActive: true,
          createdAt: DateTime.now().subtract(const Duration(days: 60)),
          updatedAt: DateTime.now(),
          phone: '+33 1 98 76 54 32',
          department: 'Ressources Humaines',
        ),
      ];
      
      emit(UsersListLoaded(
        users: users,
        totalCount: users.length,
        currentPage: event.page,
        hasReachedMax: true,
      ));
    } catch (e) {
      emit(UserError('Erreur lors du chargement des utilisateurs: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateUserProfile(
    UpdateUserProfile event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserUpdating());
      
      await Future.delayed(const Duration(milliseconds: 1000));
      
      // Simuler la mise à jour
      emit(UserUpdated(event.user));
      emit(const UserOperationSuccess('Profil mis à jour avec succès'));
    } catch (e) {
      emit(UserError('Erreur lors de la mise à jour: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateUserStatus(
    UpdateUserStatus event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserUpdating());
      
      await Future.delayed(const Duration(milliseconds: 500));
      
      final message = event.isActive 
          ? 'Utilisateur activé avec succès'
          : 'Utilisateur désactivé avec succès';
          
      emit(UserOperationSuccess(message));
    } catch (e) {
      emit(UserError('Erreur lors du changement de statut: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateUserRole(
    UpdateUserRole event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserUpdating());
      
      await Future.delayed(const Duration(milliseconds: 500));
      
      emit(const UserOperationSuccess('Rôle mis à jour avec succès'));
    } catch (e) {
      emit(UserError('Erreur lors de la mise à jour du rôle: ${e.toString()}'));
    }
  }

  Future<void> _onCreateUser(
    CreateUser event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserCreating());
      
      await Future.delayed(const Duration(seconds: 1));
      
      emit(UserCreated(event.user));
      emit(const UserOperationSuccess('Utilisateur créé avec succès'));
    } catch (e) {
      emit(UserError('Erreur lors de la création: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteUser(
    DeleteUser event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserDeleting());
      
      await Future.delayed(const Duration(milliseconds: 800));
      
      emit(UserDeleted(event.userId));
      emit(const UserOperationSuccess('Utilisateur supprimé avec succès'));
    } catch (e) {
      emit(UserError('Erreur lors de la suppression: ${e.toString()}'));
    }
  }

  Future<void> _onResetUserPassword(
    ResetUserPassword event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserPasswordResetting());
      
      await Future.delayed(const Duration(milliseconds: 1000));
      
      const tempPassword = 'TempPass123!';
      emit(UserPasswordReset(event.userId, tempPassword));
      emit(const UserOperationSuccess('Mot de passe réinitialisé. Un email a été envoyé à l\'utilisateur.'));
    } catch (e) {
      emit(UserError('Erreur lors de la réinitialisation: ${e.toString()}'));
    }
  }

  Future<void> _onUploadUserAvatar(
    UploadUserAvatar event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserAvatarUploading());
      
      await Future.delayed(const Duration(seconds: 2));
      
      // Simuler l'upload et récupérer l'URL
      const avatarUrl = 'https://example.com/avatars/user_avatar.jpg';
      
      emit(UserAvatarUploaded(event.userId, avatarUrl));
      emit(const UserOperationSuccess('Photo de profil mise à jour'));
    } catch (e) {
      emit(UserError('Erreur lors de l\'upload: ${e.toString()}'));
    }
  }

  Future<void> _onSearchUsers(
    SearchUsers event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserLoading());
      
      await Future.delayed(const Duration(milliseconds: 300));
      
      // Simuler une recherche
      final users = <UserEntity>[
        if (event.query.toLowerCase().contains('john'))
          UserEntity(
            id: '2',
            username: 'john.doe',
            email: 'john.doe@maintenancepro.com',
            firstName: 'John',
            lastName: 'Doe',
            role: 'technician',
            isActive: true,
            createdAt: DateTime.now().subtract(const Duration(days: 90)),
            updatedAt: DateTime.now(),
          ),
      ];
      
      emit(UserSearchResults(users: users, query: event.query));
    } catch (e) {
      emit(UserError('Erreur lors de la recherche: ${e.toString()}'));
    }
  }

  Future<void> _onFilterUsers(
    FilterUsers event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(const UserLoading());
      
      await Future.delayed(const Duration(milliseconds: 400));
      
      // Simuler un filtrage
      final users = <UserEntity>[];
      
      emit(UsersFiltered(
        users: users,
        role: event.role,
        isActive: event.isActive,
        department: event.department,
      ));
    } catch (e) {
      emit(UserError('Erreur lors du filtrage: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshUsers(
    RefreshUsers event,
    Emitter<UserState> emit,
  ) async {
    add(const LoadUsersList());
  }

  Future<void> _onClearUserData(
    ClearUserData event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserDataCleared());
    emit(const UserInitial());
  }
}
