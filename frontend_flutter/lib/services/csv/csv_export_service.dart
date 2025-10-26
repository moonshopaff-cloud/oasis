import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';

class CsvExportService {
  static String exportClientsToCsv(List<Map<String, dynamic>> clients) {
    final List<List<dynamic>> rows = [];

    // Header
    rows.add([
      'ID',
      'Nom',
      'Email',
      'Téléphone',
      'Adresse',
      'Code Postal',
      'Ville',
      'Pays',
      'Créé le',
    ]);

    // Data rows
    for (final client in clients) {
      rows.add([
        client['id'] ?? '',
        client['name'] ?? '',
        client['email'] ?? '',
        client['phone'] ?? '',
        client['address'] ?? '',
        client['postal_code'] ?? '',
        client['city'] ?? '',
        client['country'] ?? '',
        client['created_at'] ?? '',
      ]);
    }

    return const ListToCsvConverter().convert(rows);
  }

  static String exportProductsToCsv(List<Map<String, dynamic>> products) {
    final List<List<dynamic>> rows = [];

    // Header
    rows.add([
      'ID',
      'Nom',
      'Description',
      'Prix',
      'Stock',
      'Catégorie',
      'SKU',
      'Actif',
      'Créé le',
    ]);

    // Data rows
    for (final product in products) {
      rows.add([
        product['id'] ?? '',
        product['name'] ?? '',
        product['description'] ?? '',
        product['price'] ?? '',
        product['stock'] ?? '',
        product['category'] ?? '',
        product['sku'] ?? '',
        product['active'] ?? true,
        product['created_at'] ?? '',
      ]);
    }

    return const ListToCsvConverter().convert(rows);
  }

  static Uint8List stringToUint8List(String data) {
    return Uint8List.fromList(utf8.encode(data));
  }
}
