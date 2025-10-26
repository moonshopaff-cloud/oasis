import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class PayrollBasicPage extends StatelessWidget {
  const PayrollBasicPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Paie basique',
      moduleKey: 'payroll_basic',
      functionName: 'modules_payroll_basic',
    );
  }
}
