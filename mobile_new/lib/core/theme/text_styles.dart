// lib/core/theme/text_styles.dart

import 'package:flutter/material.dart';
import 'colors.dart';

/// Styles de texte de l'application
class AppTextStyles {
  static const String fontFamily = 'Roboto';

  // Styles de titre (Display)
  
  /// Display Large - Pour les titres principaux très importants
  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 57,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.25,
    height: 1.12,
    color: AppColors.onSurface,
  );

  /// Display Medium - Pour les titres principaux
  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.16,
    color: AppColors.onSurface,
  );

  /// Display Small - Pour les sous-titres importants
  static const TextStyle displaySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.22,
    color: AppColors.onSurface,
  );

  // Styles de en-tête (Headline)

  /// Headline Large - Pour les titres de section principale
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.25,
    color: AppColors.onSurface,
  );

  /// Headline Medium - Pour les titres de section
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.29,
    color: AppColors.onSurface,
  );

  /// Headline Small - Pour les petits titres de section
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.33,
    color: AppColors.onSurface,
  );

  // Styles de titre (Title)

  /// Title Large - Pour les titres d'écran et de dialogue
  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.27,
    color: AppColors.onSurface,
  );

  /// Title Medium - Pour les titres de composant
  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.15,
    height: 1.50,
    color: AppColors.onSurface,
  );

  /// Title Small - Pour les petits titres de composant
  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.43,
    color: AppColors.onSurface,
  );

  // Styles de libellé (Label)

  /// Label Large - Pour les libellés importants
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.43,
    color: AppColors.onSurface,
  );

  /// Label Medium - Pour les libellés de bouton
  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.33,
    color: AppColors.onSurface,
  );

  /// Label Small - Pour les petits libellés
  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.45,
    color: AppColors.onSurface,
  );

  // Styles de corps de texte (Body)

  /// Body Large - Pour le texte principal
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.50,
    color: AppColors.onSurface,
  );

  /// Body Medium - Pour le texte standard
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.43,
    color: AppColors.onSurface,
  );

  /// Body Small - Pour le texte secondaire
  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.33,
    color: AppColors.onSurfaceVariant,
  );

  // Styles spécialisés pour l'application

  /// Style pour les numéros et les statistiques importantes
  static const TextStyle numericalLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.25,
    color: AppColors.primary,
  );

  /// Style pour les numéros moyens
  static const TextStyle numericalMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.30,
    color: AppColors.primary,
  );

  /// Style pour les petits numéros
  static const TextStyle numericalSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.43,
    color: AppColors.primary,
  );

  // Styles pour les boutons

  /// Style pour les gros boutons
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.15,
    height: 1.50,
    color: AppColors.onPrimary,
  );

  /// Style pour les boutons moyens
  static const TextStyle buttonMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.43,
    color: AppColors.onPrimary,
  );

  /// Style pour les petits boutons
  static const TextStyle buttonSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.33,
    color: AppColors.onPrimary,
  );

  // Styles pour les statuts et badges

  /// Style pour les badges de statut
  static const TextStyle statusBadge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.45,
    color: AppColors.onPrimary,
  );

  /// Style pour les libellés d'erreur
  static const TextStyle errorLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.33,
    color: AppColors.error,
  );

  /// Style pour les textes de succès
  static const TextStyle successText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.43,
    color: AppColors.statusOperational,
  );

  /// Style pour les textes d'avertissement
  static const TextStyle warningText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.43,
    color: AppColors.statusMaintenance,
  );

  // Styles de titre pour les cartes et sections

  /// Style pour les titres de carte
  static const TextStyle cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.33,
    color: AppColors.onSurface,
  );

  /// Style pour les sous-titres de carte
  static const TextStyle cardSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.43,
    color: AppColors.onSurfaceVariant,
  );

  /// Style pour les libellés de statut
  static const TextStyle statusLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.33,
    color: AppColors.onSecondaryContainer,
  );

  /// Style pour les codes et identifiants
  static const TextStyle codeText = TextStyle(
    fontFamily: 'Courier',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.43,
    color: AppColors.onSurface,
  );

  /// Style pour les timestamps et dates
  static const TextStyle timestamp = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.33,
    color: AppColors.onSurfaceVariant,
    fontStyle: FontStyle.italic,
  );

  /// Style pour les messages d'erreur
  static const TextStyle errorText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.33,
    color: AppColors.error,
  );

  /// Style pour les messages de succès
  static const TextStyle successMessage = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.33,
    color: AppColors.statusOperational,
  );

  /// Style pour les descriptions longues
  static const TextStyle description = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.57,
    color: AppColors.onSurfaceVariant,
  );

  /// Style pour les liens
  static const TextStyle linkText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.25,
    height: 1.43,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
  );

  /// Style pour les badges de notification
  static const TextStyle badgeText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.40,
    color: AppColors.onError,
  );

  // Styles de thème sombre

  /// Versions sombres des styles principaux
  static TextStyle get displayLargeDark => displayLarge.copyWith(
        color: AppColors.onSurfaceDark,
      );

  static TextStyle get titleLargeDark => titleLarge.copyWith(
        color: AppColors.onSurfaceDark,
      );

  static TextStyle get bodyMediumDark => bodyMedium.copyWith(
        color: AppColors.onSurfaceDark,
      );

  static TextStyle get bodySmallDark => bodySmall.copyWith(
        color: AppColors.onSurfaceVariantDark,
      );

  static TextStyle get numericalLargeDark => numericalLarge.copyWith(
        color: AppColors.primaryDark,
      );

  static TextStyle get timestampDark => timestamp.copyWith(
        color: AppColors.onSurfaceVariantDark,
      );

  static TextStyle get linkTextDark => linkText.copyWith(
        color: AppColors.primaryDark,
      );

  // Méthodes utilitaires

  /// Obtient un style de texte pour un statut spécifique
  static TextStyle getStatusTextStyle(String status) {
    final color = AppColors.getStatusColor(status);
    return statusLabel.copyWith(color: color);
  }

  /// Obtient un style de texte pour une priorité spécifique
  static TextStyle getPriorityTextStyle(String priority) {
    final color = AppColors.getPriorityColor(priority);
    return statusLabel.copyWith(color: color);
  }

  /// Obtient un style de texte pour un type de maintenance
  static TextStyle getMaintenanceTypeTextStyle(String type) {
    final color = AppColors.getMaintenanceTypeColor(type);
    return statusLabel.copyWith(color: color);
  }

  /// Crée un style responsive basé sur la taille d'écran
  static TextStyle getResponsiveStyle(
    BuildContext context,
    TextStyle baseStyle,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    double scaleFactor = 1.0;

    if (screenWidth < 600) {
      scaleFactor = 0.9;
    } else if (screenWidth > 900) {
      scaleFactor = 1.1;
    }

    return baseStyle.copyWith(
      fontSize: (baseStyle.fontSize ?? 14) * scaleFactor,
    );
  }

  /// Applique un fade pour le texte désactivé
  static TextStyle disabled(TextStyle style) {
    return style.copyWith(
      color: style.color?.withValues(alpha: 0.38),
    );
  }

  /// Applique l'emphase pour le texte important
  static TextStyle emphasis(TextStyle style) {
    return style.copyWith(
      fontWeight: FontWeight.w600,
      color: AppColors.primary,
    );
  }
}
