/// Key Performance Indicator entity
class Kpi {
  final String key;
  final String label;
  final double value;
  final String unit;
  final double? previousValue;
  final String? trend; // 'up', 'down', 'stable'

  const Kpi({
    required this.key,
    required this.label,
    required this.value,
    this.unit = '',
    this.previousValue,
    this.trend,
  });

  double? get changePercentage {
    if (previousValue == null || previousValue == 0) return null;
    return ((value - previousValue!) / previousValue!) * 100;
  }

  bool get isPositive => trend == 'up';
  bool get isNegative => trend == 'down';
}

/// Sales by month data point
class SalesByMonth {
  final DateTime month;
  final int totalInvoices;
  final double totalAmount;
  final double paidRatio;

  const SalesByMonth({
    required this.month,
    required this.totalInvoices,
    required this.totalAmount,
    required this.paidRatio,
  });
}

/// Client activity data
class ClientActivity {
  final DateTime period;
  final int newClients;
  final int activeClients;

  const ClientActivity({
    required this.period,
    required this.newClients,
    required this.activeClients,
  });
}

/// Top product data
class TopProduct {
  final String productId;
  final String productName;
  final double qtySold;
  final double amount;

  const TopProduct({
    required this.productId,
    required this.productName,
    required this.qtySold,
    required this.amount,
  });
}

/// IA usage summary
class IaUsageSummary {
  final String module;
  final int totalRequests;
  final int totalTokens;
  final double totalCostCents;
  final double avgDurationMs;

  const IaUsageSummary({
    required this.module,
    required this.totalRequests,
    required this.totalTokens,
    required this.totalCostCents,
    required this.avgDurationMs,
  });

  double get totalCostEur => totalCostCents / 100;
}
