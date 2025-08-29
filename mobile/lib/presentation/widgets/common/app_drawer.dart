// lib/presentation/widgets/common/app_drawer.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';

class AppDrawer extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String? userAvatar;
  final ValueChanged<String> onItemSelected;
  final String selectedItem;
  final VoidCallback onProfilePressed;
  final VoidCallback onLogoutPressed;

  const AppDrawer({
    super.key,
    required this.userName,
    required this.userEmail,
    this.userAvatar,
    required this.onItemSelected,
    required this.selectedItem,
    required this.onProfilePressed,
    required this.onLogoutPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      surfaceTintColor: AppColors.background,
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  context,
                  icon: Icons.dashboard_outlined,
                  label: 'Tableau de bord',
                  value: 'dashboard',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.build_outlined,
                  label: 'Machines',
                  value: 'machines',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.construction_outlined,
                  label: 'Maintenance',
                  value: 'maintenance',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.assignment_outlined,
                  label: 'Rapports',
                  value: 'reports',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.calendar_today_outlined,
                  label: 'Calendrier',
                  value: 'calendar',
                ),
                const Divider(height: 32),
                _buildDrawerItem(
                  context,
                  icon: Icons.settings_outlined,
                  label: 'Paramètres',
                  value: 'settings',
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.help_outline,
                  label: 'Aide & Support',
                  value: 'help',
                ),
              ],
            ),
          ),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return DrawerHeader(
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        border: Border(
          bottom: BorderSide(
            color: AppColors.gray200,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            backgroundImage: userAvatar != null ? NetworkImage(userAvatar!) : null,
            child: userAvatar == null
                ? Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                    style: AppTextStyles.titleLarge.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            userName,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onBackground,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            userEmail,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.gray600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onProfilePressed,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Voir le profil',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final isSelected = selectedItem == value;
    
    return ListTile(
      leading: Icon(
        icon,
        size: 24,
        color: isSelected ? AppColors.primary : AppColors.gray600,
      ),
      title: Text(
        label,
        style: AppTextStyles.bodyMedium.copyWith(
          color: isSelected ? AppColors.primary : AppColors.onSurface,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      trailing: isSelected
          ? Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            )
          : null,
      selected: isSelected,
      selectedTileColor: AppColors.primary.withOpacity(0.05),
      onTap: () => onItemSelected(value),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      minLeadingWidth: 24,
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.gray200,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onLogoutPressed,
              icon: const Icon(Icons.logout_outlined, size: 20),
              label: Text(
                'Déconnexion',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
