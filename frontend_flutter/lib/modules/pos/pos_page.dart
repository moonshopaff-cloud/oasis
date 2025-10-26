import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class PosPage extends StatelessWidget {
  const PosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Point de vente',
      moduleKey: 'pos',
      functionName: 'modules_pos',
    );
  }
}
