import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class DeliveryPage extends StatelessWidget {
  const DeliveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Livraison',
      moduleKey: 'delivery',
      functionName: 'modules_delivery',
    );
  }
}
