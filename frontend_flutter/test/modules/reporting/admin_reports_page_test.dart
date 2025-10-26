import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/reporting/domain/entities/kpi.dart';
import 'package:oasis/modules/reporting/presentation/pages/admin_reports_page.dart';

void main() {
  group('AdminReportsPage Widget Tests', () {
    testWidgets('should show loading indicator when data is loading', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kpisProvider.overrideWith((ref) async {
              await Future.delayed(const Duration(seconds: 10));
              return <Kpi>[];
            }),
            salesByMonthProvider.overrideWith((ref) async {
              await Future.delayed(const Duration(seconds: 10));
              return <SalesByMonth>[];
            }),
          ],
          child: const MaterialApp(
            home: AdminReportsPage(),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsAtLeastNWidgets(1));
    });

    testWidgets('should display KPI cards when data is loaded', (tester) async {
      final testKpis = [
        const Kpi(
          key: 'revenue',
          label: 'Total Revenue',
          value: 15000.0,
          unit: '€',
          trend: 'up',
        ),
        const Kpi(
          key: 'invoices',
          label: 'Total Invoices',
          value: 25.0,
          unit: '',
          trend: 'stable',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kpisProvider.overrideWith((ref) async => testKpis),
            salesByMonthProvider.overrideWith((ref) async => <SalesByMonth>[]),
          ],
          child: const MaterialApp(
            home: AdminReportsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Total Revenue'), findsOneWidget);
      expect(find.text('Total Invoices'), findsOneWidget);
      expect(find.text('15000€'), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
    });

    testWidgets('should display trend icons correctly', (tester) async {
      final testKpis = [
        const Kpi(
          key: 'revenue',
          label: 'Total Revenue',
          value: 15000.0,
          unit: '€',
          trend: 'up',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kpisProvider.overrideWith((ref) async => testKpis),
            salesByMonthProvider.overrideWith((ref) async => <SalesByMonth>[]),
          ],
          child: const MaterialApp(
            home: AdminReportsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.trending_up), findsOneWidget);
    });

    testWidgets('should show period selector dropdown', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kpisProvider.overrideWith((ref) async => <Kpi>[]),
            salesByMonthProvider.overrideWith((ref) async => <SalesByMonth>[]),
          ],
          child: const MaterialApp(
            home: AdminReportsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(DropdownButton<int>), findsOneWidget);
      expect(find.text('Last 3 Months'), findsOneWidget);
    });

    testWidgets('should update period when dropdown changes', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kpisProvider.overrideWith((ref) async => <Kpi>[]),
            salesByMonthProvider.overrideWith((ref) async => <SalesByMonth>[]),
          ],
          child: const MaterialApp(
            home: AdminReportsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap the dropdown
      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();

      // Select "Last Year"
      await tester.tap(find.text('Last Year').last);
      await tester.pumpAndSettle();

      // Verify the selection changed
      expect(find.text('Last Year'), findsOneWidget);
    });

    testWidgets('should show "No sales data available" when sales list is empty', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kpisProvider.overrideWith((ref) async => <Kpi>[]),
            salesByMonthProvider.overrideWith((ref) async => <SalesByMonth>[]),
          ],
          child: const MaterialApp(
            home: AdminReportsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No sales data available'), findsOneWidget);
    });

    testWidgets('should show error message when KPI loading fails', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kpisProvider.overrideWith((ref) async {
              throw Exception('Failed to load KPIs');
            }),
            salesByMonthProvider.overrideWith((ref) async => <SalesByMonth>[]),
          ],
          child: const MaterialApp(
            home: AdminReportsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.textContaining('Error:'), findsOneWidget);
    });

    testWidgets('should display page title', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kpisProvider.overrideWith((ref) async => <Kpi>[]),
            salesByMonthProvider.overrideWith((ref) async => <SalesByMonth>[]),
          ],
          child: const MaterialApp(
            home: AdminReportsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Reports & Analytics'), findsOneWidget);
      expect(find.text('Key Metrics'), findsOneWidget);
      expect(find.text('Sales Trend'), findsOneWidget);
    });
  });
}
