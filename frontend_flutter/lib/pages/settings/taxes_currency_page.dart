import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/organisation_provider.dart';
import 'package:oasis/services/supabase_service.dart';

class TaxesCurrencyPage extends HookConsumerWidget {
  const TaxesCurrencyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organisationAsync = ref.watch(organisationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('TVA et devises')),
      body: organisationAsync.when(
        data: (org) {
          final currencyController =
              useTextEditingController(text: org.currency);
          final vatController = useTextEditingController(text: '20');
          final saving = useState(false);

          Future<void> save() async {
            if (saving.value) return;
            saving.value = true;
            try {
              if (SupabaseService.isSimulated) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Simulation: valeurs non persistees.')),
                );
              } else if (SupabaseService.clientOrNull != null) {
                await SupabaseService.client
                    .from('organisations')
                    .update({'currency': currencyController.text.trim()}).eq(
                        'id', org.id);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Parametres mis a jour.')),
                );
              }
            } finally {
              saving.value = false;
            }
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: currencyController,
                  decoration:
                      const InputDecoration(labelText: 'Devise par defaut'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: vatController,
                  decoration: const InputDecoration(
                      labelText: 'Taux TVA par defaut (%)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: saving.value ? null : save,
                  child: saving.value
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Enregistrer'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
      ),
    );
  }
}
