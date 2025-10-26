/// Dependency Injection for Clients module
/// This file bridges the Data layer with the rest of the app
/// while keeping Domain and Presentation layers clean.
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/clients/data/repositories/supabase_clients_repository.dart';
import 'package:oasis/modules/clients/domain/repositories/clients_repository.dart';

/// Provider for the concrete implementation of IClientsRepository
/// This is the ONLY place where we reference the Data layer implementation
final clientsRepositoryProvider = Provider<IClientsRepository>((ref) {
  return SupabaseClientsRepository();
});
