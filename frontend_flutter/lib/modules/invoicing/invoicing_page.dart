import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class InvoicingPage extends StatelessWidget {
  const InvoicingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Facturation',
      moduleKey: 'invoicing',
      functionName: 'modules_invoicing',
    );
  }
}
