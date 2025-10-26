import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/members_provider.dart';

class UsersRolesPage extends HookConsumerWidget {
  const UsersRolesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(membersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Utilisateurs et roles')),
      body: membersAsync.when(
        data: (members) {
          if (members.isEmpty) {
            return const Center(child: Text('Aucun membre actif.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: members.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final member = members[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                      child: Text(member.email.substring(0, 1).toUpperCase())),
                  title: Text(member.email),
                  subtitle: Text(
                      'Role: ${member.role.toUpperCase()} - Statut: ${member.status}'),
                  trailing: const Icon(Icons.more_vert),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Impossible de charger les membres: $error')),
      ),
    );
  }
}
