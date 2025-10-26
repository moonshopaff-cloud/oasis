import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Depenses',
      moduleKey: 'expenses',
      functionName: 'modules_expenses',
    );
  }
}
