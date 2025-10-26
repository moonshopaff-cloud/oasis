import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/services/supabase_service.dart';

class PrivacySettingsPage extends ConsumerStatefulWidget {
  const PrivacySettingsPage({super.key});

  @override
  ConsumerState<PrivacySettingsPage> createState() => _PrivacySettingsPageState();
}

class _PrivacySettingsPageState extends ConsumerState<PrivacySettingsPage> {
  bool _isExporting = false;
  bool _isRequestingErasure = false;
  List<Map<String, dynamic>> _consents = [];
  bool _isLoadingConsents = true;

  @override
  void initState() {
    super.initState();
    _loadConsents();
  }

  Future<void> _loadConsents() async {
    try {
      final client = SupabaseService.client;
      final user = client.auth.currentUser;
      if (user == null) return;

      final response = await client
          .from('consents')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      setState(() {
        _consents = List<Map<String, dynamic>>.from(response);
        _isLoadingConsents = false;
      });
    } catch (e) {
      setState(() => _isLoadingConsents = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading consents: \$e')),
        );
      }
    }
  }

  Future<void> _exportData() async {
    setState(() => _isExporting = true);
    try {
      final client = SupabaseService.client;
      final response = await client.functions.invoke('export_user_data',
          body: {'format': 'json'});

      if (response.data != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Data export completed. Check downloads.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: \$e')),
        );
      }
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _requestErasure() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request Data Erasure'),
        content: const Text(
          'This will permanently delete your personal data. This action cannot be undone. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete My Data'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isRequestingErasure = true);
    try {
      final client = SupabaseService.client;
      await client.functions.invoke('erase_user_data',
          body: {'reason': 'User requested via privacy settings'});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Erasure request submitted. You will be notified when complete.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erasure request failed: \$e')),
        );
      }
    } finally {
      setState(() => _isRequestingErasure = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Data'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Your Data Rights',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Under GDPR, you have the right to access, export, and delete your personal data.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.download, color: Colors.blue),
              title: const Text('Export My Data'),
              subtitle:
                  const Text('Download all your personal data in JSON format'),
              trailing: _isExporting
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.chevron_right),
              onTap: _isExporting ? null : _exportData,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Delete My Data'),
              subtitle: const Text('Request permanent deletion of your data'),
              trailing: _isRequestingErasure
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.chevron_right),
              onTap: _isRequestingErasure ? null : _requestErasure,
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Your Consents',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (_isLoadingConsents)
            const Center(child: CircularProgressIndicator())
          else if (_consents.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No consent records found'),
              ),
            )
          else
            ..._consents.map((consent) => Card(
                  child: ListTile(
                    title: Text(consent['consent_type'] as String),
                    subtitle: Text(
                      'Given: \${consent["given"] == true ? "Yes" : "No"} - Version: \${consent["version"]}',
                    ),
                    trailing: Text(
                      consent['given_at']?.toString().substring(0, 10) ?? '',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
