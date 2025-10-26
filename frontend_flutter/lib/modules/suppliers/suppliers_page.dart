import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class SuppliersPage extends StatelessWidget {
  const SuppliersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Fournisseurs',
      moduleKey: 'suppliers',
      functionName: 'modules_suppliers',
    );
  }
}
