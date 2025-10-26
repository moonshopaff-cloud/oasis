import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/clients/data/clients_repository.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';

void main() {
  const tenantA = 'tenant-a';
  const tenantB = 'tenant-b';

  late InMemoryTableGateway gateway;
  late ClientsRepository repository;

  setUp(() {
    gateway = InMemoryTableGateway();
    repository = ClientsRepository(gateway: gateway);
  });

  test('fetchClients returns only rows for requested tenant', () async {
    await repository.createClient(orgId: tenantA, values: {
      'company': 'Tenant A Corp',
      'email': 'a@corp.test',
      'type': 'b2b',
    });
    await repository.createClient(orgId: tenantB, values: {
      'company': 'Tenant B Corp',
      'email': 'b@corp.test',
      'type': 'b2b',
    });

    final clients = await repository.fetchClients(
      orgId: tenantA,
      simulated: false,
    );

    expect(clients, hasLength(1));
    expect(clients.first.displayName, 'Tenant A Corp');
  });

  test('update and delete respect tenant isolation', () async {
    final created = await repository.createClient(orgId: tenantA, values: {
      'company': 'ACME',
      'email': 'sales@acme.test',
    });

    final updated = await repository.updateClient(
      id: created.id,
      values: {'company': 'ACME Updated'},
    );
    expect(updated.displayName, 'ACME Updated');

    await repository.createClient(orgId: tenantB, values: {
      'company': 'Other',
    });

    await repository.deleteClient(id: created.id, orgId: tenantA);

    final clientsTenantA = await repository.fetchClients(
      orgId: tenantA,
      simulated: false,
    );
    final clientsTenantB = await repository.fetchClients(
      orgId: tenantB,
      simulated: false,
    );

    expect(clientsTenantA, isEmpty);
    expect(clientsTenantB, hasLength(1));
  });
}
