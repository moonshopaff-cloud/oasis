import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class BankingPage extends StatelessWidget {
  const BankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Banque',
      moduleKey: 'banking',
      functionName: 'modules_banking',
    );
  }
}
