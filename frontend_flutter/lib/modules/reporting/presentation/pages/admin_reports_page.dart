import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/reporting/data/repositories/supabase_reporting_repository.dart';
import 'package:oasis/modules/reporting/domain/entities/kpi.dart';
import 'package:oasis/services/supabase_service.dart';

final reportingRepositoryProvider = Provider((ref) => SupabaseReportingRepository());

final selectedPeriodProvider = StateProvider<int>((ref) => 3); // months

final kpisProvider = FutureProvider.autoDispose((ref) async {
  final repo = ref.watch(reportingRepositoryProvider);
  final months = ref.watch(selectedPeriodProvider);
  final user = SupabaseService.client.auth.currentUser;
  if (user == null) return <Kpi>[];

  final orgId = user.userMetadata?['org_id'] as String? ?? '';
  if (orgId.isEmpty) return <Kpi>[];

  final endDate = DateTime.now();
  final startDate = endDate.subtract(Duration(days: months * 30));

  return await repo.getKpis(orgId, startDate, endDate);
});

final salesByMonthProvider = FutureProvider.autoDispose((ref) async {
  final repo = ref.watch(reportingRepositoryProvider);
  final months = ref.watch(selectedPeriodProvider);
  final user = SupabaseService.client.auth.currentUser;
  if (user == null) return <SalesByMonth>[];

  final orgId = user.userMetadata?['org_id'] as String? ?? '';
  if (orgId.isEmpty) return <SalesByMonth>[];

  return await repo.getSalesByMonth(orgId, months);
});

class AdminReportsPage extends ConsumerWidget {
  const AdminReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPeriod = ref.watch(selectedPeriodProvider);
    final kpisAsync = ref.watch(kpisProvider);
    final salesAsync = ref.watch(salesByMonthProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        actions: [
          DropdownButton<int>(
            value: selectedPeriod,
            items: const [
              DropdownMenuItem(value: 1, child: Text('Last Month')),
              DropdownMenuItem(value: 3, child: Text('Last 3 Months')),
              DropdownMenuItem(value: 6, child: Text('Last 6 Months')),
              DropdownMenuItem(value: 12, child: Text('Last Year')),
            ],
            onChanged: (value) {
              if (value != null) {
                ref.read(selectedPeriodProvider.notifier).state = value;
              }
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Key Metrics',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            kpisAsync.when(
              data: (kpis) => _buildKpiCards(kpis),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 32),
            const Text(
              'Sales Trend',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            salesAsync.when(
              data: (sales) => _buildSalesChart(sales),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCards(List<Kpi> kpis) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2,
      ),
      itemCount: kpis.length,
      itemBuilder: (context, index) {
        final kpi = kpis[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  kpi.label,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Text(
                  '${kpi.value.toStringAsFixed(kpi.unit == '%' ? 1 : 0)}${kpi.unit}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (kpi.trend != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        kpi.isPositive ? Icons.trending_up : Icons.trending_down,
                        size: 16,
                        color: kpi.isPositive ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        kpi.trend!,
                        style: TextStyle(
                          fontSize: 12,
                          color: kpi.isPositive ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSalesChart(List<SalesByMonth> sales) {
    if (sales.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('No sales data available')),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 300,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: true),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() >= 0 && value.toInt() < sales.length) {
                        final month = sales[value.toInt()].month;
                        return Text('${month.month}/${month.year % 100}');
                      }
                      return const Text('');
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: true),
              lineBarsData: [
                LineChartBarData(
                  spots: sales.asMap().entries.map((e) {
                    return FlSpot(e.key.toDouble(), e.value.totalAmount);
                  }).toList(),
                  isCurved: true,
                  color: Colors.blue,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
