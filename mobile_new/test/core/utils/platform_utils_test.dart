// test/core/utils/platform_utils_test.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maintenance_pro/core/utils/platform_utils.dart';

void main() {
  group('PlatformUtils', () {
    test('should detect platform correctly', () {
      // En mode test, une plateforme devrait être détectée
      final detectedPlatforms = [
        PlatformUtils.isAndroid,
        PlatformUtils.isIOS,
        PlatformUtils.isMacOS,
        PlatformUtils.isWindows,
        PlatformUtils.isLinux,
      ];
      // Au moins une plateforme devrait être détectée (ou aucune si Web)
      expect(detectedPlatforms.any((p) => p) || kIsWeb, isTrue);
    });

    test('should return correct operating system', () {
      final os = PlatformUtils.operatingSystem;
      expect(os, isNotEmpty);
      // En mode test, cela peut retourner n'importe quel OS
      expect(['linux', 'windows', 'macos', 'android', 'ios', 'web', 'unknown'], contains(os));
    });

    test('should detect mobile vs desktop correctly', () {
      final isMobile = PlatformUtils.isMobile;
      final isDesktop = PlatformUtils.isDesktop;
      
      // isMobile et isDesktop ne peuvent pas être vrais en même temps
      expect(isMobile && isDesktop, isFalse);
    });

    test('should return platform information map', () {
      final info = PlatformUtils.getPlatformInfo();
      
      expect(info, isA<Map<String, dynamic>>());
      expect(info.containsKey('isWeb'), isTrue);
      expect(info.containsKey('isAndroid'), isTrue);
      expect(info.containsKey('isIOS'), isTrue);
      expect(info.containsKey('operatingSystem'), isTrue);
      expect(info.containsKey('isDebugMode'), isTrue);
      
      // Vérifier que les valeurs sont des types attendus
      expect(info['isWeb'], isA<bool>());
      expect(info['operatingSystem'], isA<String>());
      expect(info['isDebugMode'], isA<bool>());
    });

    test('should handle platform detection safely', () {
      // Ces appels ne devraient pas lever d'exception même sur des plateformes non supportées
      expect(() => PlatformUtils.isAndroid, returnsNormally);
      expect(() => PlatformUtils.isIOS, returnsNormally);
      expect(() => PlatformUtils.operatingSystem, returnsNormally);
      expect(() => PlatformUtils.operatingSystemVersion, returnsNormally);
    });

    test('should detect web browser info when applicable', () {
      final browser = PlatformUtils.webBrowser;
      expect(browser, isA<String>());
      expect(browser.isNotEmpty, isTrue);
    });

    test('should print platform info without errors', () {
      // Cette méthode ne devrait pas lever d'exception
      expect(() => PlatformUtils.printPlatformInfo(), returnsNormally);
    });
  });
}
