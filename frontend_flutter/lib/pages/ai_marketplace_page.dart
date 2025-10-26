import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/ai_providers.dart';

class AIMarketplacePage extends ConsumerStatefulWidget {
  final String companyId;
  const AIMarketplacePage({super.key, required this.companyId});

  @override
  ConsumerState<AIMarketplacePage> createState() => _AIMarketplacePageState();
}

class _AIMarketplacePageState extends ConsumerState<AIMarketplacePage> {
  final Set<String> selected = {};

  @override
  Widget build(BuildContext context) {
    final modulesAsync = ref.watch(aiModulesProvider);
    final statusAsync = ref.watch(aiLicenseStatusProvider(widget.companyId));
    return Scaffold(
      appBar: AppBar(title: const Text('Marketplace IA (Pack 2 = 10€)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            statusAsync.when(
              data: (data) => Text('Statut licences: ${data['status']}',
                  style: const TextStyle(fontSize: 12)),
              loading: () => const Text('Chargement statut...'),
              error: (e, _) => Text('Erreur: $e'),
            ),
            const SizedBox(height: 12),
            modulesAsync.when(
              data: (mods) {
                final paid = mods.where((m) => m != 'ai_copilot').toList();
                return Expanded(
                  child: ListView(
                    children: paid
                        .map((m) => CheckboxListTile(
                              value: selected.contains(m),
                              onChanged: (v) {
                                setState(() => v == true
                                    ? selected.add(m)
                                    : selected.remove(m));
                              },
                              title: Text(m),
                              subtitle: const Text('Choisis 2 = 10€'),
                            ))
                        .toList(),
                  ),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Erreur modules: $e'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: selected.length % 2 == 0 && selected.isNotEmpty
                  ? () {
                      // À relier à ton flux d'achat (Stripe/PayPal/manuel),
                      // puis appeler l'Edge Function issue-license avec user_id/company_id/modules.
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                              'Achat simulé: ${selected.length} modules (pairs). Génère licence côté serveur.')));
                    }
                  : null,
              child: const Text('Acheter la sélection'),
            ),
          ],
        ),
      ),
    );
  }
}
