import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class FecExportPage extends StatelessWidget {
  const FecExportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Export FEC',
      moduleKey: 'fec_export',
      functionName: 'modules_fec_export',
    );
  }
}
