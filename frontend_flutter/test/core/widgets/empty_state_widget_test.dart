import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/core/widgets/empty_state_widget.dart';

void main() {
  testWidgets('EmptyStateWidget shows default icon and message',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyStateWidget(message: 'No data'),
        ),
      ),
    );

    expect(find.text('No data'), findsOneWidget);
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.icon, Icons.inbox_outlined);
  });

  testWidgets('EmptyStateWidget renders optional action', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateWidget(
            message: 'No clients yet',
            icon: Icons.person_outline,
            action: FilledButton(
              onPressed: () {},
              child: const Text('Créer un client'),
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.text('Créer un client'), findsOneWidget);
  });
}
