import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final dashboardMetricsProvider = FutureProvider<DashboardMetrics>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return DashboardMetrics.empty();

  if (SupabaseService.isSimulated) {
    return const DashboardMetrics(
      revenue: 118,
      overdueInvoices: 1,
      pendingQuotes: 1,
      clientsCount: 2,
    );
  }

  final client = SupabaseService.clientOrNull;
  if (client == null || auth.orgId == null) return DashboardMetrics.empty();

  final invoicesResponse = SupabaseService.dataList(
    await client
        .from('documents')
        .select('total_ttc, status, due_at')
        .eq('org_id', auth.orgId!)
        .eq('doc_type', 'invoice')
        .order('issued_at', ascending: false)
        .limit(100),
  );

  final quotesResponse = SupabaseService.dataList(
    await client
        .from('documents')
        .select('status')
        .eq('org_id', auth.orgId!)
        .eq('doc_type', 'quote')
        .order('created_at', ascending: false)
        .limit(100),
  );

  final clientsResponse = SupabaseService.dataList(
    await client.from('clients').select('id').eq('org_id', auth.orgId!),
  );

  final totalRevenue = invoicesResponse
      .where((invoice) => invoice['status'] == 'paid')
      .fold<num>(
          0, (sum, invoice) => sum + (invoice['total_ttc'] as num? ?? 0));

  final overdueInvoices = invoicesResponse.where((invoice) {
    if (invoice['status'] == 'paid') return false;
    final dueAt = invoice['due_at'] as String?;
    if (dueAt == null) return false;
    return DateTime.tryParse(dueAt)?.isBefore(DateTime.now()) ?? false;
  }).length;

  final pendingQuotes =
      quotesResponse.where((quote) => quote['status'] == 'draft').length;

  return DashboardMetrics(
    revenue: totalRevenue.toDouble(),
    overdueInvoices: overdueInvoices,
    pendingQuotes: pendingQuotes,
    clientsCount: clientsResponse.length,
  );
});

class DashboardMetrics {
  const DashboardMetrics({
    required this.revenue,
    required this.overdueInvoices,
    required this.pendingQuotes,
    required this.clientsCount,
  });

  final double revenue;
  final int overdueInvoices;
  final int pendingQuotes;
  final int clientsCount;

  factory DashboardMetrics.empty() => const DashboardMetrics(
        revenue: 0,
        overdueInvoices: 0,
        pendingQuotes: 0,
        clientsCount: 0,
      );
}
