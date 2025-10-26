import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:pdfx/pdfx.dart';
import 'package:oasis/services/pdf_service.dart';

class InvoiceViewPdfPage extends HookConsumerWidget {
  const InvoiceViewPdfPage({super.key, this.documentId});

  final String? documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refreshKey = useState(0);

    final pdfFuture = useMemoized(() {
      if (documentId == null) {
        return Future<Uint8List>.error('Identifiant de document manquant');
      }
      return PdfService().fetchInvoicePdf(documentId!);
    }, [documentId, refreshKey.value]);

    final snapshot = useFuture(pdfFuture);

    final pdfController = useMemoized<PdfControllerPinch?>(() {
      final data = snapshot.data;
      if (data == null) return null;
      return PdfControllerPinch(document: PdfDocument.openData(data));
    }, [snapshot.data]);

    useEffect(() {
      return () => pdfController?.dispose();
    }, [pdfController]);

    Widget body;
    if (snapshot.connectionState == ConnectionState.waiting) {
      body = const Center(child: CircularProgressIndicator());
    } else if (snapshot.hasError) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Impossible de charger le PDF: ${snapshot.error}'),
        ),
      );
    } else if (pdfController == null) {
      body = const Center(child: Text('PDF vide'));
    } else {
      body = PdfViewPinch(controller: pdfController);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Facture PDF'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () => refreshKey.value++,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: body,
    );
  }
}
