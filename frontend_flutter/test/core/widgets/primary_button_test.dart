import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/core/widgets/primary_button.dart';

void main() {
  Finder filledButtonFinder() =>
      find.byWidgetPredicate((widget) => widget is FilledButton);

  testWidgets('PrimaryButton triggers callback when enabled', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: PrimaryButton(
            label: 'Valider',
            onPressed: () => tapped = true,
            icon: Icons.check,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(filledButtonFinder());
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('PrimaryButton displays loader when loading', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: const Scaffold(
          body: PrimaryButton(
            label: 'Envoi',
            isLoading: true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(filledButtonFinder());
    expect(button.onPressed, isNull);
  });
}
