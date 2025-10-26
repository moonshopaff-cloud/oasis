import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class WarehousesPage extends StatelessWidget {
  const WarehousesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Entrepots',
      moduleKey: 'warehouses',
      functionName: 'modules_warehouses',
    );
  }
}
