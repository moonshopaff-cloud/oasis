import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class BarcodesPage extends StatelessWidget {
  const BarcodesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Codes barres',
      moduleKey: 'barcodes',
      functionName: 'modules_barcodes',
    );
  }
}
