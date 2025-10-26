import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class ShippingPage extends StatelessWidget {
  const ShippingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Expeditions',
      moduleKey: 'shipping',
      functionName: 'modules_shipping',
    );
  }
}
