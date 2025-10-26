import 'package:oasis/modules/clients/domain/entities/client_summary.dart';

abstract class IClientsRepository {
  Future<List<ClientSummary>> list({
    required String orgId,
    bool simulated = false,
  });

  Future<ClientSummary> create({
    required String orgId,
    required ClientSummary client,
  });

  Future<ClientSummary> update({
    required String id,
    required ClientSummary client,
  });

  Future<void> delete({
    required String id,
    required String orgId,
  });
}
