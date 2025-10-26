import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/organisation_provider.dart';
import 'package:oasis/services/supabase_service.dart';

class BrandingPdfPage extends HookConsumerWidget {
  const BrandingPdfPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organisationAsync = ref.watch(organisationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Branding PDF')),
      body: organisationAsync.when(
        data: (org) {
          final headerController =
              useTextEditingController(text: 'Oasis | Free Plan');
          final footerController =
              useTextEditingController(text: 'Generer avec Oasis.');
          final logoController =
              useTextEditingController(text: 'https://placehold.co/120x40');
          final saving = useState(false);

          Future<void> save() async {
            if (saving.value) return;
            saving.value = true;
            try {
              if (SupabaseService.isSimulated) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Simulation: branding non persiste.')),
                );
              } else if (SupabaseService.clientOrNull != null) {
                await SupabaseService.client.from('organisations').update({
                  'logo_url': logoController.text.trim(),
                  'legal_mentions': footerController.text.trim(),
                }).eq('id', org.id);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Branding mis a jour.')),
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
                  controller: headerController,
                  decoration:
                      const InputDecoration(labelText: 'Entete personnalise'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: footerController,
                  decoration: const InputDecoration(labelText: 'Pied de page'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: logoController,
                  decoration: const InputDecoration(labelText: 'Logo URL'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: saving.value ? null : save,
                  child: saving.value
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Appliquer'),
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
