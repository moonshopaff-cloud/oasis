import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;
  // Default to false (prefer real Supabase). Allow overriding at build/runtime
  // by passing --dart-define=FLUTTER_SIMULATE_SUPABASE=true when building for
  // local development without Supabase credentials.
  static bool _simulated =
      bool.fromEnvironment('FLUTTER_SIMULATE_SUPABASE', defaultValue: false);
  static SupabaseClient? _client;

  static bool get isSimulated => _simulated;

  static SupabaseClient? get clientOrNull => _client;

  static SupabaseClient get client {
    final instance = _client;
    if (instance == null) {
      throw StateError(
          'Supabase client is not initialized (simulation mode active)');
    }
    return instance;
  }

  static Future<void> init({
    required String url,
    required String anonKey,
  }) async {
    if (_initialized) return;

    final trimmedUrl = url.trim();
    final trimmedKey = anonKey.trim();
    final simulate = trimmedUrl.isEmpty ||
        trimmedKey.isEmpty ||
        trimmedUrl == 'demo' ||
        trimmedKey == 'demo';
    _simulated = simulate;
    debugPrint('[SupabaseService] Simulation mode: $_simulated '
        '(url="$trimmedUrl")');

    if (!simulate) {
      await Supabase.initialize(
        url: trimmedUrl,
        anonKey: trimmedKey,
        debug: false,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _client = Supabase.instance.client;
    }

    _initialized = true;
  }

  static List<Map<String, dynamic>> dataList(dynamic data) {
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return const [];
  }

  static Map<String, dynamic>? dataMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    return null;
  }

  @visibleForTesting
  static void injectClient(
    SupabaseClient client, {
    bool simulated = false,
  }) {
    _client = client;
    _simulated = simulated;
    _initialized = true;
  }

  @visibleForTesting
  static void resetForTesting() {
    _client = null;
    _initialized = false;
    _simulated = bool.fromEnvironment(
      'FLUTTER_SIMULATE_SUPABASE',
      defaultValue: false,
    );
  }
}
