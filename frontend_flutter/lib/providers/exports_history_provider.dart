import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final exportsHistoryProvider = FutureProvider<List<ExportHistory>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const [];

  if (SupabaseService.isSimulated) {
    return [
      ExportHistory(
          type: 'clients',
          status: 'completed',
          createdAt: DateTime.now().subtract(const Duration(hours: 2))),
      ExportHistory(
          type: 'products',
          status: 'pending',
          createdAt: DateTime.now().subtract(const Duration(days: 1))),
    ];
  }

  final client = SupabaseService.clientOrNull;
  if (client == null || auth.orgId == null) return const [];

  final response = await client
      .from('exports_log')
      .select('export_type, status, created_at')
      .eq('org_id', auth.orgId!)
      .order('created_at', ascending: false);

  return SupabaseService.dataList(response)
      .map(ExportHistory.fromJson)
      .toList();
});

class ExportHistory {
  ExportHistory({
    required this.type,
    required this.status,
    required this.createdAt,
  });

  final String type;
  final String status;
  final DateTime createdAt;

  factory ExportHistory.fromJson(Map<String, dynamic> json) {
    return ExportHistory(
      type: json['export_type'] as String? ?? 'unknown',
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
