// lib/core/utils/platform_utils.dart

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
/// Utilitaire pour la gestion des plateformes compatible avec le Web
/// Utilise kIsWeb et d'autres flags Flutter pour détecter les plateformes
class PlatformUtils {
  
  /// Vérifie si on est sur Android
  static bool get isAndroid {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android;
  }

  /// Vérifie si on est sur iOS
  static bool get isIOS {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Vérifie si on est sur macOS
  static bool get isMacOS {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.macOS;
  }

  /// Vérifie si on est sur Windows
  static bool get isWindows {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.windows;
  }

  /// Vérifie si on est sur Linux
  static bool get isLinux {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.linux;
  }

  /// Vérifie si on est sur une plateforme mobile (Android ou iOS)
  static bool get isMobile {
    return isAndroid || isIOS;
  }

  /// Vérifie si on est sur une plateforme desktop (Windows, macOS, Linux)
  static bool get isDesktop {
    return isWindows || isMacOS || isLinux;
  }

  /// Retourne le nom du système d'exploitation
  static String get operatingSystem {
    if (kIsWeb) return 'web';
    if (isAndroid) return 'android';
    if (isIOS) return 'ios';
    if (isMacOS) return 'macos';
    if (isWindows) return 'windows';
    if (isLinux) return 'linux';
    return 'unknown';
  }

  /// Retourne la version du système d'exploitation
  static String get operatingSystemVersion {
    if (kIsWeb) return 'web';
    // Pour les tests et Web, on retourne une version générique
    return 'unknown';
  }

  /// Retourne des informations détaillées sur la plateforme
  static Map<String, dynamic> getPlatformInfo() {
    return {
      'isWeb': kIsWeb,
      'isAndroid': isAndroid,
      'isIOS': isIOS,
      'isMacOS': isMacOS,
      'isWindows': isWindows,
      'isLinux': isLinux,
      'isMobile': isMobile,
      'isDesktop': isDesktop,
      'operatingSystem': operatingSystem,
      'operatingSystemVersion': operatingSystemVersion,
      'isDebugMode': kDebugMode,
      'isProfileMode': kProfileMode,
      'isReleaseMode': kReleaseMode,
      'targetPlatform': defaultTargetPlatform.toString(),
    };
  }

  /// Détecte le navigateur sur Web
  static String get webBrowser {
    if (!kIsWeb) return 'not-web';
    
    if (kDebugMode) {
      return 'debug-browser';
    }
    
    return 'web-browser';
  }

  /// Méthode pour diagnostiquer les problèmes de plateforme
  static void printPlatformInfo() {
    if (kDebugMode) {
      final logger = Logger();
      logger.d('=== PLATFORM INFORMATION ===');
      final info = getPlatformInfo();
      info.forEach((key, value) {
        logger.d('$key: $value');
      });
      logger.d('===========================');
    }
  }
}
