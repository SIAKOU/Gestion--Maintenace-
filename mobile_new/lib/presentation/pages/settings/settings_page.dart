// lib/presentation/pages/settings/settings_page.dart
// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';
import 'package:maintenance_pro/presentation/blocs/auth/auth_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/settings/settings_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/settings/settings_event.dart';
import 'package:maintenance_pro/presentation/blocs/settings/settings_state.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/core/theme/app_theme.dart';
import 'package:maintenance_pro/core/theme/colors.dart';
import 'package:maintenance_pro/core/theme/text_styles.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsBloc(
        authBloc: context.read<AuthBloc>(),
      )..add(LoadSettings()),
      child: const _SettingsPageContent(),
    );
  }
}

class _SettingsPageContent extends StatelessWidget {
  const _SettingsPageContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Paramètres',
        showBackButton: true,
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state is SettingsLoading) {
            return const PageLoading(message: 'Chargement des paramètres...');
          } else if (state is SettingsLoaded) {
            return _SettingsList(user: state.user, settings: state.settings);
          } else if (state is SettingsError) {
            return Center(
              child: Text(
                'Erreur: ${state.message}',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _SettingsList extends StatelessWidget {
  final UserEntity user;
  final Map<String, dynamic> settings;

  const _SettingsList({
    required this.user,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _UserProfileSection(user: user),
        const SizedBox(height: 24),
        _NotificationSettings(settings: settings),
        const SizedBox(height: 24),
        _AppearanceSettings(settings: settings),
        const SizedBox(height: 24),
        _PrivacySecuritySettings(settings: settings),
        const SizedBox(height: 24),
        _AboutSection(),
        const SizedBox(height: 32),
        _LogoutButton(),
        const SizedBox(height: 40),
      ],
    );
  }
}

class _UserProfileSection extends StatelessWidget {
  final UserEntity user;

  const _UserProfileSection({required this.user});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppTheme.paddingMedium,
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              backgroundImage: user.profileImage != null
                  ? NetworkImage(user.profileImage!)
                  : null,
              child: user.profileImage == null
                  ? Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getRoleDisplayName(user.role),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                // Navigation vers l'édition du profil
                // Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfilePage()));
              },
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  String _getRoleDisplayName(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Administrateur';
      case 'technician':
        return 'Technicien';
      case 'administration':
        return 'Administration';
      default:
        return role;
    }
  }
}

class _NotificationSettings extends StatelessWidget {
  final Map<String, dynamic> settings;

  const _NotificationSettings({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notifications',
          style: AppTextStyles.titleSmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.onBackground,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SettingsSwitch(
                  title: 'Notifications push',
                  value: settings['pushNotifications'] ?? true,
                  onChanged: (value) {
                    context.read<SettingsBloc>().add(
                          UpdateSetting('pushNotifications', value),
                        );
                  },
                ),
                const Divider(height: 24),
                _SettingsSwitch(
                  title: 'Alertes de maintenance',
                  value: settings['maintenanceAlerts'] ?? true,
                  onChanged: (value) {
                    context.read<SettingsBloc>().add(
                          UpdateSetting('maintenanceAlerts', value),
                        );
                  },
                ),
                const Divider(height: 24),
                _SettingsSwitch(
                  title: 'Notifications par email',
                  value: settings['emailNotifications'] ?? true,
                  onChanged: (value) {
                    context.read<SettingsBloc>().add(
                          UpdateSetting('emailNotifications', value),
                        );
                  },
                ),
                const Divider(height: 24),
                _SettingsSwitch(
                  title: 'Rapports hebdomadaires',
                  value: settings['weeklyReports'] ?? false,
                  onChanged: (value) {
                    context.read<SettingsBloc>().add(
                          UpdateSetting('weeklyReports', value),
                        );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AppearanceSettings extends StatelessWidget {
  final Map<String, dynamic> settings;

  const _AppearanceSettings({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Apparence',
          style: AppTextStyles.titleSmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.onBackground,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SettingsOption(
                  title: 'Thème',
                  value: _getThemeDisplayName(settings['theme'] ?? 'light'),
                  onTap: () {
                    _showThemeSelector(context);
                  },
                ),
                const Divider(height: 24),
                _SettingsOption(
                  title: 'Taille de texte',
                  value: _getTextSizeDisplayName(settings['textSize'] ?? 'medium'),
                  onTap: () {
                    _showTextSizeSelector(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getThemeDisplayName(String theme) {
    switch (theme) {
      case 'light':
        return 'Clair';
      case 'dark':
        return 'Sombre';
      case 'auto':
        return 'Automatique';
      default:
        return theme;
    }
  }

  String _getTextSizeDisplayName(String size) {
    switch (size) {
      case 'small':
        return 'Petit';
      case 'medium':
        return 'Moyen';
      case 'large':
        return 'Grand';
      default:
        return size;
    }
  }

  void _showThemeSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Choisir un thème'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Clair'),
                leading: const Icon(Icons.light_mode),
                onTap: () {
                  context.read<SettingsBloc>().add(
                        UpdateSetting('theme', 'light'),
                      );
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Sombre'),
                leading: const Icon(Icons.dark_mode),
                onTap: () {
                  context.read<SettingsBloc>().add(
                        UpdateSetting('theme', 'dark'),
                      );
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Automatique'),
                leading: const Icon(Icons.brightness_auto),
                onTap: () {
                  context.read<SettingsBloc>().add(
                        UpdateSetting('theme', 'auto'),
                      );
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showTextSizeSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Taille de texte'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Petit'),
                onTap: () {
                  context.read<SettingsBloc>().add(
                        UpdateSetting('textSize', 'small'),
                      );
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Moyen'),
                onTap: () {
                  context.read<SettingsBloc>().add(
                        UpdateSetting('textSize', 'medium'),
                      );
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Grand'),
                onTap: () {
                  context.read<SettingsBloc>().add(
                        UpdateSetting('textSize', 'large'),
                      );
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PrivacySecuritySettings extends StatelessWidget {
  final Map<String, dynamic> settings;

  const _PrivacySecuritySettings({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Confidentialité & Sécurité',
          style: AppTextStyles.titleSmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.onBackground,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SettingsSwitch(
                  title: 'Connexion biométrique',
                  value: settings['biometricAuth'] ?? false,
                  onChanged: (value) {
                    context.read<SettingsBloc>().add(
                          UpdateSetting('biometricAuth', value),
                        );
                  },
                ),
                const Divider(height: 24),
                _SettingsSwitch(
                  title: 'Sauvegarde automatique',
                  value: settings['autoSave'] ?? true,
                  onChanged: (value) {
                    context.read<SettingsBloc>().add(
                          UpdateSetting('autoSave', value),
                        );
                  },
                ),
                const Divider(height: 24),
                _SettingsOption(
                  title: 'Changer le mot de passe',
                  value: 'Dernière modification: ${_formatDate(settings['lastPasswordChange'])}',
                  onTap: () {
                    // Navigation vers le changement de mot de passe
                    // Navigator.push(context, MaterialPageRoute(builder: (_) => ChangePasswordPage()));
                  },
                ),
                const Divider(height: 24),
                _SettingsOption(
                  title: 'Données et stockage',
                  value: 'Gérer le cache et les données',
                  onTap: () {
                    _showStorageDialog(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Jamais';
    if (date is String) return date;
    return 'Récent';
  }

  void _showStorageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Gestion des données'),
          content: const Text(
            'Cette action va supprimer tous les fichiers temporaires et le cache de l\'application.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                context.read<SettingsBloc>().add(ClearCache());
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cache nettoyé avec succès')),
                );
              },
              child: const Text('Nettoyer'),
            ),
          ],
        );
      },
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'À propos',
          style: AppTextStyles.titleSmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.onBackground,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SettingsOption(
                  title: 'Version',
                  value: '1.0.0 (Build 123)',
                  onTap: () {
                    // Vérifier les mises à jour
                  },
                ),
                const Divider(height: 24),
                _SettingsOption(
                  title: 'Conditions d\'utilisation',
                  value: 'Dernière mise à jour: 01/01/2024',
                  onTap: () {
                    // Ouvrir les conditions d'utilisation
                  },
                ),
                const Divider(height: 24),
                _SettingsOption(
                  title: 'Politique de confidentialité',
                  value: 'Dernière mise à jour: 01/01/2024',
                  onTap: () {
                    // Ouvrir la politique de confidentialité
                  },
                ),
                const Divider(height: 24),
                _SettingsOption(
                  title: 'Support technique',
                  value: 'Contactez-nous',
                  onTap: () {
                    _showSupportDialog(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Support technique'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Email: support@maintenancepro.com'),
              SizedBox(height: 8),
              Text('Téléphone: +33 1 23 45 67 89'),
              SizedBox(height: 8),
              Text('Horaires: Lun-Ven 9h-18h'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton.icon(
        onPressed: () {
          _showLogoutConfirmation(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: AppColors.onError,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        icon: const Icon(Icons.logout, size: 20),
        label: const Text(
          'Déconnexion',
          style: AppTextStyles.buttonMedium,
        ),
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Déconnexion'),
          content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<AuthBloc>().add(LogoutRequested());
              },
              child: const Text(
                'Déconnexion',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SettingsSwitch extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitch({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurface,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.primary,
          activeThumbColor: AppColors.primary,
        ),
      ],
    );
  }
}

class _SettingsOption extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;

  const _SettingsOption({
    required this.title,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.onSurface,
        ),
      ),
      subtitle: Text(
        value,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.gray600,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.gray500,
      ),
      onTap: onTap,
    );
  }
}
