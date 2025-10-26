import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Page: Moniteur IA - Surveillance des 13 agents
/// Route: /admin/ia-monitor
/// Suivi en temps réel des tâches IA
class AdminIAMonitorPage extends ConsumerStatefulWidget {
  const AdminIAMonitorPage({super.key});

  @override
  ConsumerState<AdminIAMonitorPage> createState() => _AdminIAMonitorPageState();
}

class _AdminIAMonitorPageState extends ConsumerState<AdminIAMonitorPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moniteur IA'),
        backgroundColor: Colors.deepPurple[700],
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.smart_toy, size: 64, color: Colors.deepPurple),
            SizedBox(height: 16),
            Text(
              'Moniteur IA',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Surveillance des agents IA en développement',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlobalStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _GlobalStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 32),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }
}

class _AgentCard extends StatelessWidget {
  final String name;
  final String type;
  final IconData icon;
  final Color color;
  final int pending;
  final int running;
  final int completed;
  final int failed;
  final VoidCallback onTap;

  const _AgentCard({
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    required this.pending,
    required this.running,
    required this.completed,
    required this.failed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final total = pending + running + completed + failed;
    final successRate =
        total > 0 ? (completed / total * 100).toStringAsFixed(1) : '0.0';

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$successRate% réussite',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _StatusBadge(
                            label: pending.toString(), color: Colors.orange),
                        const SizedBox(width: 4),
                        _StatusBadge(
                            label: running.toString(), color: Colors.blue),
                        const SizedBox(width: 4),
                        _StatusBadge(
                            label: completed.toString(), color: Colors.green),
                        const SizedBox(width: 4),
                        _StatusBadge(
                            label: failed.toString(), color: Colors.red),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _TaskItem extends StatelessWidget {
  final String agentType;
  final String taskName;
  final String status;
  final int progress;
  final String started;

  const _TaskItem({
    required this.agentType,
    required this.taskName,
    required this.status,
    required this.progress,
    required this.started,
  });

  Color _getStatusColor() {
    switch (status) {
      case 'running':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon() {
    switch (status) {
      case 'running':
        return Icons.play_arrow;
      case 'completed':
        return Icons.check_circle;
      case 'failed':
        return Icons.error;
      case 'pending':
        return Icons.pending;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getStatusColor().withValues(alpha: 0.1),
        child: Icon(_getStatusIcon(), color: _getStatusColor(), size: 20),
      ),
      title: Text(taskName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(agentType),
          if (status == 'running') ...[
            const SizedBox(height: 4),
            LinearProgressIndicator(value: progress / 100),
          ],
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: _getStatusColor(),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            started,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
