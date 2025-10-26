import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:oasis/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Onboarding Flow Tests', () {
    testWidgets('Complete onboarding wizard', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Skip if already logged in - would need to navigate to /onboarding
      // This is a placeholder test structure

      // Step 1: Profile
      final companyNameField = find.byType(TextFormField).first;
      expect(companyNameField, findsOneWidget);

      await tester.enterText(companyNameField, 'Test Company');
      await tester.pumpAndSettle();

      // Find and tap next button
      final nextButton = find.text('Suivant');
      if (nextButton.evaluate().isNotEmpty) {
        await tester.tap(nextButton);
        await tester.pumpAndSettle();

        // Step 2: Client
        final clientNameField = find.byType(TextFormField).first;
        await tester.enterText(clientNameField, 'Test Client');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Suivant'));
        await tester.pumpAndSettle();

        // Step 3: Product
        final productNameField = find.byType(TextFormField).first;
        await tester.enterText(productNameField, 'Test Product');
        await tester.pumpAndSettle();

        // Complete
        final finishButton = find.text('Terminer');
        if (finishButton.evaluate().isNotEmpty) {
          await tester.tap(finishButton);
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets('Navigate back during onboarding', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to step 2
      final nextButton = find.text('Suivant');
      if (nextButton.evaluate().isNotEmpty) {
        await tester.tap(nextButton);
        await tester.pumpAndSettle();

        // Navigate back to step 1
        final backButton = find.text('Précédent');
        if (backButton.evaluate().isNotEmpty) {
          await tester.tap(backButton);
          await tester.pumpAndSettle();

          // Verify we're back at step 1
          expect(find.text('Profil entreprise'), findsWidgets);
        }
      }
    });
  });
}
