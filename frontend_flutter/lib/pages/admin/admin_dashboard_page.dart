import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

/// Page: Tableau de bord admin Oasis
/// Route: /admin/dashboard
/// Accessible uniquement aux admins système
class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oasis Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Rafraîchir les données
            },
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Text(
              'Vue d\'ensemble du système',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Oasis v2025.10 - Autonomous SEO Edition',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 32),

            // Statistiques globales
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: const [
                _StatCard(
                  title: 'Organisations',
                  value: '1,247',
                  icon: Icons.business,
                  color: Colors.blue,
                  trend: '+12%',
                ),
                _StatCard(
                  title: 'Utilisateurs actifs',
                  value: '8,563',
                  icon: Icons.people,
                  color: Colors.green,
                  trend: '+8%',
                ),
                _StatCard(
                  title: 'Revenus MRR',
                  value: '52,300€',
                  icon: Icons.euro,
                  color: Colors.orange,
                  trend: '+15%',
                ),
                _StatCard(
                  title: 'Tâches IA traitées',
                  value: '12,845',
                  icon: Icons.smart_toy,
                  color: Colors.purple,
                  trend: '+42%',
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Graphiques
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Graphique des revenus
                Expanded(
                  flex: 2,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Revenus mensuels (€)',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 200,
                            child: LineChart(
                              LineChartData(
                                gridData: const FlGridData(show: true),
                                titlesData: const FlTitlesData(show: false),
                                borderData: FlBorderData(show: false),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: [
                                      const FlSpot(0, 35000),
                                      const FlSpot(1, 38000),
                                      const FlSpot(2, 42000),
                                      const FlSpot(3, 45000),
                                      const FlSpot(4, 48000),
                                      const FlSpot(5, 52300),
                                    ],
                                    isCurved: true,
                                    color: Colors.blue,
                                    barWidth: 3,
                                    dotData: const FlDotData(show: false),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      color: Colors.blue.withOpacity(0.1),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Répartition des plans
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Répartition plans',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 200,
                            child: PieChart(
                              PieChartData(
                                sections: [
                                  PieChartSectionData(
                                    value: 65,
                                    title: 'Freemium\n65%',
                                    color: Colors.grey,
                                    radius: 80,
                                  ),
                                  PieChartSectionData(
                                    value: 25,
                                    title: 'Entreprise\n25%',
                                    color: Colors.blue,
                                    radius: 80,
                                  ),
                                  PieChartSectionData(
                                    value: 10,
                                    title: 'Pro+IA\n10%',
                                    color: Colors.purple,
                                    radius: 80,
                                  ),
                                ],
                                sectionsSpace: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Alertes système
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text(
                          'Alertes système (3)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const _AlertItem(
                      severity: 'warning',
                      message: 'Utilisation CPU élevée (82%) sur ai_service',
                      time: 'Il y a 5 min',
                    ),
                    const Divider(),
                    const _AlertItem(
                      severity: 'info',
                      message: 'Sauvegarde quotidienne complétée avec succès',
                      time: 'Il y a 2h',
                    ),
                    const Divider(),
                    const _AlertItem(
                      severity: 'warning',
                      message: '12 factures impayées depuis plus de 30 jours',
                      time: 'Il y a 3h',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Actions rapides
            Text(
              'Actions rapides',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _ActionCard(
                  title: 'Marketplace',
                  icon: Icons.store,
                  onTap: () {
                    // Navigation vers marketplace
                  },
                ),
                _ActionCard(
                  title: 'Moniteur IA',
                  icon: Icons.smart_toy,
                  onTap: () {
                    // Navigation vers IA monitor
                  },
                ),
                _ActionCard(
                  title: 'Rapports SEO',
                  icon: Icons.search,
                  onTap: () {
                    // Navigation vers SEO
                  },
                ),
                _ActionCard(
                  title: 'Utilisateurs',
                  icon: Icons.people,
                  onTap: () {
                    // Navigation vers users
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? trend;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.trend,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const Spacer(),
                  if (trend != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        trend!,
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertItem extends StatelessWidget {
  final String severity;
  final String message;
  final String time;

  const _AlertItem({
    required this.severity,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final color = severity == 'warning' ? Colors.orange : Colors.blue;
    final icon =
        severity == 'warning' ? Icons.warning_amber : Icons.info_outline;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 120,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 40, color: Theme.of(context).primaryColor),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
