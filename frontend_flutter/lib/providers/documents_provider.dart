import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

enum DocumentTypeFilter { quote, order, invoice }

final documentsProvider = FutureProvider.family
    .autoDispose<List<DocumentSummary>, DocumentTypeFilter>((ref, type) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const [];

  if (SupabaseService.isSimulated) {
    return [
      DocumentSummary(
        id: '${type.name}-1',
        number: type == DocumentTypeFilter.invoice
            ? 'CMP-2025-00001'
            : '${type.name.toUpperCase()}-0001',
        docType: type.name,
        status: type == DocumentTypeFilter.invoice ? 'issued' : 'draft',
        totalTtc: 118,
        issuedAt: DateTime.now().subtract(const Duration(days: 3)),
        dueAt: DateTime.now().add(const Duration(days: 12)),
      ),
    ];
  }

  final client = SupabaseService.clientOrNull;
  if (client == null || auth.orgId == null) return const [];

  final response = await client
      .from('documents')
      .select('id, doc_type, number, status, total_ttc, issued_at, due_at')
      .eq('org_id', auth.orgId!)
      .eq('doc_type', type.name)
      .order('issued_at', ascending: false);

  return SupabaseService.dataList(response)
      .map(DocumentSummary.fromJson)
      .toList();
});

class DocumentSummary {
  const DocumentSummary({
    required this.id,
    required this.number,
    required this.docType,
    required this.status,
    required this.totalTtc,
    required this.issuedAt,
    required this.dueAt,
  });

  final String id;
  final String number;
  final String docType;
  final String status;
  final num totalTtc;
  final DateTime? issuedAt;
  final DateTime? dueAt;

  factory DocumentSummary.fromJson(Map<String, dynamic> json) {
    return DocumentSummary(
      id: json['id'] as String,
      number: json['number'] as String? ?? '',
      docType: json['doc_type'] as String? ?? 'quote',
      status: json['status'] as String? ?? 'draft',
      totalTtc: json['total_ttc'] as num? ?? 0,
      issuedAt: json['issued_at'] != null
          ? DateTime.tryParse(json['issued_at'] as String)
          : null,
      dueAt: json['due_at'] != null
          ? DateTime.tryParse(json['due_at'] as String)
          : null,
    );
  }
}
