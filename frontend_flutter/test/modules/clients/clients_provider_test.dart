import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oasis/modules/clients/clients_injection.dart';
import 'package:oasis/modules/clients/domain/entities/client_summary.dart';
import 'package:oasis/modules/clients/domain/repositories/clients_repository.dart';
import 'package:oasis/modules/clients/presentation/providers/clients_provider.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _FakeAuthController extends AuthController {
  _FakeAuthController(AppAuth? initial) : super() {
    state = initial;
  }
}

class _FakeClientsRepository implements IClientsRepository {
  _FakeClientsRepository(this._results);

  final List<ClientSummary> _results;
  bool? simulatedFlag;
  String? lastOrgId;

  @override
  Future<List<ClientSummary>> list({
    required String orgId,
    bool simulated = false,
  }) async {
    lastOrgId = orgId;
    simulatedFlag = simulated;
    return _results;
  }

  @override
  Future<ClientSummary> create({
    required String orgId,
    required ClientSummary client,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> delete({required String id, required String orgId}) {
    throw UnimplementedError();
  }

  @override
  Future<ClientSummary> update({
    required String id,
    required ClientSummary client,
  }) {
    throw UnimplementedError();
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
