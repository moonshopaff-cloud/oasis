import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/marketplace_provider.dart';
import 'package:oasis/providers/modules_provider.dart';

class ModuleCheckoutPage extends HookConsumerWidget {
  const ModuleCheckoutPage({super.key, required this.module});

  final ModuleSummary module;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(marketplaceControllerProvider);
    final isProcessing = useState(false);
    final lastUrl =
        useState<String?>(module.metadata?['checkout_url'] as String?);

    Future<void> checkout() async {
      if (isProcessing.value) return;
      isProcessing.value = true;
      final url = await controller.createCheckout(module);
      isProcessing.value = false;
      if (context.mounted) {
        lastUrl.value = url;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(url == null
                  ? 'Session indisponible.'
                  : 'Session de paiement simulee.')),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text('Souscrire ${module.name}')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resume', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(module.description.isEmpty
                ? 'Module ${module.kind}'
                : module.description),
            const SizedBox(height: 12),
            Text(
                'Montant : ${module.pricePerMonth.toStringAsFixed(0)} EUR / mois'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: isProcessing.value ? null : checkout,
              child: isProcessing.value
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Creer une session de paiement'),
            ),
            if (lastUrl.value != null) ...[
              const SizedBox(height: 16),
              Text('Derniere URL generee :\n${lastUrl.value}'),
            ],
          ],
        ),
      ),
    );
  }
}
