import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/clients/data/mappers/client_mapper.dart';
import 'package:oasis/modules/clients/data/repositories/supabase_clients_repository.dart';
import 'package:oasis/modules/clients/domain/entities/client_summary.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';

void main() {
  const tenantA = 'tenant-a';
  const tenantB = 'tenant-b';

  late InMemoryTableGateway gateway;
  late SupabaseClientsRepository repository;

  setUp(() {
    gateway = InMemoryTableGateway();
    repository = SupabaseClientsRepository(
      gateway: gateway,
      mapper: const ClientMapper(),
    );
  });

  test('list returns only rows for requested tenant', () async {
    await repository.create(
      orgId: tenantA,
      client: const ClientSummary(
        id: 'tenant-a-1',
        displayName: 'Tenant A Corp',
        email: 'a@corp.test',
        type: 'b2b',
      ),
    );
    await repository.create(
      orgId: tenantB,
      client: const ClientSummary(
        id: 'tenant-b-1',
        displayName: 'Tenant B Corp',
        email: 'b@corp.test',
        type: 'b2b',
      ),
    );

    final clients = await repository.list(
      orgId: tenantA,
      simulated: false,
    );

    expect(clients, hasLength(1));
    expect(clients.first.displayName, 'Tenant A Corp');
  });

  test('update and delete respect tenant isolation', () async {
    final created = await repository.create(
      orgId: tenantA,
      client: const ClientSummary(
        id: 'client-a',
        displayName: 'ACME',
        email: 'sales@acme.test',
        type: 'b2b',
      ),
    );

    final updated = await repository.update(
      id: created.id,
      client: created.copyWith(displayName: 'ACME Updated'),
    );
    expect(updated.displayName, 'ACME Updated');

    await repository.create(
      orgId: tenantB,
      client: const ClientSummary(
        id: 'client-b',
        displayName: 'Other',
        email: 'other@corp.test',
        type: 'b2b',
      ),
    );

    await repository.delete(id: created.id, orgId: tenantA);

    final clientsTenantA = await repository.list(
      orgId: tenantA,
      simulated: false,
    );
    final clientsTenantB = await repository.list(
      orgId: tenantB,
      simulated: false,
    );

    expect(clientsTenantA, isEmpty);
    expect(clientsTenantB, hasLength(1));
  });
}
