import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:uuid/uuid.dart';

/// Provider for fetching API keys
final apiKeysProvider = FutureProvider.autoDispose((ref) async {
  final client = SupabaseService.client;
  final response = await client
      .from('api_keys')
      .select()
      .order('created_at', ascending: false);
  return List<Map<String, dynamic>>.from(response);
});

/// Admin page for managing API keys
class ApiKeysPage extends ConsumerStatefulWidget {
  const ApiKeysPage({super.key});

  @override
  ConsumerState<ApiKeysPage> createState() => _ApiKeysPageState();
}

class _ApiKeysPageState extends ConsumerState<ApiKeysPage> {
  bool _isCreating = false;

  @override
  Widget build(BuildContext context) {
    final apiKeysAsync = ref.watch(apiKeysProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Keys'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(apiKeysProvider);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isCreating ? null : () => _showCreateKeyDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Create API Key'),
      ),
      body: apiKeysAsync.when(
        data: (keys) => _buildKeysList(keys),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading API keys: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(apiKeysProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeysList(List<Map<String, dynamic>> keys) {
    if (keys.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.key, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No API keys yet',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create an API key to access the Oasis API',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showCreateKeyDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Create First API Key'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];
        return _buildKeyCard(key);
      },
    );
  }

  Widget _buildKeyCard(Map<String, dynamic> key) {
    final isActive = key['is_active'] as bool? ?? true;
    final lastUsed = key['last_used_at'] as String?;
    final createdAt = key['created_at'] as String;
    final scopes = key['scopes'] as List<dynamic>? ?? ['read'];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isActive ? Icons.key : Icons.key_off,
                  color: isActive ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    key['name'] as String,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (!isActive)
                  const Chip(
                    label: Text('Inactive', style: TextStyle(fontSize: 12)),
                    backgroundColor: Colors.grey,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${key['key_prefix']}...',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: key['key_prefix'] as String),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Key prefix copied to clipboard'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: scopes.map((scope) {
                return Chip(
                  label: Text(scope.toString(), style: const TextStyle(fontSize: 12)),
                  backgroundColor: Colors.blue[100],
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Created: ${_formatDate(createdAt)}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      if (lastUsed != null)
                        Text(
                          'Last used: ${_formatDate(lastUsed)}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDelete(context, key['id'] as String),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String isoDate) {
    final date = DateTime.parse(isoDate);
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _showCreateKeyDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final selectedScopes = <String>{'read'};

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create API Key'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Key Name',
                    hintText: 'e.g., Production API, Mobile App',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Permissions:', style: TextStyle(fontWeight: FontWeight.bold)),
                CheckboxListTile(
                  title: const Text('Read'),
                  value: selectedScopes.contains('read'),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedScopes.add('read');
                      } else {
                        selectedScopes.remove('read');
                      }
                    });
                  },
                ),
                CheckboxListTile(
                  title: const Text('Write'),
                  value: selectedScopes.contains('write'),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedScopes.add('write');
                      } else {
                        selectedScopes.remove('write');
                      }
                    });
                  },
                ),
                CheckboxListTile(
                  title: const Text('Delete'),
                  value: selectedScopes.contains('delete'),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedScopes.add('delete');
                      } else {
                        selectedScopes.remove('delete');
                      }
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (result == true && nameController.text.isNotEmpty) {
      await _createApiKey(nameController.text, selectedScopes.toList());
    }
  }

  Future<void> _createApiKey(String name, List<String> scopes) async {
    setState(() => _isCreating = true);

    try {
      final client = SupabaseService.client;
      final userId = client.auth.currentUser?.id;

      // Generate API key
      final apiKey = 'ak_live_${const Uuid().v4().replaceAll('-', '').substring(0, 24)}';
      final keyPrefix = apiKey.substring(0, 16);

      // In production, you'd hash the full key and store only the hash
      // For simplicity, we're storing the prefix
      await client.from('api_keys').insert({
        'name': name,
        'key_hash': apiKey, // In production: bcrypt hash
        'key_prefix': keyPrefix,
        'scopes': scopes,
        'created_by': userId,
        'is_active': true,
      });

      // Show generated key to user (only time they'll see it)
      if (mounted) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('API Key Created'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Save this key securely. You won\'t be able to see it again!',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: SelectableText(
                    apiKey,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: apiKey));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('API key copied to clipboard')),
                  );
                },
                child: const Text('Copy'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('I\'ve saved it'),
              ),
            ],
          ),
        );

        ref.invalidate(apiKeysProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating API key: $e')),
        );
      }
    } finally {
      setState(() => _isCreating = false);
    }
  }

  Future<void> _confirmDelete(BuildContext context, String keyId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete API Key'),
        content: const Text(
          'Are you sure you want to delete this API key? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deleteApiKey(keyId);
    }
  }

  Future<void> _deleteApiKey(String keyId) async {
    try {
      final client = SupabaseService.client;
      await client.from('api_keys').delete().eq('id', keyId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('API key deleted')),
        );
        ref.invalidate(apiKeysProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting API key: $e')),
        );
      }
    }
  }
}
