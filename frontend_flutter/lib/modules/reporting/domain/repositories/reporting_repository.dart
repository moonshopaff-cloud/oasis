import '../entities/kpi.dart';

/// Reporting repository interface
abstract class ReportingRepository {
  Future<List<Kpi>> getKpis(String orgId, DateTime startDate, DateTime endDate);
  Future<List<SalesByMonth>> getSalesByMonth(String orgId, int months);
  Future<List<ClientActivity>> getClientsActivity(String orgId, int months);
  Future<List<TopProduct>> getTopProducts(String orgId, DateTime startDate, DateTime endDate, {int limit = 10});
  Future<List<IaUsageSummary>> getIaUsageSummary(String orgId, DateTime startDate, DateTime endDate);
  Future<String> exportReport(String orgId, String type, DateTime startDate, DateTime endDate, String format);
}
