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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'doc_type': docType,
      'status': status,
      'total_ttc': totalTtc,
      if (issuedAt != null) 'issued_at': issuedAt!.toIso8601String(),
      if (dueAt != null) 'due_at': dueAt!.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DocumentSummary &&
        other.id == id &&
        other.number == number &&
        other.docType == docType &&
        other.status == status &&
        other.totalTtc == totalTtc &&
        other.issuedAt == issuedAt &&
        other.dueAt == dueAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        number,
        docType,
        status,
        totalTtc,
        issuedAt,
        dueAt,
      );
}
