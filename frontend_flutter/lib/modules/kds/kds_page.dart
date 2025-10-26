import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class KdsPage extends StatelessWidget {
  const KdsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'KDS',
      moduleKey: 'kds',
      functionName: 'modules_kds',
    );
  }
}
