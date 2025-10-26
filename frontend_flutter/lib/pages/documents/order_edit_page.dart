import 'package:flutter/material.dart';
import 'package:oasis/widgets/document_editor.dart';

class OrderEditPage extends StatelessWidget {
  const OrderEditPage({super.key, this.documentId});

  final String? documentId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(documentId == null
              ? 'Nouvelle commande'
              : 'Modifier la commande')),
      body: DocumentEditor(docType: 'order', documentId: documentId),
    );
  }
}
