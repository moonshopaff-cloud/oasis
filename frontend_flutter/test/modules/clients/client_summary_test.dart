import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/clients/domain/client_summary.dart';

void main() {
  group('ClientSummary.fromJson', () {
    test('prefers company name when available', () {
      final client = ClientSummary.fromJson({
        'id': '1',
        'company': 'ACME',
        'first_name': 'Alice',
        'last_name': 'Cooper',
        'email': 'sales@acme.test',
        'type': 'b2b',
      });

      expect(client.displayName, 'ACME');
      expect(client.email, 'sales@acme.test');
      expect(client.type, 'b2b');
    });

    test('falls back to composed full name then default label', () {
      final client = ClientSummary.fromJson({
        'id': '2',
        'first_name': 'Jane',
        'last_name': 'Doe',
      });

      expect(client.displayName, 'Jane Doe');

      final clientWithoutNames = ClientSummary.fromJson({'id': '3'});
      expect(clientWithoutNames.displayName, 'Client');
    });
  });
}
