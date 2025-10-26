import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class ShopifySyncPage extends StatelessWidget {
  const ShopifySyncPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Shopify Sync',
      moduleKey: 'shopify_sync',
      functionName: 'modules_shopify_sync',
    );
  }
}
