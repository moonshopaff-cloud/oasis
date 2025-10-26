import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class MarketplaceHubPage extends StatelessWidget {
  const MarketplaceHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Marketplace Hub',
      moduleKey: 'marketplace_hub',
      functionName: 'modules_marketplace_hub',
    );
  }
}
