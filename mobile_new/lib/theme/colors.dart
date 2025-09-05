import 'package:flutter/material.dart';

class AppColors {
  // Couleurs principales
  static const Color primary = Color(0xFF1976D2);
  static const Color primaryVariant = Color(0xFF1565C0);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color primaryLight = Color(0xFF42A5F5);
  static const Color secondary = Color(0xFF03DAC6);
  static const Color secondaryVariant = Color(0xFF018786);
  static const Color secondaryDark = Color(0xFF00695C);
  static const Color secondaryLight = Color(0xFF4DB6AC);

  // Couleurs de surface
  static const Color surface = Color(0xFFFFFBFE);
  static const Color background = Color(0xFFFFFBFE);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSecondary = Color(0xFF000000);
  static const Color onSurface = Color(0xFF1C1B1F);
  static const Color onBackground = Color(0xFF1C1B1F);
  static const Color onError = Color(0xFFFFFFFF);

  // Couleurs d'état
  static const Color error = Color(0xFFB00020);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // Couleurs grises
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

  // Couleurs transparentes
  static const Color transparent = Colors.transparent;
  static const Color black12 = Colors.black12;
  static const Color black26 = Colors.black26;
  static const Color black38 = Colors.black38;
  static const Color black45 = Colors.black45;
  static const Color black54 = Colors.black54;
  static const Color black87 = Colors.black87;

  // Couleurs pour les statuts de rapport
  static const Color statusDraft = Color(0xFF757575);
  static const Color statusSubmitted = Color(0xFF2196F3);
  static const Color statusApproved = Color(0xFF4CAF50);
  static const Color statusRejected = Color(0xFFB00020);
  static const Color statusArchived = Color(0xFF9E9E9E);

  // Couleurs pour les priorités
  static const Color priorityLow = Color(0xFF4CAF50);
  static const Color priorityMedium = Color(0xFFFF9800);
  static const Color priorityHigh = Color(0xFFB00020);
  static const Color priorityCritical = Color(0xFF9C27B0);

  // Couleurs additionnelles
  static const Color white = Color(0xFFFFFFFF);

  // Méthodes utilitaires pour les couleurs
  static Color getMachineStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'operational':
        return success;
      case 'maintenance':
      case 'pending':
        return warning;
      case 'inactive':
      case 'broken':
      case 'down':
        return error;
      default:
        return gray500;
    }
  }

  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'low':
      case 'faible':
        return priorityLow;
      case 'medium':
      case 'moyen':
      case 'moyenne':
        return priorityMedium;
      case 'high':
      case 'élevé':
      case 'elevé':
      case 'haute':
        return priorityHigh;
      case 'critical':
      case 'critique':
        return priorityCritical;
      default:
        return gray500;
    }
  }

  static Color getWorkTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'préventive':
      case 'preventive':
      case 'preventative':
        return info;
      case 'corrective':
      case 'repair':
      case 'réparation':
        return warning;
      case 'emergency':
      case 'urgence':
      case 'urgent':
        return error;
      case 'inspection':
      case 'contrôle':
      case 'control':
        return success;
      default:
        return gray500;
    }
  }

  AppColors._();
}
