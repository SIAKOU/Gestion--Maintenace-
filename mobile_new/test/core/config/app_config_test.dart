// test/core/config/app_config_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:maintenance_pro/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('should return valid API URL', () {
      final apiUrl = AppConfig.apiUrl;
      expect(apiUrl, isNotEmpty);
      expect(apiUrl, contains('http'));
      expect(apiUrl, endsWith('/api'));
    });

    test('should return valid base URL', () {
      final baseUrl = AppConfig.baseUrl;
      expect(baseUrl, isNotEmpty);
      expect(baseUrl, contains('http'));
    });

    test('should have valid timeout configurations', () {
      expect(AppConfig.connectTimeout.inSeconds, greaterThan(0));
      expect(AppConfig.receiveTimeout.inSeconds, greaterThan(0));
      expect(AppConfig.sendTimeout.inSeconds, greaterThan(0));
    });

    test('should have valid pagination settings', () {
      expect(AppConfig.defaultPageSize, greaterThan(0));
      expect(AppConfig.maxPageSize, greaterThanOrEqualTo(AppConfig.defaultPageSize));
    });

    test('should return platform name safely', () {
      final platformName = AppConfig.platformName;
      expect(platformName, isNotEmpty);
      // Devrait retourner un nom de plateforme valide
      expect(['web', 'android', 'ios', 'windows', 'macos', 'linux', 'unknown'], 
             contains(platformName));
    });

    test('should generate complete configuration map', () {
      final config = AppConfig.toMap();
      
      expect(config, isA<Map<String, dynamic>>());
      expect(config.containsKey('apiUrl'), isTrue);
      expect(config.containsKey('baseUrl'), isTrue);
      expect(config.containsKey('isProduction'), isTrue);
      expect(config.containsKey('isDevelopment'), isTrue);
      expect(config.containsKey('platform'), isTrue);
      
      // Vérifier les types
      expect(config['apiUrl'], isA<String>());
      expect(config['baseUrl'], isA<String>());
      expect(config['isProduction'], isA<bool>());
      expect(config['isDevelopment'], isA<bool>());
      expect(config['platform'], isA<String>());
    });

    test('should handle production vs development modes', () {
      final isProduction = AppConfig.isProduction;
      final isDevelopment = AppConfig.isDevelopment;
      
      // Un seul des deux devrait être vrai
      expect(isProduction && isDevelopment, isFalse);
      expect(isProduction || isDevelopment, isTrue);
    });

    test('should have valid file upload configuration', () {
      expect(AppConfig.maxFileSize, greaterThan(0));
      expect(AppConfig.allowedImageTypes, isNotEmpty);
      expect(AppConfig.allowedDocumentTypes, isNotEmpty);
      expect(AppConfig.allowedVideoTypes, isNotEmpty);
      
      // Vérifier que les extensions sont en minuscules
      for (final type in AppConfig.allowedImageTypes) {
        expect(type, equals(type.toLowerCase()));
      }
    });

    test('should have valid security configuration', () {
      expect(AppConfig.tokenValidityDuration.inHours, greaterThan(0));
      expect(AppConfig.tokenRefreshThreshold.inMinutes, greaterThan(0));
      expect(AppConfig.maxLoginAttempts, greaterThan(0));
      expect(AppConfig.lockoutDuration.inMinutes, greaterThan(0));
    });

    test('should print configuration without errors', () {
      // Cette méthode ne devrait pas lever d'exception
      expect(() => AppConfig.printConfig(), returnsNormally);
    });

    test('should have valid application information', () {
      expect(AppConfig.appName, isNotEmpty);
      expect(AppConfig.appVersion, isNotEmpty);
      expect(AppConfig.supportEmail, contains('@'));
    });

    test('should have valid URLs', () {
      expect(AppConfig.privacyPolicyUrl, startsWith('https://'));
      expect(AppConfig.termsOfServiceUrl, startsWith('https://'));
      expect(AppConfig.helpUrl, startsWith('https://'));
    });
  });
}
