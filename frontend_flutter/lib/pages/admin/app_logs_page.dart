import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/services/supabase_service.dart';

/// Provider for fetching app logs
final appLogsProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, LogsFilter>(
  (ref, filter) async {
    final client = SupabaseService.client;

    var query = client
        .from('app_logs')
        .select();

    // Apply filters before ordering
    if (filter.level != null) {
      query = query.eq('level', filter.level!);
    }
    if (filter.environment != null) {
      query = query.eq('environment', filter.environment!);
    }
    if (filter.platform != null) {
      query = query.eq('platform', filter.platform!);
    }

    // Apply ordering and limit at the end
    final response = await query
        .order('created_at', ascending: false)
        .limit(filter.limit);

    return List<Map<String, dynamic>>.from(response);
  },
);

/// Filters for logs query
class LogsFilter {
  final String? level;
  final String? environment;
  final String? platform;
  final int limit;

  const LogsFilter({
    this.level,
    this.environment,
    this.platform,
    this.limit = 100,
  });

  LogsFilter copyWith({
    String? level,
    String? environment,
    String? platform,
    int? limit,
  }) {
    return LogsFilter(
      level: level ?? this.level,
      environment: environment ?? this.environment,
      platform: platform ?? this.platform,
      limit: limit ?? this.limit,
    );
  }
}

/// Admin page for viewing application logs
class AppLogsPage extends ConsumerStatefulWidget {
  const AppLogsPage({super.key});

  @override
  ConsumerState<AppLogsPage> createState() => _AppLogsPageState();
}

class _AppLogsPageState extends ConsumerState<AppLogsPage> {
  LogsFilter _filter = const LogsFilter();

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(appLogsProvider(_filter));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Logs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(appLogsProvider(_filter));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters
          _buildFilters(),
          const Divider(height: 1),

          // Logs list
          Expanded(
            child: logsAsync.when(
              data: (logs) => _buildLogsList(logs),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error loading logs: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.invalidate(appLogsProvider(_filter));
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          // Level filter
          DropdownButton<String?>(
            value: _filter.level,
            hint: const Text('All Levels'),
            items: const [
              DropdownMenuItem(value: null, child: Text('All Levels')),
              DropdownMenuItem(value: 'debug', child: Text('Debug')),
              DropdownMenuItem(value: 'info', child: Text('Info')),
              DropdownMenuItem(value: 'warning', child: Text('Warning')),
              DropdownMenuItem(value: 'error', child: Text('Error')),
              DropdownMenuItem(value: 'critical', child: Text('Critical')),
            ],
            onChanged: (value) {
              setState(() {
                _filter = _filter.copyWith(level: value);
              });
            },
          ),

          // Environment filter
          DropdownButton<String?>(
            value: _filter.environment,
            hint: const Text('All Environments'),
            items: const [
              DropdownMenuItem(value: null, child: Text('All Environments')),
              DropdownMenuItem(value: 'development', child: Text('Development')),
              DropdownMenuItem(value: 'staging', child: Text('Staging')),
              DropdownMenuItem(value: 'production', child: Text('Production')),
            ],
            onChanged: (value) {
              setState(() {
                _filter = _filter.copyWith(environment: value);
              });
            },
          ),

          // Platform filter
          DropdownButton<String?>(
            value: _filter.platform,
            hint: const Text('All Platforms'),
            items: const [
              DropdownMenuItem(value: null, child: Text('All Platforms')),
              DropdownMenuItem(value: 'web', child: Text('Web')),
              DropdownMenuItem(value: 'mobile', child: Text('Mobile')),
            ],
            onChanged: (value) {
              setState(() {
                _filter = _filter.copyWith(platform: value);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLogsList(List<Map<String, dynamic>> logs) {
    if (logs.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No logs found', style: TextStyle(fontSize: 18)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        return _buildLogCard(log);
      },
    );
  }

  Widget _buildLogCard(Map<String, dynamic> log) {
    final level = log['level'] as String;
    final message = log['message'] as String;
    final timestamp = log['created_at'] as String;
    final error = log['error'] as String?;
    final platform = log['platform'] as String?;
    final environment = log['environment'] as String?;

    Color levelColor;
    IconData levelIcon;

    switch (level) {
      case 'critical':
        levelColor = Colors.purple;
        levelIcon = Icons.crisis_alert;
        break;
      case 'error':
        levelColor = Colors.red;
        levelIcon = Icons.error;
        break;
      case 'warning':
        levelColor = Colors.orange;
        levelIcon = Icons.warning;
        break;
      case 'info':
        levelColor = Colors.blue;
        levelIcon = Icons.info;
        break;
      case 'debug':
      default:
        levelColor = Colors.grey;
        levelIcon = Icons.bug_report;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ExpansionTile(
        leading: Icon(levelIcon, color: levelColor),
        title: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.bold),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '$timestamp • $level${platform != null ? " • $platform" : ""}${environment != null ? " • $environment" : ""}',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (error != null) ...[
                  const Text(
                    'Error:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.red[50],
                    child: Text(
                      error,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (log['stack_trace'] != null) ...[
                  const Text(
                    'Stack Trace:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.grey[100],
                    child: Text(
                      log['stack_trace'] as String,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 10),
                      maxLines: 10,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (log['context'] != null) ...[
                  const Text(
                    'Context:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.blue[50],
                    child: Text(
                      log['context'].toString(),
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
