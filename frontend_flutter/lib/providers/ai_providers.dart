import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/oasis_ai_client.dart';

final oasisAIClientProvider = Provider<OasisAIClient>((ref) => OasisAIClient());

final aiHealthProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.read(oasisAIClientProvider).health();
});

final aiModulesProvider = FutureProvider<List<String>>((ref) async {
  return ref.read(oasisAIClientProvider).modules();
});

final aiLicenseStatusProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, companyId) async {
  return ref.read(oasisAIClientProvider).licenseStatus(companyId);
});

// Watchdog
final watchdogHealthProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.read(oasisAIClientProvider).watchdogHealth();
});

final watchdogReportProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.read(oasisAIClientProvider).watchdogReport();
});
