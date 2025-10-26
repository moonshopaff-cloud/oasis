import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  bool _emailNotifications = true;
  bool _pushNotifications = false;
  bool _marketingEmails = false;
  bool _productUpdates = true;
  bool _securityAlerts = true;
  bool _monthlyReports = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Préférences de notifications'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Notifications',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          _NotificationTile(
            title: 'Notifications par email',
            subtitle: 'Recevoir les alertes importantes par email',
            value: _emailNotifications,
            onChanged: (val) => setState(() => _emailNotifications = val),
            icon: Icons.email,
          ),
          _NotificationTile(
            title: 'Notifications push',
            subtitle: 'Recevoir des notifications sur cet appareil',
            value: _pushNotifications,
            onChanged: (val) => setState(() => _pushNotifications = val),
            icon: Icons.notifications,
          ),
          const SizedBox(height: 24),
          Text(
            'Contenu',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _NotificationTile(
            title: 'Mises à jour produit',
            subtitle: 'Nouvelles fonctionnalités et améliorations',
            value: _productUpdates,
            onChanged: (val) => setState(() => _productUpdates = val),
            icon: Icons.new_releases,
          ),
          _NotificationTile(
            title: 'Alertes de sécurité',
            subtitle: 'Connexions suspectes et changements importants',
            value: _securityAlerts,
            onChanged: (val) => setState(() => _securityAlerts = val),
            icon: Icons.security,
          ),
          _NotificationTile(
            title: 'Rapports mensuels',
            subtitle: 'Résumé de votre activité',
            value: _monthlyReports,
            onChanged: (val) => setState(() => _monthlyReports = val),
            icon: Icons.bar_chart,
          ),
          _NotificationTile(
            title: 'Emails marketing',
            subtitle: 'Offres spéciales et conseils',
            value: _marketingEmails,
            onChanged: (val) => setState(() => _marketingEmails = val),
            icon: Icons.campaign,
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Préférences sauvegardées'),
                ),
              );
            },
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
            child: const Text('Sauvegarder les préférences'),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        title: Text(title),
        subtitle: Text(subtitle),
        secondary: Icon(icon),
      ),
    );
  }
}
