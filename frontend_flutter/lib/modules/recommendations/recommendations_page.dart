import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class RecommendationsPage extends StatelessWidget {
  const RecommendationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Recommandations',
      moduleKey: 'recommendations',
      functionName: 'modules_recommendations',
    );
  }
}
