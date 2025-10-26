import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/ai_providers.dart';
import '../services/oasis_ai_client.dart';

class AIWatchdogDashboardPage extends ConsumerWidget {
  const AIWatchdogDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(watchdogReportProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('AI Watchdog – Diagnostic')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: report.when(
          data: (data) {
            final rep = data['report'] ?? {};
            final summary =
                rep['summary']?.toString() ?? 'Aucun rapport encore.';
            final recs = (rep['recommendations'] as List?)
                    ?.cast<dynamic>()
                    .map((e) => e.toString())
                    .toList() ??
                const [];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Résumé: $summary'),
                const SizedBox(height: 8),
                const Text('Recommandations:'),
                ...recs.map((r) => ListTile(
                    leading: const Icon(Icons.tips_and_updates),
                    title: Text(r))),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    final api = ref.read(oasisAIClientProvider);
                    await api.watchdogDiagnose(
                        note: 'Run manual diagnose from dashboard');
                    // ignore: use_build_context_synchronously
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Diagnostic mis à jour.')));
                    ref.invalidate(watchdogReportProvider);
                  },
                  child: const Text('Relancer un diagnostic'),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Erreur: $e'),
        ),
      ),
    );
  }
}
