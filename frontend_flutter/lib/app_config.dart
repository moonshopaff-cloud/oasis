import 'package:oasis/config/config.dart';

class AppConfig {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: OASIS_SUPABASE_URL,
  );

  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: OASIS_SUPABASE_ANON_KEY,
  );

  static const brandName = String.fromEnvironment(
    'OASIS_BRAND_NAME',
    defaultValue: OASIS_BRAND_NAME,
  );

  static const sentryDsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: '', // Empty in dev, set via GitHub secrets in prod
  );

  static const environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );
}
