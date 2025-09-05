// lib/presentation/widgets/common/error_widget.dart
import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';

class AppErrorWidget extends StatelessWidget {
  final String message;
  final String? details;
  final VoidCallback? onRetry;
  final IconData icon;
  final Color iconColor;

  const AppErrorWidget({
    super.key,
    required this.message,
    this.details,
    this.onRetry,
    this.icon = Icons.error_outline,
    this.iconColor = AppColors.error,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMedium),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: iconColor,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.onBackground,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            if (details != null) ...[
              const SizedBox(height: 8),
              Text(
                details!,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.gray600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                ),
                child: Text(
                  'Réessayer',
                  style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NetworkErrorWidget extends StatelessWidget {
  final VoidCallback onRetry;
  final String? customMessage;

  const NetworkErrorWidget({
    super.key,
    required this.onRetry,
    this.customMessage,
  });

  @override
  Widget build(BuildContext context) {
    return AppErrorWidget(
      message: customMessage ?? 'Problème de connexion',
      details: 'Vérifiez votre connexion internet et réessayez.',
      onRetry: onRetry,
      icon: Icons.wifi_off_outlined,
      iconColor: AppColors.warning,
    );
  }
}

class NotFoundErrorWidget extends StatelessWidget {
  final String itemName;
  final VoidCallback? onGoBack;

  const NotFoundErrorWidget({
    super.key,
    required this.itemName,
    this.onGoBack,
  });

  @override
  Widget build(BuildContext context) {
    return AppErrorWidget(
      message: '$itemName non trouvé',
      details: 'L\'élément que vous recherchez n\'existe pas ou a été supprimé.',
      onRetry: onGoBack,
      icon: Icons.search_off_outlined,
      iconColor: AppColors.info,
    );
  }
}

class PermissionErrorWidget extends StatelessWidget {
  final String permissionName;
  final VoidCallback onRequestPermission;

  const PermissionErrorWidget({
    super.key,
    required this.permissionName,
    required this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    return AppErrorWidget(
      message: 'Permission requise',
      details: 'L\'application a besoin de la permission $permissionName pour fonctionner correctement.',
      onRetry: onRequestPermission,
      icon: Icons.perm_device_info_outlined,
      iconColor: AppColors.warning,
    );
  }
}

class ErrorHandler {
  static Widget handleError(
    dynamic error, {
    required VoidCallback onRetry,
    String? contextMessage,
  }) {
    final errorMessage = _getErrorMessage(error);
    final errorDetails = _getErrorDetails(error);

    return AppErrorWidget(
      message: contextMessage ?? errorMessage,
      details: errorDetails,
      onRetry: onRetry,
      icon: _getErrorIcon(error),
      iconColor: _getErrorColor(error),
    );
  }

  static String _getErrorMessage(dynamic error) {
    if (error is String) return error;
    
    // Gérer différents types d'erreurs
    return 'Une erreur s\'est produite';
  }

  static String? _getErrorDetails(dynamic error) {
    // Extraire les détails de l'erreur si disponibles
    return null;
  }

  static IconData _getErrorIcon(dynamic error) {
    return Icons.error_outline;
  }

  static Color _getErrorColor(dynamic error) {
    return AppColors.error;
  }
}
