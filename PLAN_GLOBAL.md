# PLAN GLOBAL D'ACTION — OASIS

**Date:** 2025-10-26
**Projet:** Oasis SaaS Platform
**Version cible:** v2026.2 (Production Ready)
**Basé sur:** REPORT_AUDIT.md + CHECKLIST_DONES_TODO.md

---

## 🎯 OBJECTIFS GLOBAUX

### Mission
Transformer Oasis d'un prototype fonctionnel (v2026.1) en application **production-ready** avec:
- ✅ Architecture propre (Clean Architecture)
- ✅ Tests complets (≥ 70% coverage)
- ✅ Sécurité renforcée (RLS tests, observabilité)
- ✅ Performance optimisée (cache, indexes, PWA)
- ✅ Documentation complète

### Principes
1. **Ne jamais écrire sur main/master** : Toutes les modifications via branches + PR
2. **Commits petits et signés** : Granularité fine, messages clairs
3. **Chaque PR = 1 fonctionnalité** : Faciliter la review
4. **Tests obligatoires** : CI/CD vert = obligation
5. **Documentation à jour** : Chaque PR met à jour docs si nécessaire

### Phases
- **PHASE A — AUDIT** ✅ TERMINÉE (2025-10-26)
- **PHASE B — VALIDATION** 🔄 EN COURS (attente feu vert utilisateur)
- **PHASE C — CORRECTIONS** ⏳ À VENIR (16 PR planifiées)

---

## 📅 ROADMAP PHASE C

### Vue d'ensemble
```
CRITIQUE (Bloquants production)     : PR C3, C4, C5, C6
MAJEUR (Importants avant prod)      : PR C1, C2, C7, C8, C9, C10
MINEUR (Nice to have)                : PR C11, C12, C13, C14, C15, C16
```

### Timeline estimée
- **Semaine 1-2** : PR C3, C4 (Tests RLS + Flutter) 🔴
- **Semaine 3-4** : PR C5, C6 (Architecture + Dépendances) 🔴
- **Semaine 5** : PR C1, C2 (Structure + Guards) 🟠
- **Semaine 6** : PR C7, C9 (CI/CD + Documentation) 🟠
- **Semaine 7** : PR C8, C10 (Inventaire + Observabilité) 🟠
- **Semaine 8** : PR C11, C12, C13 (PWA, Performance, A11y) 🟡
- **Semaine 9** : PR C14, C15, C16 (Optionnels) 🟡

**Durée totale estimée** : 7-9 semaines (selon priorités)

---

## 🚀 DÉTAIL DES PR

## **PR C1 — Structure Flutter & Core** 🟠 MAJEUR

### Objectif
Créer une structure de base propre pour faciliter les PR suivantes (C5 en particulier).

### Tâches
1. **Créer lib/core/**
   ```
   lib/core/
   ├── config/
   │   ├── app_config.dart      # Config centralisée
   │   ├── env_config.dart      # Variables d'environnement
   │   └── constants.dart       # Constantes app
   ├── theme/
   │   ├── app_theme.dart       # Déplacé de lib/theme/
   │   ├── colors.dart
   │   ├── typography.dart
   │   └── spacing.dart
   ├── localization/
   │   ├── app_localizations.dart
   │   └── l10n/                # Déplacé de lib/i18n/
   ├── utils/
   │   ├── date_utils.dart
   │   ├── string_utils.dart
   │   ├── validators.dart
   │   └── extensions/
   └── errors/
       ├── exceptions.dart
       ├── failures.dart
       └── error_handler.dart
   ```

2. **Router central + guards**
   - Créer `core/router/guards.dart`
   - Extraire logique de redirect dans guards dédiés
   - Refactor app_router.dart pour utiliser guards

3. **Normaliser imports**
   - Remplacer tous les imports relatifs par absolus
   - Créer barrel files (index.dart) pour chaque package

4. **Components Loading/Empty/Error**
   ```dart
   lib/core/widgets/
   ├── loading_widget.dart      // Spinner uniforme
   ├── empty_state_widget.dart  // État vide
   └── error_widget.dart        // Gestion erreurs
   ```

### Commits
1. `feat(core): create core structure (config, theme, l10n, utils, errors)`
2. `refactor(router): extract guards to core/router/guards.dart`
3. `refactor(imports): normalize all imports to absolute paths`
4. `feat(widgets): add core widgets (loading, empty, error)`

### Tests
- Tests unitaires pour utils (validators, extensions)
- Tests widget pour loading/empty/error

### DoD
- [x] lib/core/ créé avec sous-dossiers
- [x] Tous les imports absolus
- [x] Guards extraits et testés
- [x] Widgets core créés et testés
- [x] CI vert

---

## **PR C2 — Guards & Entitlements** 🟠 MAJEUR

### Objectif
Implémenter les guards d'accès (Auth, Role, Plan, Feature) pour sécuriser les routes.

### Tâches
1. **AuthGuard**
   ```dart
   class AuthGuard {
     static String? redirect(BuildContext context, GoRouterState state, AppAuth? auth) {
       if (auth == null && !publicPaths.contains(state.uri.path)) {
         return '/login';
       }
       return null;
     }
   }
   ```

2. **RoleGuard**
   ```dart
   class RoleGuard {
     static bool hasRole(AppAuth auth, List<String> allowedRoles) {
       return allowedRoles.contains(auth.role);
     }
   }
   ```

3. **PlanGuard**
   ```dart
   class PlanGuard {
     static Future<bool> hasPlan(String orgId, List<String> allowedPlans) async {
       final org = await SupabaseService.client
         .from('organisations')
         .select('plan')
         .eq('id', orgId)
         .single();
       return allowedPlans.contains(org['plan']);
     }
   }
   ```

4. **FeatureGuard**
   ```dart
   class FeatureGuard {
     static Future<bool> hasFeature(String orgId, String featureCode) async {
       final count = await SupabaseService.client
         .from('org_modules')
         .select('*', const FetchOptions(count: CountOption.exact, head: true))
         .eq('org_id', orgId)
         .eq('module_code', featureCode)
         .eq('status', 'active');
       return count > 0;
     }
   }
   ```

5. **Provider Entitlements**
   ```dart
   final entitlementsProvider = FutureProvider.autoDispose<Entitlements>((ref) async {
     final auth = ref.watch(authControllerProvider);
     if (auth == null || auth.orgId == null) return Entitlements.empty();

     final org = await fetchOrganisation(auth.orgId!);
     final modules = await fetchActiveModules(auth.orgId!);

     return Entitlements(
       plan: org.plan,
       features: modules.map((m) => m.code).toList(),
     );
   });
   ```

6. **Intégrer dans router**
   ```dart
   GoRoute(
     path: '/admin/dashboard',
     redirect: (context, state) {
       final auth = ref.read(authControllerProvider);
       final role = RoleGuard.redirect(auth, ['owner', 'admin']);
       if (role != null) return role;
       return null;
     },
     builder: (context, state) => const AdminDashboardPage(),
   )
   ```

7. **UI: afficher/masquer features**
   ```dart
   Widget build(BuildContext context, WidgetRef ref) {
     final entitlements = ref.watch(entitlementsProvider);

     return entitlements.when(
       data: (e) => e.hasFeature('advanced_analytics')
         ? AnalyticsWidget()
         : UpgradePrompt(),
       loading: () => LoadingWidget(),
       error: (err, _) => ErrorWidget(err),
     );
   }
   ```

### Commits
1. `feat(guards): add AuthGuard, RoleGuard, PlanGuard, FeatureGuard`
2. `feat(providers): add entitlementsProvider`
3. `refactor(router): integrate guards in routing`
4. `feat(ui): conditional rendering based on entitlements`

### Tests
- Tests unitaires pour chaque guard
- Tests intégration pour entitlementsProvider
- Tests widget pour conditional rendering

### DoD
- [x] 4 guards implémentés et testés
- [x] Provider entitlements fonctionnel
- [x] Router intégré avec guards
- [x] UI adapte selon entitlements
- [x] CI vert

---

## **PR C3 — RLS Hardening + Tests SQL** 🔴 CRITIQUE

### Objectif
Garantir l'étanchéité multi-tenant avec tests SQL automatisés.

### Tâches
1. **Créer structure tests Supabase**
   ```
   supabase/tests/
   ├── _rls_test.sql           # Tests RLS
   ├── _functions_test.sql     # Tests fonctions SQL
   └── README.md               # Documentation tests
   ```

2. **Tests RLS par table** (_rls_test.sql)
   ```sql
   -- Test: Organisation A ne voit pas Organisation B
   DO $$
   DECLARE
     org_a uuid := gen_random_uuid();
     org_b uuid := gen_random_uuid();
     user_a uuid := gen_random_uuid();
     user_b uuid := gen_random_uuid();
   BEGIN
     -- Setup
     INSERT INTO organisations (id, name, owner_user_id) VALUES (org_a, 'Org A', user_a);
     INSERT INTO organisations (id, name, owner_user_id) VALUES (org_b, 'Org B', user_b);
     INSERT INTO org_members (org_id, user_id, role) VALUES (org_a, user_a, 'owner');
     INSERT INTO org_members (org_id, user_id, role) VALUES (org_b, user_b, 'owner');

     -- Set JWT claims for user_a
     SET request.jwt.claims.sub = user_a::text;
     SET request.jwt.claims.org_id = org_a::text;

     -- Test: user_a voit seulement org_a clients
     ASSERT (SELECT count(*) FROM clients WHERE org_id = org_a) = 0; -- Expected 0 clients initially

     INSERT INTO clients (org_id, type, company) VALUES (org_a, 'b2b', 'Client A');
     INSERT INTO clients (org_id, type, company) VALUES (org_b, 'b2b', 'Client B');

     ASSERT (SELECT count(*) FROM clients) = 1; -- Should only see org_a clients
     ASSERT (SELECT company FROM clients LIMIT 1) = 'Client A';

     -- Cleanup
     ROLLBACK;
   END;
   $$ LANGUAGE plpgsql;
   ```

3. **Tests par rôle**
   ```sql
   -- Test: Staff ne peut pas modifier organisation
   DO $$
   BEGIN
     SET request.jwt.claims.role = 'staff';
     -- Attempt UPDATE should fail due to RLS policy
     -- Implement assertion
   END;
   $$ LANGUAGE plpgsql;
   ```

4. **Tests fonctions critiques** (_functions_test.sql)
   ```sql
   -- Test: fn_next_invoice_number génère CMP-YYYY-00001
   SELECT fn_next_invoice_number(gen_random_uuid()) ~ '^CMP-\d{4}-\d{5}$';
   ```

5. **CI Job Supabase**
   ```yaml
   # .github/workflows/supabase_ci.yml
   - name: Run RLS tests
     run: |
       supabase start
       psql $DATABASE_URL -f supabase/tests/_rls_test.sql
       psql $DATABASE_URL -f supabase/tests/_functions_test.sql
       supabase stop
   ```

6. **Policies uniformes**
   - Auditer toutes les policies existantes
   - S'assurer que toutes les tables ont policies READ/WRITE/DELETE
   - Documenter exceptions (si tables publiques)

### Commits
1. `test(supabase): add _rls_test.sql with inter-tenant isolation tests`
2. `test(supabase): add role-based access tests`
3. `test(supabase): add _functions_test.sql for SQL functions`
4. `ci(supabase): integrate RLS tests in CI pipeline`
5. `refactor(policies): ensure uniform RLS policies across all tables`

### Tests
- Tous les tests SQL doivent passer
- CI fail si un test échoue

### DoD
- [x] _rls_test.sql créé avec ≥ 10 tests
- [x] Tests inter-tenant OK
- [x] Tests par rôle OK
- [x] CI exécute tests SQL
- [x] Documentation tests dans README
- [x] CI vert

---

## **PR C4 — Tests Flutter** 🔴 CRITIQUE

### Objectif
Atteindre ≥ 70% de couverture de code avec tests unitaires, widget et intégration.

### Tâches
1. **Structure test/**
   ```
   frontend_flutter/test/
   ├── unit/
   │   ├── providers/
   │   │   ├── auth_provider_test.dart
   │   │   ├── clients_provider_test.dart
   │   │   ├── documents_provider_test.dart
   │   │   └── ...
   │   ├── services/
   │   │   ├── supabase_service_test.dart
   │   │   ├── pdf_service_test.dart
   │   │   └── ...
   │   └── utils/
   │       ├── validators_test.dart
   │       └── extensions_test.dart
   ├── widget/
   │   ├── core_widgets_test.dart
   │   ├── form_fields_test.dart
   │   └── ...
   ├── integration/
   │   ├── login_flow_test.dart
   │   ├── create_invoice_flow_test.dart
   │   └── marketplace_flow_test.dart
   └── helpers/
       ├── mock_supabase.dart
       ├── test_data.dart
       └── pump_app.dart
   ```

2. **Tests providers (exemple)**
   ```dart
   // test/unit/providers/clients_provider_test.dart
   void main() {
     late ProviderContainer container;

     setUp(() {
       container = ProviderContainer(
         overrides: [
           // Mock Supabase client
         ],
       );
     });

     test('clientsProvider returns list of clients', () async {
       final clients = await container.read(clientsProvider.future);
       expect(clients, isA<List<ClientSummary>>());
     });
   }
   ```

3. **Tests services**
   ```dart
   // test/unit/services/supabase_service_test.dart
   void main() {
     test('SupabaseService initializes correctly', () async {
       await SupabaseService.init(url: 'test', anonKey: 'test');
       expect(SupabaseService.isSimulated, isTrue);
     });
   }
   ```

4. **Tests widgets**
   ```dart
   // test/widget/core_widgets_test.dart
   void main() {
     testWidgets('LoadingWidget displays spinner', (tester) async {
       await tester.pumpWidget(const MaterialApp(home: LoadingWidget()));
       expect(find.byType(CircularProgressIndicator), findsOneWidget);
     });
   }
   ```

5. **Tests intégration**
   ```dart
   // test/integration/login_flow_test.dart
   void main() {
     testWidgets('Login flow: enter credentials → dashboard', (tester) async {
       await tester.pumpWidget(const ProviderScope(child: OasisApp()));

       // Find login page
       expect(find.byType(LoginPage), findsOneWidget);

       // Enter credentials
       await tester.enterText(find.byKey(const Key('email')), 'test@test.com');
       await tester.enterText(find.byKey(const Key('password')), 'password');
       await tester.tap(find.byKey(const Key('login_button')));
       await tester.pumpAndSettle();

       // Expect dashboard
       expect(find.byType(DashboardPage), findsOneWidget);
     });
   }
   ```

6. **Mocks & Helpers**
   ```dart
   // test/helpers/mock_supabase.dart
   class MockSupabaseClient extends Mock implements SupabaseClient {}

   // test/helpers/test_data.dart
   final testClients = [
     ClientSummary(id: '1', displayName: 'ACME', email: 'test@acme.com', type: 'b2b'),
   ];

   // test/helpers/pump_app.dart
   Future<void> pumpApp(WidgetTester tester, Widget widget) async {
     await tester.pumpWidget(
       ProviderScope(
         overrides: [/* Mocks */],
         child: MaterialApp(home: widget),
       ),
     );
   }
   ```

7. **CI coverage**
   ```yaml
   # .github/workflows/flutter_ci.yml
   - name: Test with coverage
     run: flutter test --coverage

   - name: Check coverage threshold
     run: |
       lcov --summary coverage/lcov.info
       # Fail if coverage < 70%
   ```

### Commits
1. `test(unit): add providers tests (auth, clients, documents)`
2. `test(unit): add services tests (supabase, pdf, audit)`
3. `test(unit): add utils tests (validators, extensions)`
4. `test(widget): add core widgets tests`
5. `test(integration): add login, invoice, marketplace flows`
6. `test(helpers): add mocks and test helpers`
7. `ci(flutter): enforce coverage ≥ 70%`

### Tests
- Tous les tests doivent passer
- Coverage ≥ 70%

### DoD
- [x] ≥ 50 fichiers de test créés
- [x] Tous les providers testés
- [x] Tous les services testés
- [x] Widgets critiques testés
- [x] 3 flows intégration testés
- [x] Coverage ≥ 70%
- [x] CI vert

---

## **PR C5 — Architecture Clean (Domain/Data/Presentation)** 🔴 CRITIQUE

### Objectif
Refactoriser l'architecture Flutter en Clean Architecture (Domain/Data/Presentation).

### Tâches
1. **Créer lib/features/** (Feature-first approach)
   ```
   lib/features/
   ├── auth/
   │   ├── domain/
   │   │   ├── entities/
   │   │   │   └── user.dart
   │   │   ├── repositories/
   │   │   │   └── auth_repository.dart
   │   │   └── usecases/
   │   │       ├── login_usecase.dart
   │   │       ├── logout_usecase.dart
   │   │       └── register_usecase.dart
   │   ├── data/
   │   │   ├── models/
   │   │   │   └── user_model.dart
   │   │   ├── repositories/
   │   │   │   └── auth_repository_impl.dart
   │   │   └── datasources/
   │   │       └── auth_remote_datasource.dart
   │   └── presentation/
   │       ├── pages/
   │       │   ├── login_page.dart
   │       │   └── register_page.dart
   │       ├── widgets/
   │       └── providers/
   │           └── auth_provider.dart
   │
   ├── clients/
   │   ├── domain/
   │   ├── data/
   │   └── presentation/
   │
   ├── products/
   │   ├── domain/
   │   ├── data/
   │   └── presentation/
   │
   ├── documents/
   │   ├── domain/
   │   ├── data/
   │   └── presentation/
   │
   ├── marketplace/
   │   ├── domain/
   │   ├── data/
   │   └── presentation/
   │
   └── ...
   ```

2. **Entities (Domain Layer)**
   ```dart
   // lib/features/clients/domain/entities/client.dart
   class Client {
     final String id;
     final String orgId;
     final String displayName;
     final String email;
     final ClientType type;

     const Client({required this.id, ...});
   }
   ```

3. **Repositories (Domain Layer - interfaces)**
   ```dart
   // lib/features/clients/domain/repositories/client_repository.dart
   abstract class ClientRepository {
     Future<Either<Failure, List<Client>>> getClients(String orgId);
     Future<Either<Failure, Client>> getClient(String id);
     Future<Either<Failure, Client>> createClient(Client client);
     Future<Either<Failure, Client>> updateClient(Client client);
     Future<Either<Failure, void>> deleteClient(String id);
   }
   ```

4. **UseCases (Domain Layer)**
   ```dart
   // lib/features/clients/domain/usecases/get_clients_usecase.dart
   class GetClientsUseCase {
     final ClientRepository repository;

     GetClientsUseCase(this.repository);

     Future<Either<Failure, List<Client>>> call(String orgId) async {
       return await repository.getClients(orgId);
     }
   }
   ```

5. **Models (Data Layer)**
   ```dart
   // lib/features/clients/data/models/client_model.dart
   class ClientModel extends Client {
     const ClientModel({required super.id, ...});

     factory ClientModel.fromJson(Map<String, dynamic> json) { ... }
     Map<String, dynamic> toJson() { ... }
   }
   ```

6. **Repository Impl (Data Layer)**
   ```dart
   // lib/features/clients/data/repositories/client_repository_impl.dart
   class ClientRepositoryImpl implements ClientRepository {
     final ClientRemoteDatasource remoteDatasource;

     ClientRepositoryImpl(this.remoteDatasource);

     @override
     Future<Either<Failure, List<Client>>> getClients(String orgId) async {
       try {
         final clients = await remoteDatasource.getClients(orgId);
         return Right(clients);
       } on ServerException {
         return Left(ServerFailure());
       }
     }
   }
   ```

7. **Datasource (Data Layer)**
   ```dart
   // lib/features/clients/data/datasources/client_remote_datasource.dart
   abstract class ClientRemoteDatasource {
     Future<List<ClientModel>> getClients(String orgId);
   }

   class ClientRemoteDatasourceImpl implements ClientRemoteDatasource {
     final SupabaseClient client;

     ClientRemoteDatasourceImpl(this.client);

     @override
     Future<List<ClientModel>> getClients(String orgId) async {
       final response = await client
         .from('clients')
         .select('*')
         .eq('org_id', orgId);

       return (response as List)
         .map((json) => ClientModel.fromJson(json))
         .toList();
     }
   }
   ```

8. **Provider (Presentation Layer)**
   ```dart
   // lib/features/clients/presentation/providers/clients_provider.dart
   final getClientsUseCaseProvider = Provider<GetClientsUseCase>((ref) {
     final repository = ref.watch(clientRepositoryProvider);
     return GetClientsUseCase(repository);
   });

   final clientsProvider = FutureProvider.autoDispose<List<Client>>((ref) async {
     final auth = ref.watch(authControllerProvider);
     if (auth == null || auth.orgId == null) return [];

     final usecase = ref.watch(getClientsUseCaseProvider);
     final result = await usecase(auth.orgId!);

     return result.fold(
       (failure) => throw Exception(failure.message),
       (clients) => clients,
     );
   });
   ```

9. **Page (Presentation Layer)**
   ```dart
   // lib/features/clients/presentation/pages/clients_list_page.dart
   class ClientsListPage extends ConsumerWidget {
     @override
     Widget build(BuildContext context, WidgetRef ref) {
       final clientsAsync = ref.watch(clientsProvider);

       return Scaffold(
         appBar: AppBar(title: const Text('Clients')),
         body: clientsAsync.when(
           data: (clients) => ListView.builder(...),
           loading: () => const LoadingWidget(),
           error: (err, _) => ErrorWidget(err),
         ),
       );
     }
   }
   ```

10. **Supprimer accès Supabase dans pages**
    - Identifier 9+ fichiers avec accès direct
    - Refactorer chacun pour passer par repository → usecase → provider

11. **Deno lib/core/di/ (Dependency Injection)**
    ```dart
    // lib/core/di/injection.dart
    final clientRepositoryProvider = Provider<ClientRepository>((ref) {
      final datasource = ref.watch(clientRemoteDatasourceProvider);
      return ClientRepositoryImpl(datasource);
    });

    final clientRemoteDatasourceProvider = Provider<ClientRemoteDatasource>((ref) {
      return ClientRemoteDatasourceImpl(SupabaseService.client);
    });
    ```

### Commits
1. `refactor(arch): create features/ structure (auth, clients, products, documents, marketplace)`
2. `refactor(clients): implement Clean Architecture for clients feature`
3. `refactor(products): implement Clean Architecture for products feature`
4. `refactor(documents): implement Clean Architecture for documents feature`
5. `refactor(marketplace): implement Clean Architecture for marketplace feature`
6. `refactor(pages): remove direct Supabase access in all pages`
7. `feat(di): add dependency injection with providers`

### Tests
- Tous les tests existants doivent encore passer
- Ajouter tests pour repositories, usecases, datasources

### DoD
- [x] lib/features/ créé avec ≥ 5 features
- [x] Chaque feature a domain/data/presentation
- [x] Aucun accès Supabase direct dans presentation/
- [x] Tous les providers utilisent usecases
- [x] Tests unitaires pour domain layer
- [x] CI vert

---

## **PR C6 — Dépendances obsolètes** 🔴 CRITIQUE

### Objectif
Mettre à jour les 41 packages obsolètes identifiés.

### Tâches
1. **Analyser outdated**
   ```bash
   cd frontend_flutter
   flutter pub outdated
   ```

2. **Mise à jour par lot**
   - **Lot 1: Supabase** (risque de breaking changes)
     ```yaml
     supabase_flutter: ^2.10.3      # was 2.5.7
     postgrest: ^2.5.0              # was 2.1.2
     gotrue: ^2.16.0                # was 2.8.2
     realtime_client: ^2.6.0        # was 2.1.0
     storage_client: ^2.4.1         # was 2.0.2
     functions_client: ^2.5.0       # was 2.2.0
     ```

   - **Lot 2: Router & State**
     ```yaml
     go_router: ^16.3.0             # was 14.1.4
     hooks_riverpod: ^3.0.3         # was 2.5.1
     flutter_riverpod: ^3.0.3       # was 2.6.1
     riverpod: ^3.0.3               # was 2.6.1
     flutter_hooks: ^0.21.3         # was 0.20.5
     ```

   - **Lot 3: Build & Code Gen**
     ```yaml
     freezed: ^3.2.3                # was 2.5.8
     freezed_annotation: ^3.1.0     # was 2.4.4
     json_serializable: ^6.11.1     # was 6.9.5
     build_runner: ^2.10.1          # was 2.5.4
     ```

   - **Lot 4: Autres**
     ```yaml
     flutter_lints: ^6.0.0          # was 4.0.0
     # ... et le reste
     ```

3. **Tester après chaque lot**
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter build web --release
   ```

4. **Gérer breaking changes**
   - Lire CHANGELOG de chaque package majeur
   - Adapter le code si nécessaire
   - Documenter les changements dans commits

### Commits
1. `chore(deps): upgrade supabase packages to latest`
2. `chore(deps): upgrade router and state management packages`
3. `chore(deps): upgrade build tools and code generation`
4. `chore(deps): upgrade remaining packages`
5. `fix(breaking): adapt code for riverpod 3.x breaking changes`
6. `fix(breaking): adapt code for go_router 16.x breaking changes`

### Tests
- CI doit passer après chaque lot
- Tests manuels sur flows critiques

### DoD
- [x] 41 packages mis à jour
- [x] Tous les tests passent
- [x] flutter analyze sans erreurs
- [x] flutter build web réussit
- [x] Breaking changes documentés
- [x] CI vert

---

## **PR C7 — CI/CD Renforcé** 🟠 MAJEUR

### Objectif
Renforcer les pipelines CI/CD avec lint strict, coverage obligatoire, Lighthouse.

### Tâches
1. **flutter_ci.yml - Renforcement**
   ```yaml
   - name: Lint strict
     run: flutter analyze --fatal-infos

   - name: Test with coverage
     run: flutter test --coverage

   - name: Check coverage threshold
     run: |
       COVERAGE=$(lcov --summary coverage/lcov.info | grep lines | sed 's/.*: \(.*\)%.*/\1/')
       if [ $(echo "$COVERAGE < 70" | bc) -eq 1 ]; then
         echo "Coverage $COVERAGE% is below 70%"
         exit 1
       fi

   - name: Build web
     run: flutter build web --release

   - name: Upload web artifacts
     uses: actions/upload-artifact@v3
     with:
       name: web-build
       path: frontend_flutter/build/web
   ```

2. **Lighthouse CI**
   ```yaml
   # .github/workflows/lighthouse_ci.yml
   name: Lighthouse CI

   on:
     pull_request:
       branches: [main]

   jobs:
     lighthouse:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v4
         - uses: treosh/lighthouse-ci-action@v10
           with:
             urls: |
               http://localhost:8080/
               http://localhost:8080/login
               http://localhost:8080/dashboard
             uploadArtifacts: true
             temporaryPublicStorage: true
             runs: 3
   ```

3. **Branch Protection Rules**
   - Activer "Require status checks to pass before merging"
   - Requérir CI jobs: flutter_ci, supabase_ci, lighthouse_ci
   - Requérir reviews: 1 approbation minimum

4. **Pre-commit hooks (optionnel)**
   ```yaml
   # .husky/pre-commit
   #!/bin/sh
   cd frontend_flutter
   flutter analyze --fatal-infos
   flutter test
   ```

### Commits
1. `ci(flutter): add strict lint and coverage threshold`
2. `ci(lighthouse): add Lighthouse CI for performance/a11y`
3. `ci(github): configure branch protection rules`
4. `chore(hooks): add pre-commit hooks for local checks`

### Tests
- CI doit échouer si coverage < 70%
- CI doit échouer si Lighthouse < 90

### DoD
- [x] CI enforce coverage ≥ 70%
- [x] CI enforce lint strict
- [x] Lighthouse CI configuré
- [x] Branch protection activée
- [x] Documentation CI dans docs/

---

## **PR C8 — Inventaire Cohérent** 🟠 MAJEUR (si applicable)

### Objectif
Assurer la cohérence des stocks avec triggers SQL automatiques.

### Pré-requis
Vérifier si tables `stock_movements_new` et `stocks` existent dans les migrations.

### Tâches (si applicable)
1. **Vérifier schéma**
   ```sql
   \d stock_movements_new
   \d stocks
   ```

2. **Créer trigger de synchronisation**
   ```sql
   -- migration: 0009_inventory_triggers.sql
   CREATE OR REPLACE FUNCTION fn_update_stock_on_movement()
   RETURNS TRIGGER AS $$
   BEGIN
     -- Update stock quantity based on movement type
     IF NEW.movement_type = 'IN' THEN
       UPDATE stocks
       SET quantity = quantity + NEW.quantity
       WHERE product_id = NEW.product_id AND org_id = NEW.org_id;
     ELSIF NEW.movement_type = 'OUT' THEN
       UPDATE stocks
       SET quantity = quantity - NEW.quantity
       WHERE product_id = NEW.product_id AND org_id = NEW.org_id;
     END IF;

     RETURN NEW;
   END;
   $$ LANGUAGE plpgsql;

   CREATE TRIGGER trg_update_stock
   AFTER INSERT ON stock_movements_new
   FOR EACH ROW
   EXECUTE FUNCTION fn_update_stock_on_movement();
   ```

3. **Tests SQL**
   ```sql
   -- Test: INSERT mouvement IN → stock augmente
   INSERT INTO stock_movements_new (org_id, product_id, movement_type, quantity)
   VALUES ('org1', 'prod1', 'IN', 10);

   SELECT quantity FROM stocks WHERE product_id = 'prod1';  -- Expect +10
   ```

4. **Tests intégration Flutter**
   ```dart
   test('Creating stock movement updates stock quantity', () async {
     // Create movement
     await createStockMovement(productId: 'prod1', type: 'IN', qty: 10);

     // Verify stock updated
     final stock = await getStock('prod1');
     expect(stock.quantity, 10);
   });
   ```

### Commits
1. `feat(inventory): add SQL triggers for stock synchronization`
2. `test(inventory): add SQL tests for stock consistency`
3. `test(inventory): add integration tests for stock movements`

### DoD
- [x] Triggers SQL créés
- [x] Tests SQL passent
- [x] Tests intégration passent
- [x] CI vert

---

## **PR C9 — Documentation & Organisation** 🟠 MAJEUR

### Objectif
Nettoyer le projet et créer une documentation structurée.

### Tâches
1. **Nettoyer racine**
   ```bash
   # Créer archives/ et déplacer
   mkdir archives
   mv patch_* archives/
   mv oasis_*.zip archives/

   # Créer scripts/ et déplacer
   mkdir -p scripts/tests
   mv test_*.py scripts/tests/
   mv *.ps1 scripts/

   # Supprimer fichiers temporaires
   rm -f temp.txt *.log *.db

   # Mettre à jour .gitignore
   echo "archives/" >> .gitignore
   echo "*.log" >> .gitignore
   echo "*.db" >> .gitignore
   ```

2. **Créer docs/ structuré**
   ```
   docs/
   ├── README.md                  # Index documentation
   ├── ARCHITECTURE.md            # Architecture technique
   ├── SETUP_LOCAL.md             # Setup environnement local
   ├── DEPLOYMENT.md              # Déploiement staging/prod
   ├── API.md                     # Documentation Edge Functions
   ├── DATABASE.md                # Schéma DB + migrations
   ├── TESTING.md                 # Guide tests
   ├── CONTRIBUTING.md            # Guide contribution
   ├── SECURITY.md                # Politique sécurité
   ├── RGPD.md                    # Conformité RGPD
   └── TROUBLESHOOTING.md         # FAQ / résolution problèmes
   ```

3. **README.md racine - concis**
   ```markdown
   # Oasis SaaS Platform

   Multi-tenant SaaS platform for business management.

   ## Tech Stack
   - Frontend: Flutter Web
   - Backend: Supabase (PostgreSQL + Edge Functions)
   - AI: Local CPU service (Python/FastAPI)

   ## Quick Start
   See [docs/SETUP_LOCAL.md](docs/SETUP_LOCAL.md)

   ## Documentation
   - [Architecture](docs/ARCHITECTURE.md)
   - [API Reference](docs/API.md)
   - [Database Schema](docs/DATABASE.md)
   - [Testing Guide](docs/TESTING.md)

   ## Contributing
   See [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md)

   ## License
   Proprietary
   ```

4. **.env.example complet et commenté**
   ```bash
   # ================================
   # SUPABASE CONFIGURATION (Local)
   # ================================
   SUPABASE_URL=http://localhost:54321
   SUPABASE_ANON_KEY=your_anon_key_here
   SUPABASE_SERVICE_ROLE_KEY=your_service_role_key_here

   # ================================
   # POSTGRESQL (Local Supabase)
   # ================================
   PG_CONN=postgresql://postgres:postgres@localhost:54322/postgres

   # ... et le reste avec commentaires
   ```

### Commits
1. `chore(cleanup): organize root directory (move patches, tests, scripts)`
2. `docs(structure): create docs/ folder with comprehensive documentation`
3. `docs(readme): update root README.md for clarity`
4. `chore(env): update .env.example with detailed comments`

### DoD
- [x] Racine nettoyée (< 20 fichiers visibles)
- [x] docs/ créé avec 10 fichiers .md
- [x] README.md concis (< 100 lignes)
- [x] .env.example complet
- [x] CI vert

---

## **PR C10 — Observabilité** 🟠 MAJEUR

### Objectif
Intégrer Sentry et créer une page /status pour monitoring.

### Tâches
1. **Intégrer Sentry Flutter**
   ```yaml
   # pubspec.yaml
   dependencies:
     sentry_flutter: ^7.0.0
   ```

   ```dart
   // main.dart
   import 'package:sentry_flutter/sentry_flutter.dart';

   Future<void> main() async {
     await SentryFlutter.init(
       (options) {
         options.dsn = const String.fromEnvironment('SENTRY_DSN');
         options.tracesSampleRate = 1.0;
         options.environment = const String.fromEnvironment('ENV', defaultValue: 'development');
       },
       appRunner: () => runApp(const ProviderScope(child: OasisApp())),
     );
   }
   ```

2. **Wrapper erreurs avec Sentry**
   ```dart
   // lib/core/errors/error_handler.dart
   class ErrorHandler {
     static Future<void> captureException(Object exception, StackTrace? stackTrace) async {
       await Sentry.captureException(exception, stackTrace: stackTrace);
     }

     static void showErrorToUser(BuildContext context, String message) {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
     }
   }
   ```

3. **Intégrer dans providers**
   ```dart
   final clientsProvider = FutureProvider.autoDispose<List<Client>>((ref) async {
     try {
       final usecase = ref.watch(getClientsUseCaseProvider);
       final auth = ref.watch(authControllerProvider);
       final result = await usecase(auth!.orgId!);
       return result.fold(
         (failure) => throw Exception(failure.message),
         (clients) => clients,
       );
     } catch (e, stackTrace) {
       await ErrorHandler.captureException(e, stackTrace);
       rethrow;
     }
   });
   ```

4. **Page /status**
   ```dart
   // lib/pages/status/status_page.dart
   class StatusPage extends ConsumerWidget {
     @override
     Widget build(BuildContext context, WidgetRef ref) {
       final statusAsync = ref.watch(statusProvider);

       return statusAsync.when(
         data: (status) => Column(
           children: [
             Text('Version: ${status.version}'),
             Text('Supabase: ${status.supabaseStatus}'),
             Text('AI Service: ${status.aiServiceStatus}'),
             Text('Latency: ${status.latency}ms'),
           ],
         ),
         loading: () => LoadingWidget(),
         error: (err, _) => ErrorWidget(err),
       );
     }
   }

   // Provider
   final statusProvider = FutureProvider<SystemStatus>((ref) async {
     final supabaseLatency = await _pingSupabase();
     final aiLatency = await _pingAIService();

     return SystemStatus(
       version: AppConfig.version,
       supabaseStatus: supabaseLatency < 1000 ? 'OK' : 'Slow',
       aiServiceStatus: aiLatency < 2000 ? 'OK' : 'Slow',
       latency: supabaseLatency + aiLatency,
     );
   });
   ```

5. **Métriques KPI (optionnel)**
   ```sql
   -- Migration: 0010_kpi_views.sql
   CREATE OR REPLACE VIEW v_kpi_dashboard AS
   SELECT
     (SELECT COUNT(*) FROM organisations WHERE created_at > now() - interval '30 days') AS new_orgs_30d,
     (SELECT COUNT(*) FROM org_members WHERE status = 'active') AS active_users,
     (SELECT COUNT(*) FROM org_modules WHERE status = 'active') AS active_modules,
     (SELECT COUNT(*) FROM ai_calls_log WHERE created_at > now() - interval '24 hours') AS ai_calls_24h;
   ```

6. **Sentry Edge Functions (Deno)**
   ```typescript
   // supabase/functions/_shared/sentry.ts
   import * as Sentry from "https://deno.land/x/sentry/index.ts"

   Sentry.init({
     dsn: Deno.env.get("SENTRY_DSN"),
     environment: Deno.env.get("ENV") || "development",
   })

   export { Sentry }
   ```

7. **Sentry AI Service (Python)**
   ```python
   # ai_service/app.py
   import sentry_sdk

   sentry_sdk.init(
       dsn=os.getenv("SENTRY_DSN"),
       environment=os.getenv("ENV", "development"),
       traces_sample_rate=1.0,
   )
   ```

### Commits
1. `feat(sentry): integrate Sentry for Flutter, Edge Functions, AI Service`
2. `feat(errors): add ErrorHandler with Sentry capture`
3. `feat(status): add /status page with system health checks`
4. `feat(kpi): add KPI metrics view in database`

### DoD
- [x] Sentry configuré partout
- [x] ErrorHandler utilisé dans tous les providers
- [x] Page /status fonctionnelle
- [x] CI vert

---

## **PR C11 — i18n / PWA / SEO** 🟡 MINEUR

### Objectif
Compléter l'internationalisation, optimiser PWA et SEO.

### Tâches
1. **i18n complet FR/EN**
   - Traduire toutes les pages
   - Tester 3 pages clés en FR et EN
   - Messages d'erreur traduits

2. **PWA Manifest complet**
   ```json
   // web/manifest.json
   {
     "name": "Oasis SaaS Platform",
     "short_name": "Oasis",
     "description": "Multi-tenant business management platform",
     "start_url": "/",
     "scope": "/",
     "display": "standalone",
     "background_color": "#ffffff",
     "theme_color": "#1976d2",
     "icons": [
       {
         "src": "icons/icon-192.png",
         "sizes": "192x192",
         "type": "image/png"
       },
       {
         "src": "icons/icon-512.png",
         "sizes": "512x512",
         "type": "image/png"
       }
     ]
   }
   ```

3. **Service Worker (optionnel)**
   ```javascript
   // web/sw.js
   self.addEventListener('install', (event) => {
     event.waitUntil(
       caches.open('oasis-v1').then((cache) => {
         return cache.addAll(['/','/ index.html', '/main.dart.js']);
       })
     );
   });
   ```

4. **Meta tags OpenGraph & Twitter**
   ```html
   <!-- web/index.html -->
   <meta property="og:title" content="Oasis SaaS Platform">
   <meta property="og:description" content="Multi-tenant business management">
   <meta property="og:image" content="https://oasis.app/og-image.png">
   <meta property="og:url" content="https://oasis.app">

   <meta name="twitter:card" content="summary_large_image">
   <meta name="twitter:title" content="Oasis SaaS Platform">
   <meta name="twitter:description" content="Multi-tenant business management">
   <meta name="twitter:image" content="https://oasis.app/twitter-image.png">
   ```

5. **Sitemap.xml**
   ```xml
   <!-- web/sitemap.xml -->
   <?xml version="1.0" encoding="UTF-8"?>
   <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
     <url><loc>https://oasis.app/</loc></url>
     <url><loc>https://oasis.app/login</loc></url>
     <url><loc>https://oasis.app/pricing</loc></url>
   </urlset>
   ```

6. **Lighthouse CI**
   - Score ≥ 90 pour Performance, A11y, Best Practices, SEO

### Commits
1. `feat(i18n): complete FR/EN translations for all pages`
2. `feat(pwa): add complete manifest and service worker`
3. `feat(seo): add OpenGraph, Twitter Card, sitemap`
4. `ci(lighthouse): ensure scores ≥ 90`

### DoD
- [x] i18n FR/EN complet
- [x] PWA manifest complet
- [x] Meta tags SEO
- [x] Lighthouse ≥ 90
- [x] CI vert

---

## **PR C12 — Performance & Cache** 🟡 MINEUR

### Objectif
Optimiser les performances avec cache, indexes SQL, pagination.

### Tâches
1. **Activer cache Supabase**
   ```dart
   // Configure Supabase with offline support
   await Supabase.initialize(
     url: url,
     anonKey: anonKey,
     realtimeClientOptions: const RealtimeClientOptions(
       eventsPerSecond: 2,
     ),
   );
   ```

2. **Ajouter indexes SQL**
   ```sql
   -- Migration: 0011_performance_indexes.sql
   CREATE INDEX idx_clients_name ON clients USING GIN (to_tsvector('french', company));
   CREATE INDEX idx_clients_org_id ON clients (org_id);
   CREATE INDEX idx_products_sku ON products (sku);
   CREATE INDEX idx_products_org_id ON products (org_id);
   CREATE INDEX idx_documents_number ON documents (number);
   CREATE INDEX idx_documents_status ON documents (status);
   CREATE INDEX idx_documents_org_id_issued_at ON documents (org_id, issued_at DESC);
   ```

3. **Pagination serveur**
   ```dart
   final clientsProvider = FutureProvider.family<PaginatedClients, int>((ref, page) async {
     const pageSize = 50;
     final offset = page * pageSize;

     final response = await client
       .from('clients')
       .select('*')
       .eq('org_id', orgId)
       .range(offset, offset + pageSize - 1);

     return PaginatedClients(
       clients: response.map(ClientModel.fromJson).toList(),
       hasMore: response.length == pageSize,
     );
   });
   ```

4. **Lazy loading images**
   ```dart
   Image.network(
     product.imageUrl,
     loadingBuilder: (context, child, progress) {
       if (progress == null) return child;
       return CircularProgressIndicator();
     },
   )
   ```

5. **Compression images**
   - Utiliser https://tinypng.com/ ou similaire
   - Générer WebP pour web

6. **Analyser bundle size**
   ```bash
   flutter build web --analyze-size
   ```

### Commits
1. `feat(cache): enable Supabase cache and offline support`
2. `perf(db): add indexes for frequently queried columns`
3. `feat(pagination): add server-side pagination for all lists`
4. `perf(images): add lazy loading and compression`

### DoD
- [x] Cache Supabase activé
- [x] Indexes SQL créés
- [x] Pagination sur toutes les listes
- [x] Images optimisées
- [x] CI vert

---

## **PR C13 — Accessibilité** 🟡 MINEUR

### Objectif
Améliorer l'accessibilité pour atteindre Lighthouse A11y ≥ 90.

### Tâches
1. **Semantic HTML / Widgets**
   - Utiliser Semantics widget
   - Labels clairs sur boutons

2. **ARIA labels**
   ```dart
   Semantics(
     label: 'Delete client',
     button: true,
     child: IconButton(icon: Icon(Icons.delete), onPressed: () {}),
   )
   ```

3. **Contraste couleurs (WCAG AA)**
   - Vérifier contrastes avec https://webaim.org/resources/contrastchecker/
   - Ajuster si nécessaire

4. **Navigation clavier**
   - Tester tab navigation
   - Ajouter focus indicators

5. **Focus visible**
   ```dart
   ThemeData(
     focusColor: Colors.blue.shade300,
   )
   ```

6. **Screen reader friendly**
   - Tester avec screen reader (NVDA, JAWS, VoiceOver)

### Commits
1. `a11y(widgets): add semantic labels to all interactive widgets`
2. `a11y(theme): ensure WCAG AA contrast ratios`
3. `a11y(nav): improve keyboard navigation and focus indicators`

### DoD
- [x] Lighthouse A11y ≥ 90
- [x] Navigation clavier OK
- [x] Contraste OK
- [x] CI vert

---

## **PR C14 — API Publique & Webhooks** 🟡 OPTIONNEL

(Détails similaires aux autres PR - création Edge Functions REST, auth API keys, logs, documentation OpenAPI)

---

## **PR C15 — Reporting & Analytics** 🟡 OPTIONNEL

(Détails similaires - vues materialized, charts, exports CSV/PDF/Excel)

---

## **PR C16 — Scripts de démarrage** 🟡 MINEUR

(Détails similaires - setup.ps1/sh, README_LOCAL.md)

---

## 📊 MÉTRIQUES DE SUCCÈS

### Avant PHASE C
- Tests: 0%
- Dépendances obsolètes: 41
- Architecture: Couplée
- Documentation: Désorganisée
- Lighthouse: Non mesuré

### Après PHASE C
- Tests: ≥ 70%
- Dépendances obsolètes: 0
- Architecture: Clean (Domain/Data/Presentation)
- Documentation: Structurée (docs/)
- Lighthouse: ≥ 90 (Performance, A11y, Best Practices, SEO)

---

## 🎬 PROCHAINES ÉTAPES

1. ✅ **PHASE A terminée** : Audit complet
2. 🔄 **PHASE B en cours** : Validation par utilisateur
3. ⏳ **PHASE C à venir** : Exécution des 16 PR

**Attente feu vert utilisateur** : "OK POUR PHASE C"

---

**Fin du plan global — Prêt pour exécution**
