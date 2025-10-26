import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/services/csv/csv_export_service.dart';
import 'package:oasis/services/csv/csv_import_service.dart';

void main() {
  group('CSV Export Service Tests', () {
    test('Export clients to CSV', () {
      final clients = [
        {
          'id': '1',
          'name': 'Client A',
          'email': 'clienta@example.com',
          'phone': '0123456789',
          'address': '123 Main St',
          'postal_code': '75001',
          'city': 'Paris',
          'country': 'France',
          'created_at': '2025-01-01',
        },
        {
          'id': '2',
          'name': 'Client B',
          'email': 'clientb@example.com',
          'phone': '0987654321',
          'address': '456 Oak Ave',
          'postal_code': '69001',
          'city': 'Lyon',
          'country': 'France',
          'created_at': '2025-01-02',
        },
      ];

      final csv = CsvExportService.exportClientsToCsv(clients);

      expect(csv, contains('ID,Nom,Email'));
      expect(csv, contains('Client A,clienta@example.com'));
      expect(csv, contains('Client B,clientb@example.com'));
    });

    test('Export products to CSV', () {
      final products = [
        {
          'id': '1',
          'name': 'Product A',
          'description': 'Test product',
          'price': 100.0,
          'stock': 50,
          'category': 'Electronics',
          'sku': 'PROD-001',
          'active': true,
          'created_at': '2025-01-01',
        },
      ];

      final csv = CsvExportService.exportProductsToCsv(products);

      expect(csv, contains('ID,Nom,Description,Prix'));
      expect(csv, contains('Product A,Test product,100.0'));
    });
  });

  group('CSV Import Service Tests', () {
    test('Import clients from CSV', () async {
      final csvContent = '''Nom,Email,Téléphone,Adresse,Code Postal,Ville,Pays
Client A,clienta@example.com,0123456789,123 Main St,75001,Paris,France
Client B,clientb@example.com,0987654321,456 Oak Ave,69001,Lyon,France''';

      final clients = await CsvImportService.importClientsFromCsv(csvContent);

      expect(clients.length, 2);
      expect(clients[0]['name'], 'Client A');
      expect(clients[0]['email'], 'clienta@example.com');
      expect(clients[1]['name'], 'Client B');
    });

    test('Import products from CSV', () async {
      final csvContent = '''Nom,Description,Prix,Stock,Catégorie,SKU
Product A,Test product,100.0,50,Electronics,PROD-001
Product B,Another product,200.0,30,Furniture,PROD-002''';

      final products = await CsvImportService.importProductsFromCsv(csvContent);

      expect(products.length, 2);
      expect(products[0]['name'], 'Product A');
      expect(products[0]['price'], 100.0);
      expect(products[0]['stock'], 50);
      expect(products[1]['name'], 'Product B');
    });

    test('Skip invalid rows during import', () async {
      final csvContent = '''Nom,Email
,invalid@example.com
Valid Client,valid@example.com''';

      final clients = await CsvImportService.importClientsFromCsv(csvContent);

      expect(clients.length, 1);
      expect(clients[0]['name'], 'Valid Client');
    });

    test('Handle empty CSV file', () async {
      final csvContent = '';

      expect(
        () async => await CsvImportService.importClientsFromCsv(csvContent),
        throwsException,
      );
    });
  });
}
