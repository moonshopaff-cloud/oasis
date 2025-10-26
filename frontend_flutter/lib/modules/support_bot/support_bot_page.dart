import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class SupportBotPage extends StatelessWidget {
  const SupportBotPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Support Bot',
      moduleKey: 'support_bot',
      functionName: 'modules_support_bot',
    );
  }
}
