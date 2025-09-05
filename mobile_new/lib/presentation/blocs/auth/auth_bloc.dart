// lib/presentation/blocs/auth/auth_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:maintenance_pro/domain/entities/auth_entity.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';
import 'package:maintenance_pro/domain/usecases/auth/login_usecase.dart';
import 'package:maintenance_pro/domain/usecases/auth/logout_usecase.dart';
import 'package:maintenance_pro/domain/usecases/auth/get_current_user_usecase.dart';
import 'package:maintenance_pro/domain/usecases/auth/update_profile_usecase.dart';
import 'package:maintenance_pro/domain/usecases/auth/refresh_token_usecase.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase? loginUseCase;
  final GetCurrentUserUseCase? getCurrentUserUseCase;
  final LogoutUseCase? logoutUseCase;
  final UpdateProfileUseCase? updateProfileUseCase;
  final RefreshTokenUseCase? refreshTokenUseCase;

  // Constructeur avec dépendances complètes
  AuthBloc({
    this.loginUseCase,
    this.getCurrentUserUseCase,
    this.logoutUseCase,
    this.updateProfileUseCase,
    this.refreshTokenUseCase,
  }) : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LogoutRequested>(_onLogoutRequested);
    on<RefreshTokenRequested>(_onRefreshTokenRequested);
    on<UpdateUserProfile>(_onUpdateUserProfile);
  }
  
  // Constructeur par défaut pour les cas simples
  AuthBloc.simple() : this();
  
  // Constructeur factory pour les tests et mocks
  factory AuthBloc.mock() {
    return AuthBloc();
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    if (loginUseCase == null) {
      emit(AuthError('Service d\'authentification non disponible'));
      return;
    }
    
    final result = await loginUseCase!(
      event.email,
      event.password,
    );
    
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (authEntity) => emit(Authenticated(_mapAuthEntityToUser(authEntity))),
    );
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    if (getCurrentUserUseCase == null) {
      emit(Unauthenticated());
      return;
    }
    
    final result = await getCurrentUserUseCase!();
    
    result.fold(
      (failure) => emit(Unauthenticated()),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    if (logoutUseCase == null) {
      emit(Unauthenticated());
      return;
    }
    
    final result = await logoutUseCase!();
    
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(Unauthenticated()),
    );
  }

  Future<void> _onRefreshTokenRequested(
    RefreshTokenRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (refreshTokenUseCase == null) {
      emit(const TokenExpired('Service de rafraîchissement de token non disponible'));
      return;
    }
    
    final result = await refreshTokenUseCase!();
    
    result.fold(
      (failure) => emit(TokenExpired(failure.message)),
      (token) => emit(TokenRefreshed(token)),
    );
  }

  Future<void> _onUpdateUserProfile(
    UpdateUserProfile event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    if (updateProfileUseCase == null) {
      emit(const AuthError('Service de mise à jour du profil non disponible'));
      return;
    }
    
    final result = await updateProfileUseCase!(
      firstName: event.firstName,
      lastName: event.lastName,
      phone: event.phone,
      avatar: event.avatarPath,
    );
    
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(ProfileUpdated(user)),
    );
  }

  // Helper method to map AuthEntity to UserEntity
  UserEntity _mapAuthEntityToUser(AuthEntity authEntity) {
    return UserEntity(
      id: authEntity.user.id,
      username: authEntity.user.username,
      firstName: authEntity.user.firstName,
      lastName: authEntity.user.lastName,
      email: authEntity.user.email,
      phone: authEntity.user.phone,
      role: authEntity.user.role,
      isActive: authEntity.user.isActive,
      createdAt: authEntity.user.createdAt,
      updatedAt: authEntity.user.updatedAt,
      avatarUrl: authEntity.user.avatarUrl,
    );
  }
}
