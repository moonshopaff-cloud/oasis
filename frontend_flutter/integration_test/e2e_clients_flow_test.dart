import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oasis/core/router/guards.dart';
import 'package:oasis/modules/clients/clients_injection.dart';
import 'package:oasis/modules/clients/data/mappers/client_mapper.dart';
import 'package:oasis/modules/clients/data/repositories/supabase_clients_repository.dart';
import 'package:oasis/modules/clients/domain/entities/client_summary.dart';
import 'package:oasis/modules/clients/presentation/providers/clients_provider.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _IntegrationClientsRepository extends SupabaseClientsRepository {
  _IntegrationClientsRepository(this.gateway)
      : super(gateway: gateway, mapper: const ClientMapper());

  final InMemoryTableGateway gateway;

  @override
  Future<List<ClientSummary>> list({
    required String orgId,
    bool simulated = false,
  }) {
    return super.list(
      orgId: orgId,
      simulated: false,
    );
  }
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.repository});

  final SupabaseClientsRepository repository;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        clientsRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        routes: {
          '/login': (context) => const _LoginScreen(),
          '/dashboard': (context) => const _DashboardScreen(),
          '/clients': (context) => const _ClientsScreen(),
        },
        initialRoute: '/login',
      ),
    );
  }
}

class _LoginScreen extends ConsumerWidget {
  const _LoginScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: ElevatedButton(
          key: const Key('login-button'),
          onPressed: () async {
            await ref
                .read(authControllerProvider.notifier)
                .signIn('demo@oasis.test', 'password');
            if (context.mounted) {
              Navigator.pushReplacementNamed(context, '/dashboard');
            }
          },
          child: const Text('Se connecter'),
        ),
      ),
    );
  }
}

class _DashboardScreen extends ConsumerWidget {
  const _DashboardScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Bienvenue ${auth?.email ?? ''}'),
            ElevatedButton(
              key: const Key('open-clients'),
              onPressed: () => Navigator.pushNamed(context, '/clients'),
              child: const Text('Ouvrir Clients'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              key: const Key('logout-button'),
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).signOut();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                }
              },
              child: const Text('Se deconnecter'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientsScreen extends ConsumerWidget {
  const _ClientsScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientsAsync = ref.watch(clientsProvider);
    final auth = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Clients')),
      body: clientsAsync.when(
        data: (clients) {
          return Column(
            children: [
              ElevatedButton(
                key: const Key('add-client'),
                onPressed: () async {
                  final repo = ref.read(clientsRepositoryProvider);
                  await repo.create(
                    orgId: auth?.orgId ?? 'tenant-test',
                    client: const ClientSummary(
                      id: 'integration-client',
                      displayName: 'Integration Client',
                      email: 'integration@oasis.test',
                      type: 'b2b',
                    ),
                  );
                  ref.invalidate(clientsProvider);
                },
                child: const Text('Ajouter un client'),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: clients.length,
                  itemBuilder: (context, index) {
                    final client = clients[index];
                    return ListTile(
                      key: ValueKey('client-${client.id}'),
                      title: Text(client.displayName),
                      subtitle: Text(client.email),
                      trailing: IconButton(
                        key: ValueKey('delete-${client.id}'),
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await ref.read(clientsRepositoryProvider).delete(
                                id: client.id,
                                orgId: auth?.orgId ?? 'tenant-test',
                              );
                          ref.invalidate(clientsProvider);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('$error')),
      ),
    );
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SupabaseService.resetForTesting();
    SupabaseService.injectClient(_MockSupabaseClient(), simulated: true);
  });

  testWidgets('login -> dashboard -> clients CRUD -> logout flow',
      (tester) async {
    final gateway = InMemoryTableGateway();
    final repository = _IntegrationClientsRepository(gateway);

    await tester.pumpWidget(_TestApp(repository: repository));

    expect(find.text('Login'), findsOneWidget);

    await tester.tap(find.byKey(const Key('login-button')));
    await tester.pumpAndSettle();

    // Guard checks
    expect(
      AuthGuard.redirectIfUnauthenticated(
        isAuthenticated: true,
        currentPath: '/dashboard',
      ),
      isNull,
    );
    expect(
      RoleGuard.redirectIfUnauthorized(
        userRole: 'admin',
        allowedRoles: const ['admin', 'owner'],
      ),
      isNull,
    );
    expect(
      PlanGuard.redirectIfInsufficientPlan(
        userPlan: 'pro',
        allowedPlans: const ['starter', 'pro'],
      ),
      isNull,
    );

    expect(find.text('Dashboard'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-clients')));
    await tester.pumpAndSettle();

    expect(find.text('Clients'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-client')));
    await tester.pumpAndSettle();

    final clientsAfterCreate = await repository.list(
      orgId: 'simulated-org',
      simulated: false,
    );
    expect(
      clientsAfterCreate.any((c) => c.displayName == 'Integration Client'),
      isTrue,
    );

    final createdClient = clientsAfterCreate
        .firstWhere((c) => c.displayName == 'Integration Client');

    await tester.tap(find.byKey(ValueKey('delete-${createdClient.id}')));
    await tester.pumpAndSettle();

    final clientsAfterDelete = await repository.list(
      orgId: 'simulated-org',
      simulated: false,
    );
    expect(clientsAfterDelete.any((c) => c.id == createdClient.id), isFalse);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('logout-button')));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });
}
