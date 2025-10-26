import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/ai_providers.dart';

class AICopilotPage extends ConsumerStatefulWidget {
  const AICopilotPage({super.key});
  @override
  ConsumerState<AICopilotPage> createState() => _AICopilotPageState();
}

class _AICopilotPageState extends ConsumerState<AICopilotPage> {
  final _ctrl = TextEditingController();
  String _answer = '';
  String _diagnostic = '';

  @override
  Widget build(BuildContext context) {
    final health = ref.watch(watchdogHealthProvider);
    final aiHealth = ref.watch(aiHealthProvider);
    final api = ref.read(oasisAIClientProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Oasis AI Copilot (Local)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            health.when(
              data: (d) => Text('Watchdog: ${d['ok'] == true ? 'OK' : '...'}',
                  style: const TextStyle(fontSize: 12)),
              loading: () => const Text('Watchdog...'),
              error: (e, _) => Text('Erreur watchdog: $e'),
            ),
            const SizedBox(height: 4),
            aiHealth.when(
              data: (d) {
                final mock = d['mock'] == true ? 'mock' : 'real';
                final env = d['env']?.toString() ?? '';
                return Text(
                  'IA: ${d['ok'] == true ? 'OK' : '...'} | mode: $mock | env: $env | base: ${api.baseUrl}',
                  style: const TextStyle(fontSize: 12),
                );
              },
              loading: () => const Text('IA health...'),
              error: (e, _) => Text('Erreur IA health: $e'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _ctrl,
              decoration: const InputDecoration(
                  border: OutlineInputBorder(), labelText: 'Question'),
              minLines: 1,
              maxLines: 4,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                final api = ref.read(oasisAIClientProvider);
                final res = await api.generate(_ctrl.text);
                setState(() => _answer = res);
              },
              child: const Text('Générer'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    final api = ref.read(oasisAIClientProvider);
                    try {
                      final rep =
                          await api.watchdogDiagnose(note: 'copilot-auto');
                      setState(() {
                        _diagnostic = rep.toString();
                      });
                    } catch (e) {
                      setState(() {
                        _diagnostic = 'Erreur diagnostic: $e';
                      });
                    }
                  },
                  icon: const Icon(Icons.medical_services_outlined),
                  label: const Text('Auto-diagnostic'),
                ),
                const SizedBox(width: 8),
                if (_diagnostic.isNotEmpty)
                  TextButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: _diagnostic));
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Diagnostic copié')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_outlined),
                    label: const Text('Copier'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
                child: SingleChildScrollView(child: SelectableText(_answer))),
            if (_diagnostic.isNotEmpty) ...[
              const Divider(),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Diagnostic',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 140,
                child:
                    SingleChildScrollView(child: SelectableText(_diagnostic)),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
