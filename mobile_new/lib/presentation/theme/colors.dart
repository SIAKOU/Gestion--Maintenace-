// lib/theme/colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Couleurs primaires
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFF3B82F6);
  
  // Couleurs d'accent
  static const Color secondary = Color(0xFF10B981);
  static const Color secondaryDark = Color(0xFF059669);
  static const Color secondaryLight = Color(0xFF34D399);
  
  // Couleurs d'état
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  // Couleurs neutres
  static const Color black = Color(0xFF111827);
  static const Color gray900 = Color(0xFF1F2937);
  static const Color gray800 = Color(0xFF374151);
  static const Color gray700 = Color(0xFF4B5563);
  static const Color gray600 = Color(0xFF6B7280);
  static const Color gray500 = Color(0xFF9CA3AF);
  static const Color gray400 = Color(0xFFD1D5DB);
  static const Color gray300 = Color(0xFFE5E7EB);
  static const Color gray200 = Color(0xFFF3F4F6);
  static const Color gray100 = Color(0xFFF9FAFB);
  static const Color white = Color(0xFFFFFFFF);
  
  // Couleurs sémantiques
  static const Color background = white;
  static const Color surface = gray100;
  static const Color onPrimary = white;
  static const Color onSecondary = white;
  static const Color onBackground = gray900;
  static const Color onSurface = gray800;
  static const Color onError = white;
  
  // Couleurs spécifiques à l'application
  static const Color maintenance = Color(0xFF8B5CF6);
  static const Color repair = Color(0xFFF97316);
  static const Color inspection = Color(0xFF06B6D4);
  static const Color installation = Color(0xFF84CC16);
  
  // Couleurs de statut des machines
  static const Color operational = success;
  static const Color maintenanceStatus = warning;
  static const Color breakdown = error;
  static const Color retired = gray500;
  
  // Couleurs de priorité
  static const Color lowPriority = success;
  static const Color mediumPriority = warning;
  static const Color highPriority = Color(0xFFF97316);
  static const Color criticalPriority = error;
  
  // Dégradés
  static LinearGradient primaryGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );
  
  static LinearGradient secondaryGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, secondaryDark],
  );
  
  // Méthode utilitaire pour obtenir la couleur de priorité
  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'low':
        return lowPriority;
      case 'medium':
        return mediumPriority;
      case 'high':
        return highPriority;
      case 'critical':
        return criticalPriority;
      default:
        return mediumPriority;
    }
  }
  
  // Méthode utilitaire pour obtenir la couleur de statut de machine
  static Color getMachineStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'operational':
        return operational;
      case 'maintenance':
        return maintenanceStatus;
      case 'breakdown':
        return breakdown;
      case 'retired':
        return retired;
      default:
        return gray500;
    }
  }
  
  // Méthode utilitaire pour obtenir la couleur de type de travail
  static Color getWorkTypeColor(String workType) {
    switch (workType.toLowerCase()) {
      case 'maintenance':
        return maintenance;
      case 'repair':
        return repair;
      case 'inspection':
        return inspection;
      case 'installation':
        return installation;
      default:
        return primary;
    }
  }
}
