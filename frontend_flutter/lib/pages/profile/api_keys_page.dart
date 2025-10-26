import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ApiKeysPage extends ConsumerWidget {
  const ApiKeysPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    // Mock API keys
    final apiKeys = [
      {
        'id': '1',
        'name': 'Production API',
        'key': 'sk_live_1234567890abcdef',
        'created': DateTime.now().subtract(const Duration(days: 30)),
        'lastUsed': DateTime.now().subtract(const Duration(hours: 2)),
      },
      {
        'id': '2',
        'name': 'Development',
        'key': 'sk_test_abcdef1234567890',
        'created': DateTime.now().subtract(const Duration(days: 7)),
        'lastUsed': null,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clés API'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Gérez vos clés API',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Utilisez ces clés pour accéder à l\'API Oasis depuis vos applications',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          ...apiKeys.map((key) => _ApiKeyCard(
                name: key['name'] as String,
                apiKey: key['key'] as String,
                created: key['created'] as DateTime,
                lastUsed: key['lastUsed'] as DateTime?,
                onDelete: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Clé API supprimée')),
                  );
                },
              )),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _showCreateKeyDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Créer une nouvelle clé'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateKeyDialog(BuildContext context) {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Créer une clé API'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Nom de la clé',
            hintText: 'ex: Production, Development',
          ),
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
                const SnackBar(content: Text('Clé API créée')),
              );
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }
}

class _ApiKeyCard extends StatefulWidget {
  const _ApiKeyCard({
    required this.name,
    required this.apiKey,
    required this.created,
    this.lastUsed,
    this.onDelete,
  });

  final String name;
  final String apiKey;
  final DateTime created;
  final DateTime? lastUsed;
  final VoidCallback? onDelete;

  @override
  State<_ApiKeyCard> createState() => _ApiKeyCardState();
}

class _ApiKeyCardState extends State<_ApiKeyCard> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormatter = DateFormat('dd MMM yyyy', 'fr_FR');
    final maskedKey = '${widget.apiKey.substring(0, 7)}${'•' * 20}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: widget.onDelete,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      _revealed ? widget.apiKey : maskedKey,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                        _revealed ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _revealed = !_revealed),
                    tooltip: _revealed ? 'Masquer' : 'Révéler',
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: widget.apiKey));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Clé copiée')),
                      );
                    },
                    tooltip: 'Copier',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Créée: ${dateFormatter.format(widget.created)}',
                  style: theme.textTheme.bodySmall,
                ),
                if (widget.lastUsed != null) ...[
                  const Text(' • '),
                  Text(
                    'Utilisée: ${dateFormatter.format(widget.lastUsed!)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
