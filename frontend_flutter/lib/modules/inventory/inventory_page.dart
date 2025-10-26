import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Inventaire',
      moduleKey: 'inventory',
      functionName: 'modules_inventory',
    );
  }
}
