import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Page: Mon Compte
/// Route: /mon-compte
/// Tableau de bord personnel de l'utilisateur
class MonComptePage extends ConsumerWidget {
  const MonComptePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Compte'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              context.push('/profile/edit');
            },
            tooltip: 'Paramètres',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête utilisateur
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: const Text(
                        'JD',
                        style: TextStyle(fontSize: 32, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jean Dupont',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'jean.dupont@example.com',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                          const SizedBox(height: 8),
                          Chip(
                            label: const Text('Plan Entreprise'),
                            backgroundColor: Colors.blue.withOpacity(0.1),
                            avatar: const Icon(Icons.business, size: 16),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.push('/profile/edit');
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Modifier'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Statistiques rapides
            Text(
              'Vue d\'ensemble',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: const [
                _StatCard(
                  title: 'Points fidélité',
                  value: '1,247',
                  icon: Icons.stars,
                  color: Colors.amber,
                ),
                _StatCard(
                  title: 'Factures',
                  value: '12',
                  icon: Icons.receipt,
                  color: Colors.blue,
                ),
                _StatCard(
                  title: 'Locations actives',
                  value: '3',
                  icon: Icons.shopping_bag,
                  color: Colors.green,
                ),
                _StatCard(
                  title: 'Support tickets',
                  value: '2',
                  icon: Icons.support_agent,
                  color: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Actions rapides
            Text(
              'Actions rapides',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _ActionCard(
                  title: 'Mon abonnement',
                  icon: Icons.subscriptions,
                  color: Colors.blue,
                  onTap: () => context.push('/abonnement'),
                ),
                _ActionCard(
                  title: 'Mes factures',
                  icon: Icons.receipt_long,
                  color: Colors.green,
                  onTap: () => context.push('/billing/invoices'),
                ),
                _ActionCard(
                  title: 'Mes locations',
                  icon: Icons.shopping_bag,
                  color: Colors.orange,
                  onTap: () => context.push('/location'),
                ),
                _ActionCard(
                  title: 'Paiements',
                  icon: Icons.payment,
                  color: Colors.purple,
                  onTap: () => context.push('/billing/payments'),
                ),
                _ActionCard(
                  title: 'Sécurité',
                  icon: Icons.security,
                  color: Colors.red,
                  onTap: () => context.push('/profile/security'),
                ),
                _ActionCard(
                  title: 'Notifications',
                  icon: Icons.notifications,
                  color: Colors.teal,
                  onTap: () => context.push('/profile/notifications'),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Activité récente
            Text(
              'Activité récente',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: const [
                  _ActivityItem(
                    icon: Icons.receipt,
                    title: 'Nouvelle facture disponible',
                    subtitle: 'Facture #2024-03-045 - 50,00€',
                    time: 'Il y a 2 heures',
                  ),
                  Divider(),
                  _ActivityItem(
                    icon: Icons.shopping_bag,
                    title: 'Location retournée',
                    subtitle: 'Projecteur HD - Caution remboursée',
                    time: 'Il y a 1 jour',
                  ),
                  Divider(),
                  _ActivityItem(
                    icon: Icons.stars,
                    title: 'Points fidélité gagnés',
                    subtitle: '+50 points - Achat Premium',
                    time: 'Il y a 3 jours',
                  ),
                ],
              ),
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

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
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

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String time;

  const _ActivityItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
        child: Icon(icon, color: Theme.of(context).primaryColor),
      ),
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subtitle),
          const SizedBox(height: 4),
          Text(
            time,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ],
      ),
      isThreeLine: true,
    );
  }
}
