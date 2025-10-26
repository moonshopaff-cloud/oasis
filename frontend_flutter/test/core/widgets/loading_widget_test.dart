import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/core/widgets/loading_widget.dart';

void main() {
  testWidgets('LoadingWidget shows message when provided', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LoadingWidget(message: 'Chargement...'),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Chargement...'), findsOneWidget);
  });

  testWidgets('LoadingWidget hides message when null', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LoadingWidget()),
      ),
    );

    expect(find.textContaining('Chargement'), findsNothing);
  });
}
