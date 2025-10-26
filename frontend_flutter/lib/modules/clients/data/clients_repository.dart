import 'package:oasis/modules/clients/domain/client_summary.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';
import 'package:uuid/uuid.dart';

class ClientsRepository {
  ClientsRepository({
    TableGateway? gateway,
  }) : _gateway = gateway ?? SupabaseTableGateway();

  final TableGateway _gateway;
  static const _table = 'clients';

  Future<List<ClientSummary>> fetchClients({
    required String orgId,
    required bool simulated,
  }) async {
    if (simulated) {
      return _simulatedClients;
    }

    final rows = await _gateway.select(
      table: _table,
      orgId: orgId,
      columns: const [
        'id',
        'company',
        'first_name',
        'last_name',
        'email',
        'type',
      ],
    );
    return rows.map(ClientSummary.fromJson).toList();
  }

  Future<ClientSummary> createClient({
    required String orgId,
    required Map<String, dynamic> values,
  }) async {
    final payload = {
      'id': values['id'] ?? const Uuid().v4(),
      'org_id': orgId,
      ...values,
    };
    final inserted = await _gateway.insert(table: _table, values: payload);
    return ClientSummary.fromJson(inserted);
  }

  Future<ClientSummary> updateClient({
    required String id,
    required Map<String, dynamic> values,
  }) async {
    final updated = await _gateway.update(
      table: _table,
      id: id,
      values: values,
    );
    return ClientSummary.fromJson(updated);
  }

  Future<void> deleteClient({
    required String id,
    required String orgId,
  }) {
    return _gateway.delete(table: _table, id: id, orgId: orgId);
  }

  static const List<ClientSummary> _simulatedClients = [
    ClientSummary(
      id: 'client-1',
      displayName: 'ACME Corp',
      email: 'contact@acme.test',
      type: 'b2b',
    ),
    ClientSummary(
      id: 'client-2',
      displayName: 'Jane Doe',
      email: 'jane@example.com',
      type: 'b2c',
    ),
  ];
}
