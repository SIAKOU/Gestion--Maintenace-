// lib/presentation/blocs/settings/settings_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/auth/auth_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/settings/settings_event.dart';
import 'package:maintenance_pro/presentation/blocs/settings/settings_state.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final AuthBloc authBloc;
  
  SettingsBloc({
    required this.authBloc,
  }) : super(const SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateSetting>(_onUpdateSetting);
    on<ClearCache>(_onClearCache);
    on<ResetSettings>(_onResetSettings);
    on<UpdateTheme>(_onUpdateTheme);
    on<UpdateLanguage>(_onUpdateLanguage);
    on<UpdateNotificationSettings>(_onUpdateNotificationSettings);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(const SettingsLoading());

      // Récupérer l'utilisateur courant depuis AuthBloc
      final authState = authBloc.state;
      UserEntity? currentUser;
      
      if (authState is Authenticated) {
        currentUser = authState.user;
      }

      if (currentUser == null) {
        emit(const SettingsError('Utilisateur non authentifié'));
        return;
      }

      // Charger les paramètres par défaut ou depuis le stockage local
      final defaultSettings = _getDefaultSettings();
      
      emit(SettingsLoaded(
        user: currentUser,
        settings: defaultSettings,
      ));
    } catch (e) {
      emit(SettingsError('Erreur lors du chargement des paramètres: $e'));
    }
  }

  Future<void> _onUpdateSetting(
    UpdateSetting event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! SettingsLoaded) return;

    try {
      emit(SettingUpdating(event.key, event.value));

      // Mettre à jour les paramètres
      final updatedSettings = Map<String, dynamic>.from(currentState.settings);
      updatedSettings[event.key] = event.value;

      // Simuler sauvegarde (remplacer par vraie implémentation)
      await Future.delayed(const Duration(milliseconds: 300));

      emit(SettingsLoaded(
        user: currentState.user,
        settings: updatedSettings,
      ));
      
      emit(SettingUpdated(
        key: event.key,
        value: event.value,
        updatedSettings: updatedSettings,
      ));
    } catch (e) {
      emit(SettingsError('Erreur lors de la mise à jour: $e'));
      // Restaurer l'état précédent
      emit(currentState);
    }
  }

  Future<void> _onClearCache(
    ClearCache event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(const CacheClearing());
      
      // Simuler nettoyage du cache
      await Future.delayed(const Duration(seconds: 1));
      
      emit(const CacheCleared());
      
      // Retourner à l'état précédent
      if (state is SettingsLoaded) {
        final currentState = state as SettingsLoaded;
        emit(currentState);
      } else {
        add(const LoadSettings());
      }
    } catch (e) {
      emit(SettingsError('Erreur lors du nettoyage: $e'));
    }
  }

  Future<void> _onResetSettings(
    ResetSettings event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! SettingsLoaded) return;

    try {
      emit(const SettingsResetting());
      
      // Restaurer les paramètres par défaut
      final defaultSettings = _getDefaultSettings();
      
      await Future.delayed(const Duration(milliseconds: 500));
      
      emit(SettingsLoaded(
        user: currentState.user,
        settings: defaultSettings,
      ));
      
      emit(const SettingsReset());
    } catch (e) {
      emit(SettingsError('Erreur lors de la réinitialisation: $e'));
    }
  }

  Future<void> _onUpdateTheme(
    UpdateTheme event,
    Emitter<SettingsState> emit,
  ) async {
    add(UpdateSetting('theme', event.theme));
  }

  Future<void> _onUpdateLanguage(
    UpdateLanguage event,
    Emitter<SettingsState> emit,
  ) async {
    add(UpdateSetting('language', event.languageCode));
  }

  Future<void> _onUpdateNotificationSettings(
    UpdateNotificationSettings event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! SettingsLoaded) return;

    final updatedSettings = Map<String, dynamic>.from(currentState.settings);
    event.notificationSettings.forEach((key, value) {
      updatedSettings[key] = value;
    });

    emit(SettingsLoaded(
      user: currentState.user,
      settings: updatedSettings,
    ));
  }

  Map<String, dynamic> _getDefaultSettings() {
    return {
      // Notifications
      'pushNotifications': true,
      'maintenanceAlerts': true,
      'emailNotifications': true,
      'weeklyReports': false,
      
      // Apparence
      'theme': 'light', // light, dark, auto
      'textSize': 'medium', // small, medium, large
      'language': 'fr', // fr, en
      
      // Sécurité
      'biometricAuth': false,
      'autoSave': true,
      'lastPasswordChange': null,
      
      // Autres
      'autoSync': true,
      'offlineMode': false,
      'cacheDuration': 24, // heures
    };
  }
}
