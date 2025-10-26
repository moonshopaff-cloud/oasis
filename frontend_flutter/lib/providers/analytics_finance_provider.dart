import 'package:flutter_riverpod/flutter_riverpod.dart';

class MonthlyRevenuePoint {
  final int month; // 1..12
  final double revenue; // EUR
  const MonthlyRevenuePoint(this.month, this.revenue);
}

final monthlyRevenueProvider =
    FutureProvider<List<MonthlyRevenuePoint>>((ref) async {
  // TODO: Replace with real data from billing when backend is ready
  // Mock data: last 12 months
  final now = DateTime.now();
  final base = DateTime(now.year, now.month - 11, 1);
  final points = <MonthlyRevenuePoint>[];
  for (var i = 0; i < 12; i++) {
    final m = DateTime(base.year, base.month + i, 1);
    // simple mock pattern with slight growth and seasonality
    final val = 1500 + i * 200 + (i % 3) * 120;
    points.add(MonthlyRevenuePoint(m.month, val.toDouble()));
  }
  await Future<void>.delayed(const Duration(milliseconds: 180));
  return points;
});
