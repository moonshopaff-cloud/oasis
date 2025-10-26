import 'package:oasis/modules/reporting/domain/entities/kpi.dart';
import 'package:oasis/modules/reporting/domain/repositories/reporting_repository.dart';
import 'package:oasis/services/supabase_service.dart';

class SupabaseReportingRepository implements ReportingRepository {
  final client = SupabaseService.client;

  @override
  Future<List<Kpi>> getKpis(String orgId, DateTime startDate, DateTime endDate) async {
    // Fetch key metrics
    final invoicesData = await client
        .from('invoices')
        .select()
        .eq('org_id', orgId)
        .gte('created_at', startDate.toIso8601String())
        .lte('created_at', endDate.toIso8601String());

    final invoices = List<Map<String, dynamic>>.from(invoicesData);
    final totalRevenue = invoices.fold<double>(0, (sum, inv) => sum + (inv['total'] as num? ?? 0).toDouble());
    final paidInvoices = invoices.where((inv) => inv['status'] == 'paid').length;

    return [
      Kpi(
        key: 'revenue',
        label: 'Total Revenue',
        value: totalRevenue,
        unit: '€',
        trend: 'up',
      ),
      Kpi(
        key: 'invoices',
        label: 'Total Invoices',
        value: invoices.length.toDouble(),
        unit: '',
        trend: 'stable',
      ),
      Kpi(
        key: 'paid_ratio',
        label: 'Payment Rate',
        value: invoices.isEmpty ? 0 : (paidInvoices / invoices.length * 100),
        unit: '%',
        trend: 'up',
      ),
    ];
  }

  @override
  Future<List<SalesByMonth>> getSalesByMonth(String orgId, int months) async {
    final startDate = DateTime.now().subtract(Duration(days: months * 30));

    final data = await client
        .from('v_sales_by_month')
        .select()
        .eq('org_id', orgId)
        .gte('month', startDate.toIso8601String())
        .order('month', ascending: true);

    return (data as List).map((row) {
      return SalesByMonth(
        month: DateTime.parse(row['month'] as String),
        totalInvoices: row['total_invoices'] as int,
        totalAmount: (row['total_amount'] as num? ?? 0).toDouble(),
        paidRatio: (row['paid_ratio'] as num? ?? 0).toDouble(),
      );
    }).toList();
  }

  @override
  Future<List<ClientActivity>> getClientsActivity(String orgId, int months) async {
    final startDate = DateTime.now().subtract(Duration(days: months * 30));

    final data = await client
        .from('v_clients_activity')
        .select()
        .eq('org_id', orgId)
        .gte('period', startDate.toIso8601String())
        .order('period', ascending: true);

    return (data as List).map((row) {
      return ClientActivity(
        period: DateTime.parse(row['period'] as String),
        newClients: row['new_clients'] as int,
        activeClients: row['active_clients'] as int? ?? 0,
      );
    }).toList();
  }

  @override
  Future<List<TopProduct>> getTopProducts(
    String orgId,
    DateTime startDate,
    DateTime endDate, {
    int limit = 10,
  }) async {
    final data = await client
        .from('v_products_top')
        .select()
        .eq('org_id', orgId)
        .gte('period', startDate.toIso8601String())
        .lte('period', endDate.toIso8601String())
        .order('amount', ascending: false)
        .limit(limit);

    return (data as List).map((row) {
      return TopProduct(
        productId: row['product_id'] as String,
        productName: row['product_name'] as String,
        qtySold: (row['qty_sold'] as num? ?? 0).toDouble(),
        amount: (row['amount'] as num? ?? 0).toDouble(),
      );
    }).toList();
  }

  @override
  Future<List<IaUsageSummary>> getIaUsageSummary(
    String orgId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final data = await client
        .from('v_ia_usage_summary')
        .select()
        .eq('org_id', orgId)
        .gte('period', startDate.toIso8601String())
        .lte('period', endDate.toIso8601String())
        .order('total_cost_cents', ascending: false);

    return (data as List).map((row) {
      return IaUsageSummary(
        module: row['module'] as String,
        totalRequests: row['total_requests'] as int,
        totalTokens: row['total_tokens'] as int? ?? 0,
        totalCostCents: (row['total_cost_cents'] as num? ?? 0).toDouble(),
        avgDurationMs: (row['avg_duration_ms'] as num? ?? 0).toDouble(),
      );
    }).toList();
  }

  @override
  Future<String> exportReport(
    String orgId,
    String type,
    DateTime startDate,
    DateTime endDate,
    String format,
  ) async {
    // Call Edge Function for export
    final response = await client.functions.invoke('export_report', body: {
      'orgId': orgId,
      'type': type,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'format': format,
    });

    return response.data['url'] as String;
  }
}
