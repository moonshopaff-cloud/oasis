import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class SessionsPage extends ConsumerWidget {
  const SessionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    // Mock sessions
    final sessions = [
      {
        'id': '1',
        'device': 'Chrome sur Windows',
        'location': 'Paris, France',
        'ip': '192.168.1.1',
        'lastActivity': DateTime.now(),
        'isCurrent': true,
      },
      {
        'id': '2',
        'device': 'Safari sur iPhone',
        'location': 'Lyon, France',
        'ip': '192.168.1.2',
        'lastActivity': DateTime.now().subtract(const Duration(hours: 2)),
        'isCurrent': false,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sessions actives'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutAllDialog(context),
            tooltip: 'Déconnecter tous les appareils',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: sessions.length,
        itemBuilder: (context, index) {
          final session = sessions[index];
          final dateFormatter = DateFormat('dd MMM yyyy HH:mm', 'fr_FR');

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getDeviceIcon(session['device'] as String),
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              title: Row(
                children: [
                  Text(session['device'] as String),
                  if (session['isCurrent'] == true) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'ACTUEL',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${session['location']} • ${session['ip']}'),
                  Text(
                    'Dernière activité: ${dateFormatter.format(session['lastActivity'] as DateTime)}',
                  ),
                ],
              ),
              trailing: session['isCurrent'] != true
                  ? IconButton(
                      icon: const Icon(Icons.logout),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Session déconnectée'),
                          ),
                        );
                      },
                    )
                  : null,
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }

  IconData _getDeviceIcon(String device) {
    if (device.contains('iPhone') || device.contains('Android')) {
      return Icons.phone_android;
    } else if (device.contains('iPad') || device.contains('Tablet')) {
      return Icons.tablet;
    }
    return Icons.computer;
  }

  void _showLogoutAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnecter tous les appareils ?'),
        content: const Text(
          'Cela fermera toutes les sessions actives sauf celle-ci. Vous devrez vous reconnecter sur les autres appareils.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Toutes les autres sessions ont été fermées'),
                ),
              );
            },
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );
  }
}
