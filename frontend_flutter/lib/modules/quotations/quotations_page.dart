import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class QuotationsPage extends StatelessWidget {
  const QuotationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Devis',
      moduleKey: 'quotations',
      functionName: 'modules_quotations',
    );
  }
}
