// lib/presentation/pages/auth/user_profile_page.dart
import 'package:flutter/material.dart';
import 'package:maintenance_pro/core/services/auth_service.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';
import 'package:maintenance_pro/theme/app_theme.dart';

/// Page de profil utilisateur avec gestion d'authentification basique
class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  String _currentUserId = '';
  String _currentUserName = '';
  String _currentUserRole = '';
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    setState(() {
      _currentUserId = AuthService.instance.getCurrentUserId() ?? 'N/A';
      _currentUserName = AuthService.instance.getCurrentUserName();
      _currentUserRole = AuthService.instance.getCurrentUserRole();
      _isLoggedIn = AuthService.instance.isLoggedIn;
    });
  }

  Future<void> _switchUser(String userType) async {
    try {
      switch (userType) {
        case 'technician':
          await AuthService.instance.loginAsDefaultUser();
          break;
        case 'admin':
          await AuthService.instance.loginAsAdmin();
          break;
        case 'supervisor':
          await AuthService.instance.loginAsSupervisor();
          break;
      }
      
      _loadUserData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connecté en tant que ${_getRoleDisplayName(_currentUserRole)}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du changement d\'utilisateur: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _logout() async {
    try {
      await AuthService.instance.logout();
      _loadUserData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Déconnecté avec succès'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la déconnexion: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  String _getRoleDisplayName(String role) {
    switch (role) {
      case 'admin':
        return 'Administrateur';
      case 'supervisor':
        return 'Superviseur';
      case 'technician':
        return 'Technicien';
      default:
        return 'Utilisateur';
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'admin':
        return Icons.admin_panel_settings;
      case 'supervisor':
        return Icons.supervisor_account;
      case 'technician':
        return Icons.engineering;
      default:
        return Icons.person;
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return AppColors.error;
      case 'supervisor':
        return AppColors.warning;
      case 'technician':
        return AppColors.primary;
      default:
        return AppColors.gray500;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Profil Utilisateur',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte de profil
            Card(
              elevation: 2,
              // ignore: prefer_const_constructors
              shape: RoundedRectangleBorder(
                borderRadius: AppTheme.borderRadiusMedium,
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Avatar et infos principales
                    Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: _getRoleColor(_currentUserRole).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: Icon(
                            _getRoleIcon(_currentUserRole),
                            size: 40,
                            color: _getRoleColor(_currentUserRole),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentUserName,
                                style: AppTextStyles.headlineMedium,
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getRoleColor(_currentUserRole).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _getRoleDisplayName(_currentUserRole),
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: _getRoleColor(_currentUserRole),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'ID: $_currentUserId',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.gray600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // Statut de connexion
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _isLoggedIn 
                          ? AppColors.success.withValues(alpha: 0.1)
                          : AppColors.error.withValues(alpha: 0.1),
                        borderRadius: AppTheme.borderRadiusSmall,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isLoggedIn ? Icons.check_circle : Icons.error,
                            color: _isLoggedIn ? AppColors.success : AppColors.error,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isLoggedIn ? 'Connecté' : 'Non connecté',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: _isLoggedIn ? AppColors.success : AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Section de démonstration - Changer d'utilisateur
            const Text(
              'Démonstration - Changer d\'utilisateur',
              style: AppTextStyles.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Cette section est uniquement pour la démonstration. En production, l\'authentification se ferait via un système d\'login réel.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.gray600,
              ),
            ),
            const SizedBox(height: 16),
            
            // Boutons pour changer d'utilisateur
            _buildUserSwitchButton(
              'Technicien',
              'Jean Dupont',
              Icons.engineering,
              AppColors.primary,
              () => _switchUser('technician'),
            ),
            const SizedBox(height: 12),
            _buildUserSwitchButton(
              'Superviseur',
              'Pierre Durand',
              Icons.supervisor_account,
              AppColors.warning,
              () => _switchUser('supervisor'),
            ),
            const SizedBox(height: 12),
            _buildUserSwitchButton(
              'Administrateur',
              'Marie Martin',
              Icons.admin_panel_settings,
              AppColors.error,
              () => _switchUser('admin'),
            ),
            
            const SizedBox(height: 32),
            
            // Bouton de déconnexion
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoggedIn ? _logout : null,
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserSwitchButton(
    String role,
    String name,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(role),
        subtitle: Text(name),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
