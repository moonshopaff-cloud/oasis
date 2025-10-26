import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/clients/data/mappers/client_mapper.dart';

void main() {
  const mapper = ClientMapper();

  group('ClientMapper.fromMap', () {
    test('prefers company name when available', () {
      final client = mapper.fromMap({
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
      final client = mapper.fromMap({
        'id': '2',
        'first_name': 'Jane',
        'last_name': 'Doe',
      });

      expect(client.displayName, 'Jane Doe');

      final clientWithoutNames = mapper.fromMap({'id': '3'});
      expect(clientWithoutNames.displayName, 'Client');
    });
  });
}
