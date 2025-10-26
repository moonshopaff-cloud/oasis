import 'package:uuid/uuid.dart';

import 'package:oasis/modules/clients/data/mappers/client_mapper.dart';
import 'package:oasis/modules/clients/domain/entities/client_summary.dart';
import 'package:oasis/modules/clients/domain/repositories/clients_repository.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';

class SupabaseClientsRepository implements IClientsRepository {
  SupabaseClientsRepository({
    TableGateway? gateway,
    ClientMapper? mapper,
  })  : _gateway = gateway ?? SupabaseTableGateway(),
        _mapper = mapper ?? const ClientMapper();

  final TableGateway _gateway;
  final ClientMapper _mapper;

  static const _table = 'clients';

  @override
  Future<List<ClientSummary>> list({
    required String orgId,
    bool simulated = false,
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
    return rows.map(_mapper.fromMap).toList();
  }

  @override
  Future<ClientSummary> create({
    required String orgId,
    required ClientSummary client,
  }) async {
    final payload = {
      'id': client.id.isEmpty ? const Uuid().v4() : client.id,
      'org_id': orgId,
      ..._mapper.toMap(client),
    };
    final inserted = await _gateway.insert(table: _table, values: payload);
    return _mapper.fromMap(inserted);
  }

  @override
  Future<ClientSummary> update({
    required String id,
    required ClientSummary client,
  }) async {
    final updated = await _gateway.update(
      table: _table,
      id: id,
      values: _mapper.toMap(client),
    );
    return _mapper.fromMap(updated);
  }

  @override
  Future<void> delete({required String id, required String orgId}) {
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
