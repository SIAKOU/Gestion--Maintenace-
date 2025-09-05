// lib/core/theme/colors.dart

import 'package:flutter/material.dart';

/// Couleurs de l'application
class AppColors {
  // Couleurs primaires - Thème clair
  static const Color primary = Color(0xFF1976D2); // Bleu Material
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFBBDEFB);
  static const Color onPrimaryContainer = Color(0xFF0D47A1);

  // Couleurs secondaires - Thème clair
  static const Color secondary = Color(0xFFFF9800); // Orange Material
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFFE0B2);
  static const Color onSecondaryContainer = Color(0xFFE65100);

  // Couleurs de surface - Thème clair
  static const Color surface = Color(0xFFFFFBFE);
  static const Color onSurface = Color(0xFF1C1B1F);
  static const Color surfaceVariant = Color(0xFFE7E0EC);
  static const Color onSurfaceVariant = Color(0xFF49454F);
  static const Color surfaceTint = primary;

  // Couleurs d'arrière-plan - Thème clair
  static const Color background = Color(0xFFFEFBFF);
  static const Color onBackground = Color(0xFF1C1B1F);

  // Couleurs d'erreur - Thème clair
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Couleurs inverses - Thème clair
  static const Color inverseSurface = Color(0xFF313033);
  static const Color inverseOnSurface = Color(0xFFF4EFF4);
  static const Color inversePrimary = Color(0xFF90CAF9);

  // Couleurs d'outline et scrim
  static const Color outline = Color(0xFF79747E);
  static const Color outlineVariant = Color(0xFFCAC4D0);
  static const Color scrim = Color(0xFF000000);
  static const Color shadow = Color(0xFF000000);

  // Couleurs primaires - Thème sombre
  static const Color primaryDark = Color(0xFF90CAF9);
  static const Color onPrimaryDark = Color(0xFF003258);
  static const Color primaryContainerDark = Color(0xFF004881);
  static const Color onPrimaryContainerDark = Color(0xFFD1E4FF);

  // Couleurs secondaires - Thème sombre
  static const Color secondaryDark = Color(0xFFFFB74D);
  static const Color onSecondaryDark = Color(0xFF663C00);
  static const Color secondaryContainerDark = Color(0xFF8F5300);
  static const Color onSecondaryContainerDark = Color(0xFFFFDCC1);

  // Couleurs de surface - Thème sombre
  static const Color surfaceDark = Color(0xFF1C1B1F);
  static const Color onSurfaceDark = Color(0xFFE6E1E5);
  static const Color surfaceVariantDark = Color(0xFF49454F);
  static const Color onSurfaceVariantDark = Color(0xFFCAC4D0);

  // Couleurs d'arrière-plan - Thème sombre
  static const Color backgroundDark = Color(0xFF1C1B1F);
  static const Color onBackgroundDark = Color(0xFFE6E1E5);

  // Couleurs d'erreur - Thème sombre
  static const Color errorDark = Color(0xFFFFB4AB);
  static const Color onErrorDark = Color(0xFF690005);
  static const Color errorContainerDark = Color(0xFF93000A);
  static const Color onErrorContainerDark = Color(0xFFFFDAD6);

  // Couleurs inverses - Thème sombre
  static const Color inverseSurfaceDark = Color(0xFFE6E1E5);
  static const Color inverseOnSurfaceDark = Color(0xFF313033);
  static const Color inversePrimaryDark = Color(0xFF1976D2);

  // Couleurs d'outline et scrim - Thème sombre
  static const Color outlineDark = Color(0xFF938F99);
  static const Color outlineVariantDark = Color(0xFF49454F);

  // Couleurs spécialisées pour l'application de maintenance
  
  // Couleurs de statut générales
  static const Color success = Color(0xFF4CAF50); // Vert
  static const Color info = Color(0xFF2196F3); // Bleu info
  static const Color warning = Color(0xFFFF9800); // Orange
  
  // Statuts des machines
  static const Color statusOperational = Color(0xFF4CAF50); // Vert
  static const Color statusMaintenance = Color(0xFFFF9800); // Orange
  static const Color statusOutOfOrder = Color(0xFFF44336); // Rouge
  static const Color statusStandby = Color(0xFF9E9E9E); // Gris

  // Couleurs pour les types de maintenance
  static const Color preventiveMaintenance = Color(0xFF2196F3); // Bleu
  static const Color correctiveMaintenance = Color(0xFFFF5722); // Rouge orangé
  static const Color predictiveMaintenance = Color(0xFF9C27B0); // Violet

  // Couleurs pour les priorités
  static const Color priorityCritical = Color(0xFFD32F2F); // Rouge foncé
  static const Color priorityHigh = Color(0xFFFF5722); // Orange rouge
  static const Color priorityMedium = Color(0xFFFF9800); // Orange
  static const Color priorityLow = Color(0xFF4CAF50); // Vert

  // Couleurs d'état des tâches
  static const Color taskPending = Color(0xFFFFB74D); // Orange clair
  static const Color taskInProgress = Color(0xFF42A5F5); // Bleu clair
  static const Color taskCompleted = Color(0xFF66BB6A); // Vert clair
  static const Color taskOverdue = Color(0xFFEF5350); // Rouge clair
  static const Color taskCancelled = Color(0xFFBDBDBD); // Gris

  // Couleurs pour les graphiques
  static const List<Color> chartColors = [
    Color(0xFF1976D2), // Bleu
    Color(0xFFFF9800), // Orange
    Color(0xFF4CAF50), // Vert
    Color(0xFFF44336), // Rouge
    Color(0xFF9C27B0), // Violet
    Color(0xFF00BCD4), // Cyan
    Color(0xFFFFEB3B), // Jaune
    Color(0xFF795548), // Marron
  ];

  // Couleurs de gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1976D2),
      Color(0xFF42A5F5),
    ],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFF9800),
      Color(0xFFFFB74D),
    ],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4CAF50),
      Color(0xFF66BB6A),
    ],
  );

  static const LinearGradient errorGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF44336),
      Color(0xFFEF5350),
    ],
  );

  // Couleurs grises pour les interfaces
  static const Color gray50 = Color(0xFFFAFAFA);
  static const Color gray100 = Color(0xFFF5F5F5);
  static const Color gray200 = Color(0xFFEEEEEE);
  static const Color gray300 = Color(0xFFE0E0E0);
  static const Color gray400 = Color(0xFFBDBDBD);
  static const Color gray500 = Color(0xFF9E9E9E);
  static const Color gray600 = Color(0xFF757575);
  static const Color gray700 = Color(0xFF616161);
  static const Color gray800 = Color(0xFF424242);
  static const Color gray900 = Color(0xFF212121);

  // Couleurs avec opacité pour les overlays
  static Color get overlay => Colors.black.withValues(alpha: 0.5);
  static Color get shimmer => Colors.grey.shade300;
  static Color get shimmerDark => Colors.grey.shade700;

  // Méthodes utilitaires
  
  /// Obtient la couleur de statut appropriée
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'operationnelle':
      case 'operational':
        return statusOperational;
      case 'maintenance':
        return statusMaintenance;
      case 'panne':
      case 'out_of_order':
        return statusOutOfOrder;
      case 'attente':
      case 'standby':
        return statusStandby;
      default:
        return statusStandby;
    }
  }

  /// Obtient la couleur de priorité appropriée
  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'critique':
      case 'critical':
        return priorityCritical;
      case 'haute':
      case 'high':
        return priorityHigh;
      case 'moyenne':
      case 'medium':
        return priorityMedium;
      case 'basse':
      case 'low':
        return priorityLow;
      default:
        return priorityMedium;
    }
  }

  /// Obtient la couleur de type de maintenance appropriée
  static Color getMaintenanceTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'preventive':
      case 'préventive':
        return preventiveMaintenance;
      case 'corrective':
      return correctiveMaintenance;
      case 'predictive':
      case 'prédictive':
        return predictiveMaintenance;
      default:
        return preventiveMaintenance;
    }
  }

  /// Obtient la couleur d'état de tâche appropriée
  static Color getTaskStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'en_attente':
        return taskPending;
      case 'in_progress':
      case 'en_cours':
        return taskInProgress;
      case 'completed':
      case 'terminé':
        return taskCompleted;
      case 'overdue':
      case 'en_retard':
        return taskOverdue;
      case 'cancelled':
      case 'annulé':
        return taskCancelled;
      default:
        return taskPending;
    }
  }
}
