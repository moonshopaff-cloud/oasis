import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/services/supabase_service.dart';

class AdminCompliancePage extends ConsumerStatefulWidget {
  const AdminCompliancePage({super.key});

  @override
  ConsumerState<AdminCompliancePage> createState() => _AdminCompliancePageState();
}

class _AdminCompliancePageState extends ConsumerState<AdminCompliancePage> {
  List<Map<String, dynamic>> _erasureQueue = [];
  Map<String, dynamic>? _metrics;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final client = SupabaseService.client;
      final user = client.auth.currentUser;
      if (user == null) return;

      final orgId = user.userMetadata?['org_id'] as String?;
      if (orgId == null) return;

      final queueResponse = await client
          .from('data_erasure_queue')
          .select()
          .eq('tenant_id', orgId)
          .order('requested_at', ascending: false);

      final metricsResponse = await client
          .from('v_compliance_metrics')
          .select()
          .eq('org_id', orgId)
          .maybeSingle();

      setState(() {
        _erasureQueue = List<Map<String, dynamic>>.from(queueResponse);
        _metrics = metricsResponse;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: \$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compliance Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Compliance Metrics',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                if (_metrics != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          title: 'Active Consents',
                          value: _metrics!['active_consents']?.toString() ?? '0',
                          icon: Icons.check_circle,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _MetricCard(
                          title: 'Pending Erasures',
                          value: _metrics!['pending_erasures']?.toString() ?? '0',
                          icon: Icons.pending,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          title: 'Audit Events (30d)',
                          value: _metrics!['audit_events_30d']?.toString() ?? '0',
                          icon: Icons.history,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _MetricCard(
                          title: 'Access Logs (24h)',
                          value: _metrics!['access_logs_24h']?.toString() ?? '0',
                          icon: Icons.security,
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 32),
                const Text(
                  'Data Erasure Queue',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                if (_erasureQueue.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No erasure requests pending'),
                    ),
                  )
                else
                  ..._erasureQueue.map((request) => Card(
                        child: ListTile(
                          leading: Icon(
                            _getStatusIcon(request['status'] as String),
                            color: _getStatusColor(request['status'] as String),
                          ),
                          title: Text('User ID: \${request["user_id"]}'),
                          subtitle: Text(
                            'Status: \${request["status"]} - Requested: \${request["requested_at"]?.toString().substring(0, 10)}',
                          ),
                          trailing: request['status'] == 'pending'
                              ? IconButton(
                                  icon: const Icon(Icons.play_arrow),
                                  onPressed: () {
                                    // Process erasure - would trigger background job
                                  },
                                )
                              : null,
                        ),
                      )),
              ],
            ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending;
      case 'processing':
        return Icons.sync;
      case 'completed':
        return Icons.check_circle;
      case 'failed':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
