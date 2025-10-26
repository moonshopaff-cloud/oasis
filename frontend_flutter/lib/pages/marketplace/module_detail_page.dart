import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/marketplace_provider.dart';
import 'package:oasis/providers/modules_provider.dart';

class ModuleDetailPage extends HookConsumerWidget {
  const ModuleDetailPage({super.key, required this.module});

  final ModuleSummary module;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(marketplaceControllerProvider);
    final processing = useState(false);
    final isActive = useState(module.active);

    Future<void> activate() async {
      if (processing.value) return;
      processing.value = true;
      try {
        if (module.pricePerMonth == 0) {
          await controller.toggleModule(module, enable: true);
          isActive.value = true;
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${module.name} active.')),
            );
          }
        } else {
          final url = await controller.createCheckout(module);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(url == null
                      ? 'Session non disponible.'
                      : 'Session de paiement simulee.')),
            );
          }
        }
      } finally {
        processing.value = false;
      }
    }

    Future<void> deactivate() async {
      if (processing.value) return;
      processing.value = true;
      try {
        await controller.toggleModule(module, enable: false);
        isActive.value = false;
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${module.name} desactive.')),
          );
        }
      } finally {
        processing.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(module.name)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(module.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(module.description.isEmpty
                ? 'Module ${module.kind}'
                : module.description),
            const SizedBox(height: 16),
            Text(
              module.pricePerMonth == 0
                  ? 'Inclus dans votre offre.'
                  : '${module.pricePerMonth.toStringAsFixed(0)} EUR / mois',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            if (isActive.value)
              FilledButton.tonal(
                onPressed: processing.value ? null : deactivate,
                child: processing.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Desactiver le module'),
              )
            else
              FilledButton(
                onPressed: processing.value ? null : activate,
                child: processing.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(module.pricePerMonth == 0 ? 'Activer' : 'Acheter'),
              ),
          ],
        ),
      ),
    );
  }
}
