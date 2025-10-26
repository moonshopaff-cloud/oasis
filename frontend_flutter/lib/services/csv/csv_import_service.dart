import 'dart:convert';
import 'package:csv/csv.dart';

class CsvImportService {
  static Future<List<Map<String, dynamic>>> importClientsFromCsv(
    String csvContent,
  ) async {
    final List<List<dynamic>> rows =
        const CsvToListConverter().convert(csvContent);

    if (rows.isEmpty) {
      throw Exception('Le fichier CSV est vide');
    }

    final header = rows.first;
    final dataRows = rows.skip(1);

    final clients = <Map<String, dynamic>>[];

    for (final row in dataRows) {
      if (row.isEmpty) continue;

      final client = <String, dynamic>{};
      final maxIndex = row.length < header.length ? row.length : header.length;

      for (int i = 0; i < maxIndex; i++) {
        final key = _normalizeKey(header[i].toString());
        client[key] = row[i];
      }

      // Validate required fields
      if (client['name'] == null || client['name'].toString().isEmpty) {
        continue;
      }

      clients.add(client);
    }

    return clients;
  }

  static Future<List<Map<String, dynamic>>> importProductsFromCsv(
    String csvContent,
  ) async {
    final List<List<dynamic>> rows =
        const CsvToListConverter().convert(csvContent);

    if (rows.isEmpty) {
      throw Exception('Le fichier CSV est vide');
    }

    final header = rows.first;
    final dataRows = rows.skip(1);

    final products = <Map<String, dynamic>>[];

    for (final row in dataRows) {
      if (row.isEmpty) continue;

      final product = <String, dynamic>{};
      final maxIndex = row.length < header.length ? row.length : header.length;

      for (int i = 0; i < maxIndex; i++) {
        final key = _normalizeKey(header[i].toString());
        product[key] = row[i];
      }

      // Validate required fields
      if (product['name'] == null || product['name'].toString().isEmpty) {
        continue;
      }

      // Parse price and stock as numbers
      if (product['price'] != null) {
        product['price'] = double.tryParse(product['price'].toString()) ?? 0.0;
      }
      if (product['stock'] != null) {
        product['stock'] = int.tryParse(product['stock'].toString()) ?? 0;
      }

      products.add(product);
    }

    return products;
  }

  static String _normalizeKey(String key) {
    // Convert French headers to database column names
    final Map<String, String> keyMap = {
      'nom': 'name',
      'email': 'email',
      'téléphone': 'phone',
      'telephone': 'phone',
      'adresse': 'address',
      'code postal': 'postal_code',
      'ville': 'city',
      'pays': 'country',
      'description': 'description',
      'prix': 'price',
      'stock': 'stock',
      'catégorie': 'category',
      'categorie': 'category',
      'sku': 'sku',
      'actif': 'active',
    };

    final normalized = key.toLowerCase().trim();
    return keyMap[normalized] ?? normalized;
  }
}
