import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/reporting/domain/entities/kpi.dart';

void main() {
  group('Reporting Module Entity Tests', () {
    group('KPI entity tests', () {
      test('Kpi should calculate change percentage correctly', () {
        final kpi = Kpi(
          key: 'revenue',
          label: 'Total Revenue',
          value: 1200.0,
          unit: '€',
          previousValue: 1000.0,
        );

        expect(kpi.changePercentage, 20.0);
      });

      test('Kpi should return null when previousValue is null', () {
        final kpi = Kpi(
          key: 'revenue',
          label: 'Total Revenue',
          value: 1200.0,
          unit: '€',
        );

        expect(kpi.changePercentage, isNull);
      });

      test('Kpi should return null when previousValue is zero', () {
        final kpi = Kpi(
          key: 'revenue',
          label: 'Total Revenue',
          value: 1200.0,
          unit: '€',
          previousValue: 0,
        );

        expect(kpi.changePercentage, isNull);
      });

      test('Kpi isPositive should return true for "up" trend', () {
        final kpi = Kpi(
          key: 'revenue',
          label: 'Total Revenue',
          value: 1200.0,
          unit: '€',
          trend: 'up',
        );

        expect(kpi.isPositive, isTrue);
      });

      test('Kpi isNegative should return true for "down" trend', () {
        final kpi = Kpi(
          key: 'revenue',
          label: 'Total Revenue',
          value: 1200.0,
          unit: '€',
          trend: 'down',
        );

        expect(kpi.isNegative, isTrue);
      });
    });

    group('SalesByMonth entity tests', () {
      test('SalesByMonth should be created correctly', () {
        final sales = SalesByMonth(
          month: DateTime(2025, 1, 1),
          totalInvoices: 10,
          totalAmount: 5000.0,
          paidRatio: 0.8,
        );

        expect(sales.month, DateTime(2025, 1, 1));
        expect(sales.totalInvoices, 10);
        expect(sales.totalAmount, 5000.0);
        expect(sales.paidRatio, 0.8);
      });
    });

    group('IaUsageSummary entity tests', () {
      test('IaUsageSummary should convert cents to euros correctly', () {
        final usage = IaUsageSummary(
          module: 'copilot',
          totalRequests: 100,
          totalTokens: 50000,
          totalCostCents: 250.0,
          avgDurationMs: 150.0,
        );

        expect(usage.totalCostEur, 2.50);
      });

      test('IaUsageSummary should handle zero cost', () {
        final usage = IaUsageSummary(
          module: 'copilot',
          totalRequests: 0,
          totalTokens: 0,
          totalCostCents: 0,
          avgDurationMs: 0,
        );

        expect(usage.totalCostEur, 0);
      });
    });

    group('TopProduct entity tests', () {
      test('TopProduct should be created correctly', () {
        final product = TopProduct(
          productId: 'prod_123',
          productName: 'Premium Widget',
          qtySold: 50.0,
          amount: 2500.0,
        );

        expect(product.productId, 'prod_123');
        expect(product.productName, 'Premium Widget');
        expect(product.qtySold, 50.0);
        expect(product.amount, 2500.0);
      });
    });

    group('ClientActivity entity tests', () {
      test('ClientActivity should be created correctly', () {
        final activity = ClientActivity(
          period: DateTime(2025, 1, 1),
          newClients: 5,
          activeClients: 20,
        );

        expect(activity.period, DateTime(2025, 1, 1));
        expect(activity.newClients, 5);
        expect(activity.activeClients, 20);
      });
    });
  });
}
