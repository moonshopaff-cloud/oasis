import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Page: Mes Locations
/// Route: /location
/// Gestion des locations de matériel
class LocationPage extends ConsumerStatefulWidget {
  const LocationPage({super.key});

  @override
  ConsumerState<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends ConsumerState<LocationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Locations'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'En cours', icon: Icon(Icons.schedule)),
            Tab(text: 'Terminées', icon: Icon(Icons.check_circle)),
            Tab(text: 'Catalogue', icon: Icon(Icons.store)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _ActiveRentalsTab(),
          _CompletedRentalsTab(),
          _CatalogTab(),
        ],
      ),
    );
  }
}

class _ActiveRentalsTab extends StatelessWidget {
  const _ActiveRentalsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _RentalCard(
          equipmentName: 'Projecteur HD Pro 4000',
          serialNumber: 'PROJ-2024-001',
          rentalStart: '2024-03-15',
          expectedReturn: '2024-03-25',
          status: 'active',
          depositAmount: 500,
          depositPaid: true,
          dailyRate: 35,
        ),
        SizedBox(height: 12),
        _RentalCard(
          equipmentName: 'Système audio portable',
          serialNumber: 'AUDIO-2024-045',
          rentalStart: '2024-03-18',
          expectedReturn: '2024-03-22',
          status: 'active',
          depositAmount: 300,
          depositPaid: true,
          dailyRate: 25,
        ),
        SizedBox(height: 12),
        _RentalCard(
          equipmentName: 'Éclairage LED Kit',
          serialNumber: 'LED-2024-123',
          rentalStart: '2024-03-10',
          expectedReturn: '2024-03-20',
          status: 'overdue',
          depositAmount: 200,
          depositPaid: true,
          dailyRate: 15,
        ),
      ],
    );
  }
}

class _CompletedRentalsTab extends StatelessWidget {
  const _CompletedRentalsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _RentalCard(
          equipmentName: 'Caméra 4K',
          serialNumber: 'CAM-2024-056',
          rentalStart: '2024-02-01',
          expectedReturn: '2024-02-10',
          status: 'returned',
          depositAmount: 800,
          depositPaid: true,
          depositRefunded: true,
          dailyRate: 50,
        ),
      ],
    );
  }
}

class _CatalogTab extends StatelessWidget {
  const _CatalogTab();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      padding: const EdgeInsets.all(16),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.8,
      children: const [
        _EquipmentCard(
          name: 'Projecteur HD',
          category: 'Vidéo',
          dailyRate: 35,
          available: true,
        ),
        _EquipmentCard(
          name: 'Système audio',
          category: 'Audio',
          dailyRate: 25,
          available: true,
        ),
        _EquipmentCard(
          name: 'Caméra 4K',
          category: 'Vidéo',
          dailyRate: 50,
          available: false,
        ),
      ],
    );
  }
}

class _RentalCard extends StatelessWidget {
  final String equipmentName;
  final String serialNumber;
  final String rentalStart;
  final String expectedReturn;
  final String status;
  final double depositAmount;
  final bool depositPaid;
  final bool depositRefunded;
  final double dailyRate;

  const _RentalCard({
    required this.equipmentName,
    required this.serialNumber,
    required this.rentalStart,
    required this.expectedReturn,
    required this.status,
    required this.depositAmount,
    required this.depositPaid,
    this.depositRefunded = false,
    required this.dailyRate,
  });

  Color _getStatusColor() {
    switch (status) {
      case 'active':
        return Colors.blue;
      case 'overdue':
        return Colors.red;
      case 'returned':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel() {
    switch (status) {
      case 'active':
        return 'En cours';
      case 'overdue':
        return 'En retard';
      case 'returned':
        return 'Retourné';
      default:
        return status;
    }
  }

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
                Expanded(
                  child: Text(
                    equipmentName,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusLabel(),
                    style: TextStyle(
                      color: _getStatusColor(),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'N° série: $serialNumber',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: Colors.grey[600],
                  ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Début',
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(rentalStart,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Retour prévu',
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(expectedReturn,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.euro, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '$dailyRate€/jour',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Spacer(),
                if (depositPaid)
                  Row(
                    children: [
                      Icon(
                        depositRefunded ? Icons.check_circle : Icons.lock,
                        size: 16,
                        color: depositRefunded ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        depositRefunded
                            ? 'Caution remboursée'
                            : 'Caution: $depositAmount€',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
              ],
            ),
            if (status == 'active' || status == 'overdue') ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  // Retourner l'équipement
                },
                icon: const Icon(Icons.keyboard_return),
                label: const Text('Retourner'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EquipmentCard extends StatelessWidget {
  final String name;
  final String category;
  final double dailyRate;
  final bool available;

  const _EquipmentCard({
    required this.name,
    required this.category,
    required this.dailyRate,
    required this.available,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Center(
              child: Icon(Icons.devices, size: 48, color: Colors.grey[400]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  category,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '$dailyRate€',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue),
                    ),
                    const Text('/jour'),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: available ? () {} : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(36),
                  ),
                  child: Text(available ? 'Louer' : 'Indisponible'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
