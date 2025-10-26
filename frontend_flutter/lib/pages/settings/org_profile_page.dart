import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/organisation_provider.dart';
import 'package:oasis/services/supabase_service.dart';

class OrgProfilePage extends HookConsumerWidget {
  const OrgProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organisationAsync = ref.watch(organisationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil entreprise')),
      body: organisationAsync.when(
        data: (org) {
          final nameController = useTextEditingController(text: org.name);
          final addressController = useTextEditingController(text: org.address);
          final plan = org.plan;
          final saving = useState(false);

          Future<void> save() async {
            if (saving.value) return;
            saving.value = true;
            try {
              if (SupabaseService.isSimulated) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Simulation: les changements ne sont pas enregistres.')),
                );
              } else {
                final client = SupabaseService.clientOrNull;
                if (client != null) {
                  await client.from('organisations').update({
                    'name': nameController.text.trim(),
                    'legal_mentions': null,
                    'address': {'line1': addressController.text.trim()},
                  }).eq('id', org.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profil mis a jour.')),
                  );
                  ref.invalidate(organisationProvider);
                }
              }
            } finally {
              saving.value = false;
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: nameController,
                decoration:
                    const InputDecoration(labelText: 'Nom de l\'organisation'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: addressController,
                decoration:
                    const InputDecoration(labelText: 'Adresse (ligne 1)'),
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text('Plan actuel : ${plan.toUpperCase()}'),
                subtitle: Text(
                  'Utilisateurs ${org.quotas.users}, produits ${org.quotas.products}, clients ${org.quotas.clients}, documents ${org.quotas.documents}, stockage ${org.quotas.storageMb} Mo.',
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: saving.value ? null : save,
                child: saving.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Sauvegarder'),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
            child: Text('Impossible de charger l\'organisation : $error')),
      ),
    );
  }
}
