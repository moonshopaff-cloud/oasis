import 'package:flutter/material.dart';
import 'package:oasis/widgets/document_editor.dart';

class InvoiceEditPage extends StatelessWidget {
  const InvoiceEditPage({super.key, this.documentId});

  final String? documentId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
              documentId == null ? 'Nouvelle facture' : 'Modifier la facture')),
      body: DocumentEditor(docType: 'invoice', documentId: documentId),
    );
  }
}
