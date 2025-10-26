import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class DemandForecastPage extends StatelessWidget {
  const DemandForecastPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Prevision demande',
      moduleKey: 'demand_forecast',
      functionName: 'modules_demand_forecast',
    );
  }
}
