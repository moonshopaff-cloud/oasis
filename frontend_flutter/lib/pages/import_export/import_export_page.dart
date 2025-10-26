import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/csv/csv_export_service.dart';
import '../../services/csv/csv_import_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:html' as html;

class ImportExportPage extends ConsumerStatefulWidget {
  const ImportExportPage({super.key});

  @override
  ConsumerState<ImportExportPage> createState() => _ImportExportPageState();
}

class _ImportExportPageState extends ConsumerState<ImportExportPage> {
  bool _isLoading = false;
  String? _statusMessage;

  Future<void> _exportClients() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final supabase = Supabase.instance.client;
      final response = await supabase.from('clients').select();

      final csvContent = CsvExportService.exportClientsToCsv(
        List<Map<String, dynamic>>.from(response),
      );

      _downloadFile('clients_export.csv', csvContent);

      setState(() {
        _statusMessage = 'Export réussi: ${response.length} clients exportés';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Erreur lors de l\'export: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _exportProducts() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final supabase = Supabase.instance.client;
      final response = await supabase.from('products').select();

      final csvContent = CsvExportService.exportProductsToCsv(
        List<Map<String, dynamic>>.from(response),
      );

      _downloadFile('products_export.csv', csvContent);

      setState(() {
        _statusMessage = 'Export réussi: ${response.length} produits exportés';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Erreur lors de l\'export: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _importClients() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final bytes = result.files.first.bytes;
      if (bytes == null) throw Exception('Fichier vide');

      final csvContent = utf8.decode(bytes);
      final clients = await CsvImportService.importClientsFromCsv(csvContent);

      final supabase = Supabase.instance.client;
      await supabase.from('clients').insert(clients);

      setState(() {
        _statusMessage = 'Import réussi: ${clients.length} clients importés';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Erreur lors de l\'import: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _importProducts() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final bytes = result.files.first.bytes;
      if (bytes == null) throw Exception('Fichier vide');

      final csvContent = utf8.decode(bytes);
      final products = await CsvImportService.importProductsFromCsv(csvContent);

      final supabase = Supabase.instance.client;
      await supabase.from('products').insert(products);

      setState(() {
        _statusMessage = 'Import réussi: ${products.length} produits importés';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Erreur lors de l\'import: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _downloadFile(String filename, String content) {
    if (kIsWeb) {
      final bytes = CsvExportService.stringToUint8List(content);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import / Export'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Import / Export de données',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Exportez vos données en CSV ou importez des données depuis un fichier CSV.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            if (_statusMessage != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        _statusMessage!.startsWith('Erreur')
                            ? Icons.error_outline
                            : Icons.check_circle_outline,
                        color: _statusMessage!.startsWith('Erreur')
                            ? Colors.red
                            : Colors.green,
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: Text(_statusMessage!)),
                    ],
                  ),
                ),
              ),
            if (_statusMessage != null) const SizedBox(height: 16),
            _buildSection(
              context,
              title: 'Clients',
              exportLabel: 'Exporter les clients',
              importLabel: 'Importer des clients',
              onExport: _exportClients,
              onImport: _importClients,
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              title: 'Produits',
              exportLabel: 'Exporter les produits',
              importLabel: 'Importer des produits',
              onExport: _exportProducts,
              onImport: _importProducts,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String exportLabel,
    required String importLabel,
    required VoidCallback onExport,
    required VoidCallback onImport,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : onExport,
                  icon: const Icon(Icons.download),
                  label: Text(exportLabel),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : onImport,
                  icon: const Icon(Icons.upload),
                  label: Text(importLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
