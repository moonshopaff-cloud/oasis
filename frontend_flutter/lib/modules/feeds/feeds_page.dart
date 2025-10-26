import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class FeedsPage extends StatelessWidget {
  const FeedsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Flux',
      moduleKey: 'feeds',
      functionName: 'modules_feeds',
    );
  }
}
