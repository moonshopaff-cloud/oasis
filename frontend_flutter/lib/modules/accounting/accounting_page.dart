import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class AccountingPage extends StatelessWidget {
  const AccountingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Comptabilite',
      moduleKey: 'accounting',
      functionName: 'modules_accounting',
    );
  }
}
