import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class TablesFloorPlanPage extends HookConsumerWidget {
  const TablesFloorPlanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plan de salle')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: 20,
        itemBuilder: (context, index) {
          final isOccupied = index % 3 == 0;
          return Card(
            color: isOccupied
                ? Colors.orange.withValues(alpha: 0.2)
                : Colors.green.withValues(alpha: 0.2),
            child: InkWell(
              onTap: () {},
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.table_restaurant,
                    size: 48,
                    color: isOccupied ? Colors.orange : Colors.green,
                  ),
                  const SizedBox(height: 8),
                  Text('Table ${index + 1}'),
                  Text(isOccupied ? 'Occupée' : 'Libre',
                      style: TextStyle(
                          color: isOccupied ? Colors.orange : Colors.green)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
