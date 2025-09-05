// lib/presentation/blocs/settings/settings_event.dart
import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {
  const LoadSettings();
}

class UpdateSetting extends SettingsEvent {
  final String key;
  final dynamic value;

  const UpdateSetting(this.key, this.value);

  @override
  List<Object?> get props => [key, value];
}

class ClearCache extends SettingsEvent {
  const ClearCache();
}

class ResetSettings extends SettingsEvent {
  const ResetSettings();
}

class UpdateTheme extends SettingsEvent {
  final String theme; // 'light', 'dark', 'auto'

  const UpdateTheme(this.theme);

  @override
  List<Object?> get props => [theme];
}

class UpdateLanguage extends SettingsEvent {
  final String languageCode;

  const UpdateLanguage(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

class UpdateNotificationSettings extends SettingsEvent {
  final Map<String, bool> notificationSettings;

  const UpdateNotificationSettings(this.notificationSettings);

  @override
  List<Object?> get props => [notificationSettings];
}
