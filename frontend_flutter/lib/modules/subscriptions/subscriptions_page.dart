import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class SubscriptionsPage extends StatelessWidget {
  const SubscriptionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Abonnements',
      moduleKey: 'subscriptions',
      functionName: 'modules_subscriptions',
    );
  }
}
