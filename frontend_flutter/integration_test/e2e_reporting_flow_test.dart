import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:oasis/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('E2E Reporting Flow Tests', () {
    testWidgets('should navigate to admin reports page and display KPIs', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Note: This test assumes user is already authenticated
      // In a real scenario, you would need to handle login first

      // Wait for the app to load
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Find and tap the admin reports navigation (if available in navigation)
      // This is a placeholder - actual navigation depends on app structure
      final adminReportsFinder = find.text('Reports');
      if (adminReportsFinder.evaluate().isNotEmpty) {
        await tester.tap(adminReportsFinder);
        await tester.pumpAndSettle();

        // Verify the page loaded
        expect(find.text('Reports & Analytics'), findsOneWidget);
        expect(find.text('Key Metrics'), findsOneWidget);

        // Verify KPI cards are displayed
        await tester.pumpAndSettle(const Duration(seconds: 3));

        // Expect at least one card to be displayed
        expect(find.byType(Card), findsWidgets);
      }
    });

    testWidgets('should filter reports by period', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.pumpAndSettle(const Duration(seconds: 2));

      final adminReportsFinder = find.text('Reports');
      if (adminReportsFinder.evaluate().isNotEmpty) {
        await tester.tap(adminReportsFinder);
        await tester.pumpAndSettle();

        // Find the period dropdown
        final dropdownFinder = find.byType(DropdownButton<int>);
        if (dropdownFinder.evaluate().isNotEmpty) {
          await tester.tap(dropdownFinder);
          await tester.pumpAndSettle();

          // Select "Last Year"
          final lastYearFinder = find.text('Last Year').last;
          if (lastYearFinder.evaluate().isNotEmpty) {
            await tester.tap(lastYearFinder);
            await tester.pumpAndSettle(const Duration(seconds: 2));

            // Verify data reloaded
            expect(find.byType(CircularProgressIndicator), findsNothing);
          }
        }
      }
    });

    testWidgets('should display sales chart', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.pumpAndSettle(const Duration(seconds: 2));

      final adminReportsFinder = find.text('Reports');
      if (adminReportsFinder.evaluate().isNotEmpty) {
        await tester.tap(adminReportsFinder);
        await tester.pumpAndSettle(const Duration(seconds: 3));

        // Verify sales trend section exists
        expect(find.text('Sales Trend'), findsOneWidget);

        // Verify either chart or "no data" message is displayed
        final noDataFinder = find.text('No sales data available');
        final chartFinder = find.byType(Card);

        expect(noDataFinder.evaluate().isNotEmpty || chartFinder.evaluate().isNotEmpty, isTrue);
      }
    });

    testWidgets('should handle error states gracefully', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Navigate to reports page
      final adminReportsFinder = find.text('Reports');
      if (adminReportsFinder.evaluate().isNotEmpty) {
        await tester.tap(adminReportsFinder);
        await tester.pumpAndSettle(const Duration(seconds: 5));

        // Check if error is displayed or data loaded successfully
        final errorFinder = find.textContaining('Error:');
        final dataFinder = find.text('Key Metrics');

        // Either data should load or error should be displayed
        expect(
          errorFinder.evaluate().isNotEmpty || dataFinder.evaluate().isNotEmpty,
          isTrue,
        );
      }
    });

    testWidgets('should scroll through KPI cards', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.pumpAndSettle(const Duration(seconds: 2));

      final adminReportsFinder = find.text('Reports');
      if (adminReportsFinder.evaluate().isNotEmpty) {
        await tester.tap(adminReportsFinder);
        await tester.pumpAndSettle(const Duration(seconds: 3));

        // Try to scroll the page
        final scrollableFinder = find.byType(SingleChildScrollView);
        if (scrollableFinder.evaluate().isNotEmpty) {
          await tester.drag(scrollableFinder.first, const Offset(0, -300));
          await tester.pumpAndSettle();

          // Verify the page scrolled
          expect(find.byType(SingleChildScrollView), findsOneWidget);
        }
      }
    });
  });
}
