/// Application configuration and constants
/// Centralizes all app-wide configuration
library;

import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  // Supabase Configuration
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: kDebugMode ? 'http://localhost:54321' : '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: kDebugMode
        ? 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0'
        : '',
  );

  // AI Service Configuration
  static const String aiServiceUrl = String.fromEnvironment(
    'OASIS_AI_BASE_URL',
    defaultValue: 'http://localhost:8085',
  );

  // App Information
  static const String appName = 'Oasis';
  static const String appVersion = '2026.1.0';
  static const String brandName = String.fromEnvironment(
    'OASIS_BRAND_NAME',
    defaultValue: 'Oasis SaaS Platform',
  );

  // Feature Flags
  static const bool enableAI = bool.fromEnvironment(
    'ENABLE_AI',
    defaultValue: false,
  );

  static const bool enableAnalytics = bool.fromEnvironment(
    'ENABLE_ANALYTICS',
    defaultValue: false,
  );

  static const bool enableSentry = bool.fromEnvironment(
    'ENABLE_SENTRY',
    defaultValue: false,
  );

  // API Configuration
  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;

  // Pagination
  static const int defaultPageSize = 50;
  static const int maxPageSize = 100;

  // Validation
  static const int minPasswordLength = 8;
  static const int maxFileUploadSizeMB = 10;

  // URLs
  static const String termsUrl = '/legal/terms';
  static const String privacyUrl = '/legal/privacy';
  static const String supportEmail = 'support@oasis.app';

  // Environment
  static bool get isProduction => !kDebugMode;
  static bool get isDevelopment => kDebugMode;
  static bool get isWeb => kIsWeb;
}
