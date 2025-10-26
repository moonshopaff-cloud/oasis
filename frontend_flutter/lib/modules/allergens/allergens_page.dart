import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class AllergensPage extends StatelessWidget {
  const AllergensPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Allergenes',
      moduleKey: 'allergens',
      functionName: 'modules_allergens',
    );
  }
}
