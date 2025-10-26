/// Clients Module - Barrel File
/// Export public API of the Clients module
/// Following Clean Architecture principles

// Domain Layer - Entities
export 'domain/entities/client_summary.dart';

// Domain Layer - UseCases (if needed externally)
export 'domain/usecases/list_clients.dart';
export 'domain/usecases/create_client.dart';
export 'domain/usecases/update_client.dart';
export 'domain/usecases/delete_client.dart';

// Presentation Layer - Providers
export 'presentation/providers/clients_provider.dart';

// Dependency Injection
export 'clients_injection.dart';
