import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/ai_provider.dart';

class AiAssistantPage extends HookConsumerWidget {
  const AiAssistantPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(aiConversationProvider.notifier);
    final messages = ref.watch(aiConversationProvider);
    final inputController = useTextEditingController();
    final isSending = useState(false);

    Future<void> send() async {
      if (isSending.value) return;
      final text = inputController.text.trim();
      if (text.isEmpty) return;
      isSending.value = true;
      inputController.clear();
      await controller.send(text);
      isSending.value = false;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assistant IA'),
        actions: [
          IconButton(
            tooltip: 'Effacer la conversation',
            onPressed: controller.clear,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                final isAssistant = message.role == AiRole.assistant;
                return Align(
                  alignment: isAssistant
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isAssistant
                          ? Colors.blue.shade50
                          : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(message.content),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: inputController,
                    decoration: const InputDecoration(
                        hintText: 'Poser une question...'),
                    onSubmitted: (_) => send(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: isSending.value ? null : send,
                  child: isSending.value
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
