// lib/presentation/pages/users/user_profile_page.dart
// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/domain/entities/user_entity.dart';
import 'package:maintenance_pro/presentation/blocs/user/user_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/user/user_event.dart';
import 'package:maintenance_pro/presentation/blocs/user/user_state.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/error_widget.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/presentation/widgets/forms/text_field.dart';
import 'package:maintenance_pro/core/theme/app_theme.dart';
import 'package:maintenance_pro/core/theme/colors.dart';
import 'package:maintenance_pro/core/theme/text_styles.dart';
import 'package:intl/intl.dart';

class UserProfilePage extends StatefulWidget {
  final String userId;

  const UserProfilePage({super.key, required this.userId});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _departmentController = TextEditingController();

  bool _isEditing = false;
  UserEntity? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  void _loadUserProfile() {
    context.read<UserBloc>().add(LoadUserProfile(widget.userId));
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      if (!_isEditing && _currentUser != null) {
        // Réinitialiser les champs si on annule l'édition
        _populateForm(_currentUser!);
      }
    });
  }

  void _saveProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      final updatedUser = UserEntity(
        id: widget.userId,
        username: _currentUser?.username ?? 'user',
        email: _emailController.text,
        firstName: _nameController.text.split(' ').first,
        lastName: _nameController.text.split(' ').length > 1 ? _nameController.text.split(' ').skip(1).join(' ') : '',
        role: _currentUser?.role ?? '',
        isActive: _currentUser?.isActive ?? true,
        createdAt: _currentUser?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        phone: _phoneController.text.isNotEmpty ? _phoneController.text : null,
        avatarUrl: _currentUser?.avatarUrl,
        department: _departmentController.text.isNotEmpty ? _departmentController.text : null,
        permissions: _currentUser?.permissions,
        lastLogin: _currentUser?.lastLogin,
      );

      context.read<UserBloc>().add(UpdateUserProfile(updatedUser));
      setState(() {
        _isEditing = false;
      });
    }
  }

  void _populateForm(UserEntity user) {
    _nameController.text = user.name;
    _emailController.text = user.email;
    _phoneController.text = user.phone ?? '';
    _departmentController.text = user.department ?? '';
  }

  void _changeUserStatus(bool isActive) {
    context.read<UserBloc>().add(UpdateUserStatus(
          widget.userId,
          isActive,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Profil Utilisateur',
        showBackButton: true,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _toggleEdit,
              tooltip: 'Modifier le profil',
            ),
        ],
      ),
      body: BlocConsumer<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserProfileLoaded) {
            setState(() {
              _currentUser = state.user;
              _populateForm(state.user);
            });
          } else if (state is UserOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
              ),
            );
            _loadUserProfile(); // Recharger les données
          } else if (state is UserError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is UserLoading) {
            return const PageLoading(message: 'Chargement du profil...');
          } else if (state is UserError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: _loadUserProfile,
            );
          } else if (state is UserProfileLoaded || _currentUser != null) {
            final user = _currentUser!;
            return _buildProfileContent(user);
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildProfileContent(UserEntity user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo de profil et informations principales
            _buildProfileHeader(user),
            const SizedBox(height: 24),
            // Informations personnelles
            _buildPersonalInfoSection(user),
            const SizedBox(height: 24),
            // Informations professionnelles
            _buildProfessionalInfoSection(user),
            const SizedBox(height: 24),
            // Statistiques et activité
            _buildActivitySection(user),
            const SizedBox(height: 32),
            // Actions
            if (_isEditing) _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(UserEntity user) {
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            foregroundColor: AppColors.primary,
            backgroundImage: user.profileImage != null
                ? NetworkImage(user.profileImage!)
                : null,
            child: user.profileImage == null
                ? Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    style: AppTextStyles.displaySmall.copyWith(
                      color: AppColors.primary,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            user.name,
            style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.gray600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: user.isActive ? AppColors.success : AppColors.error,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                user.isActive ? 'Actif' : 'Inactif',
                style: AppTextStyles.labelMedium.copyWith(
                  color: user.isActive ? AppColors.success : AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoSection(UserEntity user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informations Personnelles',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _nameController,
          label: 'Nom complet',
          readOnly: !_isEditing,
          isRequired: true,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Le nom est requis';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _emailController,
          label: 'Email',
          keyboardType: TextInputType.emailAddress,
          readOnly: !_isEditing,
          isRequired: true,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'L\'email est requis';
            }
            if (!value.contains('@')) {
              return 'Email invalide';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _phoneController,
          label: 'Téléphone',
          keyboardType: TextInputType.phone,
          readOnly: !_isEditing,
        ),
      ],
    );
  }

  Widget _buildProfessionalInfoSection(UserEntity user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informations Professionnelles',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _departmentController,
          label: 'Département',
          readOnly: !_isEditing,
        ),
        const SizedBox(height: 16),
        _InfoRow(
          label: 'Rôle',
          value: _getRoleDisplayName(user.role),
          valueColor: _getRoleColor(user.role),
        ),
        const SizedBox(height: 12),
        _InfoRow(
          label: 'Membre depuis',
          value: DateFormat('dd/MM/yyyy').format(user.createdAt),
        ),
        if (user.lastLogin != null) ...[
          const SizedBox(height: 12),
          _InfoRow(
            label: 'Dernière connexion',
            value: DateFormat('dd/MM/yyyy HH:mm').format(user.lastLogin!),
          ),
        ],
      ],
    );
  }

  Widget _buildActivitySection(UserEntity user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistiques',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          children: [
            _StatCard(
              title: 'Interventions',
              value: '24',
              icon: Icons.construction,
            ),
            SizedBox(width: 12),
            _StatCard(
              title: 'Rapports',
              value: '18',
              icon: Icons.assignment,
            ),
            SizedBox(width: 12),
            _StatCard(
              title: 'Machines',
              value: '8',
              icon: Icons.build,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _toggleEdit,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: AppColors.error),
            ),
            child: Text(
              'Annuler',
              style: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _saveProfile,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Enregistrer'),
          ),
        ),
      ],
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

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return AppColors.error;
      case 'technician':
        return AppColors.info;
      case 'administration':
        return AppColors.success;
      default:
        return AppColors.gray600;
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.gray600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              color: valueColor ?? AppColors.onSurface,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: AppColors.gray100,
          borderRadius: AppTheme.borderRadiusMedium,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 20,
              color: AppColors.primary,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            Text(
              title,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.gray600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
