// lib/presentation/blocs/settings/settings_state.dart
import 'package:equatable/equatable.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

class SettingsLoading extends SettingsState {
  const SettingsLoading();
}

class SettingsLoaded extends SettingsState {
  final UserEntity user;
  final Map<String, dynamic> settings;

  const SettingsLoaded({
    required this.user,
    required this.settings,
  });

  @override
  List<Object?> get props => [user, settings];

  SettingsLoaded copyWith({
    UserEntity? user,
    Map<String, dynamic>? settings,
  }) {
    return SettingsLoaded(
      user: user ?? this.user,
      settings: settings ?? this.settings,
    );
  }
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}

class SettingUpdating extends SettingsState {
  final String key;
  final dynamic value;

  const SettingUpdating(this.key, this.value);

  @override
  List<Object?> get props => [key, value];
}

class SettingUpdated extends SettingsState {
  final String key;
  final dynamic value;
  final Map<String, dynamic> updatedSettings;

  const SettingUpdated({
    required this.key,
    required this.value,
    required this.updatedSettings,
  });

  @override
  List<Object?> get props => [key, value, updatedSettings];
}

class CacheClearing extends SettingsState {
  const CacheClearing();
}

class CacheCleared extends SettingsState {
  const CacheCleared();
}

class SettingsResetting extends SettingsState {
  const SettingsResetting();
}

class SettingsReset extends SettingsState {
  const SettingsReset();
}
