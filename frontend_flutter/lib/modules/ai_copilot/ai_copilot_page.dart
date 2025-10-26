import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class AiCopilotPage extends StatelessWidget {
  const AiCopilotPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'AI Copilot',
      moduleKey: 'ai_copilot',
      functionName: 'modules_ai_copilot',
    );
  }
}
