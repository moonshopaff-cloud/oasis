import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/rgpd_provider.dart';

class RgpdStatusPage extends HookConsumerWidget {
  const RgpdStatusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(rgpdRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statut des requetes RGPD')),
      body: requestsAsync.when(
        data: (requests) {
          if (requests.isEmpty) {
            return const Center(child: Text('Aucune requete en cours.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final request = requests[index];
              return Card(
                child: ListTile(
                  title: Text('Type: ${request.type.toUpperCase()}'),
                  subtitle: Text(
                      'Statut: ${request.status} - Date: ${request.createdAt.toIso8601String()}'),
                  trailing: request.resultUrl == null
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'URL disponible (copie manuelle requise).')),
                            );
                          },
                        ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
      ),
    );
  }
}
