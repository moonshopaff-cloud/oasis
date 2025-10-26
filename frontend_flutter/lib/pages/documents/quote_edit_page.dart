import 'package:flutter/material.dart';
import 'package:oasis/widgets/document_editor.dart';

class QuoteEditPage extends StatelessWidget {
  const QuoteEditPage({super.key, this.documentId});

  final String? documentId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title:
              Text(documentId == null ? 'Nouveau devis' : 'Modifier le devis')),
      body: DocumentEditor(docType: 'quote', documentId: documentId),
    );
  }
}
