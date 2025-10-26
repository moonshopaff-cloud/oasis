import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/core/widgets/error_widget.dart';

void main() {
  Finder filledButtonFinder() =>
      find.byWidgetPredicate((widget) => widget is FilledButton);

  testWidgets('ErrorDisplayWidget shows retry button when callback provided',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: ErrorDisplayWidget(
            message: 'Erreur reseau',
            onRetry: () => tapped = true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Erreur reseau'), findsOneWidget);
    await tester.tap(filledButtonFinder());
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('ErrorDisplayWidget hides retry when callback missing',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: const Scaffold(
          body: ErrorDisplayWidget(message: 'Erreur'),
        ),
      ),
    );
    await tester.pump();

    expect(filledButtonFinder(), findsNothing);
  });
}
