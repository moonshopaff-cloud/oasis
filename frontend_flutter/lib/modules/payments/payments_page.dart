import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class PaymentsPage extends StatelessWidget {
  const PaymentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Paiements',
      moduleKey: 'payments',
      functionName: 'modules_payments',
    );
  }
}
