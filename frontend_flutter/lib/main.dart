import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/app_config.dart';
import 'package:oasis/core/l10n/generated/app_localizations.dart';
import 'package:oasis/core/utils/logger.dart';
import 'package:oasis/router/app_router.dart';
import 'package:oasis/services/cache_service.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:oasis/theme/app_theme.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize cache service first (for offline support)
  await CacheService.init();

  await SupabaseService.init(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  // Initialize Sentry with Flutter integration
  await SentryFlutter.init(
    (options) {
      options.dsn = AppConfig.sentryDsn;
      options.environment = AppConfig.environment;
      options.tracesSampleRate = 1.0; // 100% of transactions for performance monitoring
      options.enableAutoSessionTracking = true;
      options.attachScreenshot = true;
      options.attachViewHierarchy = true;
      // Enable performance monitoring
      options.enableAutoPerformanceTracing = true;
      // Capture breadcrumbs
      options.maxBreadcrumbs = 100;
    },
    appRunner: () {
      // Initialize logger with remote logging to Supabase
      AppLogger.initWithRemoteLogging();

      runApp(const ProviderScope(child: OasisApp()));
    },
  );
}

class OasisApp extends ConsumerWidget {
  const OasisApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConfig.brandName,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      // Supported locales: French, English, Spanish
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Auto-detect user's locale from device/browser
      localeResolutionCallback: (locale, supportedLocales) {
        if (locale != null) {
          for (var supportedLocale in supportedLocales) {
            if (supportedLocale.languageCode == locale.languageCode) {
              return supportedLocale;
            }
          }
        }
        // Default to French
        return const Locale('fr');
      },
    );
  }
}
