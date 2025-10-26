import 'package:flutter/material.dart';
import 'package:oasis/widgets/table_grid.dart';

class AuditLogPage extends StatelessWidget {
  const AuditLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Journal d'audit")),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: TableGrid(
          columns: [
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('Utilisateur')),
            DataColumn(label: Text('Action')),
            DataColumn(label: Text('Entite')),
          ],
          rows: [
            DataRow(
              cells: [
                DataCell(Text('2025-01-01 10:00')),
                DataCell(Text('Owner')),
                DataCell(Text('update')),
                DataCell(Text('documents')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
