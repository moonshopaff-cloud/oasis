import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class PriceRulesPage extends StatelessWidget {
  const PriceRulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Regles de prix',
      moduleKey: 'price_rules',
      functionName: 'modules_price_rules',
    );
  }
}
