import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/core/config/app_config.dart';

void main() {
  test('AppConfig exposes default metadata', () {
    expect(AppConfig.appName, 'Oasis');
    expect(AppConfig.appVersion, '2026.1.0');
    expect(AppConfig.supportEmail, 'support@oasis.app');
    expect(AppConfig.apiTimeout, const Duration(seconds: 30));
  });

  test('AppConfig environment helpers reflect kDebugMode', () {
    if (kDebugMode) {
      expect(AppConfig.isDevelopment, isTrue);
      expect(AppConfig.isProduction, isFalse);
    } else {
      expect(AppConfig.isDevelopment, isFalse);
      expect(AppConfig.isProduction, isTrue);
    }
  });

  test('AppConfig defaults keep URLs populated in debug', () {
    if (kDebugMode) {
      expect(AppConfig.supabaseUrl, isNotEmpty);
      expect(AppConfig.supabaseAnonKey, isNotEmpty);
    }
  });
}
