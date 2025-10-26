import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class VatPage extends StatelessWidget {
  const VatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'TVA',
      moduleKey: 'vat',
      functionName: 'modules_vat',
    );
  }
}
