// lib/core/config/app_config.dart

import 'package:flutter/foundation.dart';
import '../utils/logger.dart';
import '../utils/platform_utils.dart';

/// Configuration centralisée de l'application mobile
class AppConfig {
  // Configuration par défaut
  static const String _defaultApiUrl = 'http://localhost:5000/api';
  
  // Configuration selon la plateforme
  static String get apiUrl {
    // Priorité : Variable d'environnement > Configuration par plateforme > Défaut
    const String envApiUrl = String.fromEnvironment('API_URL');
    if (envApiUrl.isNotEmpty) {
      return envApiUrl;
    }
    
    // Configuration automatique selon la plateforme
    if (kIsWeb) {
      // Pour le web, utiliser localhost
      return _defaultApiUrl;
    } else {
      try {
        if (PlatformUtils.isAndroid) {
          // Pour l'émulateur Android, utiliser 10.0.2.2
          return 'http://10.0.2.2:5000/api';
        } else if (PlatformUtils.isIOS) {
          // Pour le simulateur iOS, utiliser localhost
          return 'http://localhost:5000/api';
        } else {
          // Pour les autres plateformes (desktop)
          return _defaultApiUrl;
        }
      } catch (e) {
        // Fallback pour le web ou autres erreurs
        return _defaultApiUrl;
      }
    }
  }
  
  /// URL de base pour les ressources statiques (images, fichiers)
  static String get baseUrl {
    return apiUrl.replaceAll('/api', '');
  }
  
  /// Configuration des timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 10);
  
  /// Configuration du cache
  static const Duration cacheValidDuration = Duration(hours: 1);
  static const int maxCacheSize = 100; // MB
  
  /// Configuration de la pagination par défaut
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  /// Configuration des logs
  static bool get enableLogging {
    const bool debugMode = bool.fromEnvironment('DEBUG');
    return debugMode || !isProduction;
  }
  
  /// Vérifie si on est en mode production
  static bool get isProduction {
    const String env = String.fromEnvironment('FLUTTER_ENV', defaultValue: 'development');
    return env == 'production';
  }
  
  /// Vérifie si on est en mode développement
  static bool get isDevelopment {
    return !isProduction;
  }
  
  /// Configuration de l'authentification
  static const Duration tokenValidityDuration = Duration(hours: 24);
  static const Duration tokenRefreshThreshold = Duration(minutes: 5);
  
  /// Configuration des notifications
  static const bool enablePushNotifications = true;
  static const bool enableLocalNotifications = true;
  
  /// Configuration de l'upload de fichiers
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];
  static const List<String> allowedDocumentTypes = ['pdf', 'doc', 'docx', 'txt'];
  static const List<String> allowedVideoTypes = ['mp4', 'avi', 'mov'];
  
  /// Configuration de l'interface utilisateur
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const double defaultBorderRadius = 12.0;
  static const double defaultElevation = 2.0;
  
  /// Informations de l'application
  static const String appName = 'Maintenance Pro';
  static const String appVersion = '1.0.0';
  static const String supportEmail = 'support@maintenancepro.com';
  
  /// URLs utiles
  static const String privacyPolicyUrl = 'https://maintenancepro.com/privacy';
  static const String termsOfServiceUrl = 'https://maintenancepro.com/terms';
  static const String helpUrl = 'https://maintenancepro.com/help';
  
  /// Configuration du mode hors ligne
  static const bool enableOfflineMode = true;
  static const Duration offlineDataRetention = Duration(days: 7);
  
  /// Configuration de la sécurité
  static const bool enableBiometricAuth = true;
  static const bool enablePinAuth = true;
  static const int maxLoginAttempts = 5;
  static const Duration lockoutDuration = Duration(minutes: 15);
  
  /// Méthode pour obtenir la plateforme courante
  static String get platformName {
    if (kIsWeb) {
      return 'web';
    } else {
      try {
        return PlatformUtils.operatingSystem;
      } catch (e) {
        return 'unknown';
      }
    }
  }
  
  /// Méthode pour obtenir la configuration complète sous forme de Map
  static Map<String, dynamic> toMap() {
    return {
      'apiUrl': apiUrl,
      'baseUrl': baseUrl,
      'isProduction': isProduction,
      'isDevelopment': isDevelopment,
      'enableLogging': enableLogging,
      'appName': appName,
      'appVersion': appVersion,
      'platform': platformName,
      'defaultPageSize': defaultPageSize,
      'maxFileSize': maxFileSize,
      'enableOfflineMode': enableOfflineMode,
    };
  }
  
  /// Méthode pour afficher la configuration (utile pour le debug)
  static void printConfig() {
    if (enableLogging) {
      Logger.info('Configuration de l\'application:', 'AppConfig');
      Logger.info('   API URL: $apiUrl', 'AppConfig');
      Logger.info('   Base URL: $baseUrl', 'AppConfig');
      Logger.info('   Environnement: ${isProduction ? 'Production' : 'Développement'}', 'AppConfig');
      Logger.info('   Plateforme: $platformName', 'AppConfig');
      Logger.info('   Logs activés: $enableLogging', 'AppConfig');
    }
  }
}
