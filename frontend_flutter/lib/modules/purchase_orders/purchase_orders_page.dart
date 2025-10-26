import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class PurchaseOrdersPage extends StatelessWidget {
  const PurchaseOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Bons d\'achat',
      moduleKey: 'purchase_orders',
      functionName: 'modules_purchase_orders',
    );
  }
}
