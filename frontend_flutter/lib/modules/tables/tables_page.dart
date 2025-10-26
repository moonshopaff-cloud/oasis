import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class TablesPage extends StatelessWidget {
  const TablesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Tables',
      moduleKey: 'tables',
      functionName: 'modules_tables',
    );
  }
}
