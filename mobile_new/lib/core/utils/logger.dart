// lib/core/utils/logger.dart
import 'dart:developer' as dev;

/// Niveaux de log
enum LogLevel {
  debug,
  info,
  warning,
  error,
}

/// Service de logging centralisé pour remplacer les appels print
class Logger {
  static bool _isDebugMode = true; // Peut être configuré selon l'environnement
  
  /// Configure le mode debug
  static void setDebugMode(bool isDebug) {
    _isDebugMode = isDebug;
  }
  
  /// Log de niveau debug
  static void debug(String message, [String? tag]) {
    if (_isDebugMode) {
      _log(LogLevel.debug, message, tag);
    }
  }
  
  /// Log de niveau info
  static void info(String message, [String? tag]) {
    _log(LogLevel.info, message, tag);
  }
  
  /// Log de niveau warning
  static void warning(String message, [String? tag]) {
    _log(LogLevel.warning, message, tag);
  }
  
  /// Log de niveau error
  static void error(String message, [String? tag, Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.error, message, tag);
    if (error != null) {
      dev.log(
        'Error details: $error',
        name: tag ?? 'Logger',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
  
  /// Méthode privée pour logger
  static void _log(LogLevel level, String message, String? tag) {
    final String prefix = _getLevelPrefix(level);
    final String tagPrefix = tag != null ? '[$tag] ' : '';
    final String fullMessage = '$prefix $tagPrefix$message';
    
    // Utiliser dart:developer log au lieu de print
    dev.log(
      fullMessage,
      name: tag ?? 'Logger',
      level: _getLevelValue(level),
    );
  }
  
  /// Retourne le préfixe selon le niveau
  static String _getLevelPrefix(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return '🐛 DEBUG:';
      case LogLevel.info:
        return '📋 INFO:';
      case LogLevel.warning:
        return '⚠️  WARNING:';
      case LogLevel.error:
        return '❌ ERROR:';
    }
  }
  
  /// Retourne la valeur numérique du niveau pour dart:developer
  static int _getLevelValue(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return 500;
      case LogLevel.info:
        return 800;
      case LogLevel.warning:
        return 900;
      case LogLevel.error:
        return 1000;
    }
  }
}
