import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Menu',
      moduleKey: 'menu',
      functionName: 'modules_menu',
    );
  }
}
