import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oasis/modules/clients/data/clients_repository.dart';
import 'package:oasis/modules/clients/domain/client_summary.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/providers/clients_provider.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _FakeAuthController extends AuthController {
  _FakeAuthController(AppAuth? initial) : super() {
    state = initial;
  }
}

class _FakeClientsRepository extends ClientsRepository {
  _FakeClientsRepository(this._results)
      : super(gateway: InMemoryTableGateway());

  final List<ClientSummary> _results;
  bool? simulatedFlag;
  String? lastOrgId;

  @override
  Future<List<ClientSummary>> fetchClients({
    required String orgId,
    required bool simulated,
  }) async {
    lastOrgId = orgId;
    simulatedFlag = simulated;
    return _results;
  }
}

void main() {
  setUp(() {
    SupabaseService.resetForTesting();
    SupabaseService.injectClient(_MockSupabaseClient(), simulated: true);
  });

  test('clientsProvider fetches data from repository with auth context',
      () async {
    final fakeRepo = _FakeClientsRepository(const [
      ClientSummary(
        id: 'c1',
        displayName: 'Client One',
        email: 'one@test.dev',
        type: 'b2b',
      ),
    ]);

    final container = ProviderContainer(overrides: [
      authControllerProvider.overrideWith(
        (ref) => _FakeAuthController(
          const AppAuth(
            userId: 'user-123',
            email: 'user@test.dev',
            emailVerified: true,
            orgId: 'tenant-x',
            role: 'admin',
          ),
        ),
      ),
      clientsRepositoryProvider.overrideWithValue(fakeRepo),
    ]);

    addTearDown(container.dispose);

    final result = await container.read(clientsProvider.future);

    expect(result, hasLength(1));
    expect(result.first.displayName, 'Client One');
    expect(fakeRepo.lastOrgId, 'tenant-x');
    expect(fakeRepo.simulatedFlag, isTrue);
  });
}
