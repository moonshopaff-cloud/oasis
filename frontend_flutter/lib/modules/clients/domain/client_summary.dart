class ClientSummary {
  const ClientSummary({
    required this.id,
    required this.displayName,
    required this.email,
    required this.type,
  });

  final String id;
  final String displayName;
  final String email;
  final String type;

  factory ClientSummary.fromJson(Map<String, dynamic> json) {
    final company = json['company'] as String?;
    final firstName = json['first_name'] as String? ?? '';
    final lastName = json['last_name'] as String? ?? '';
    final composed =
        [firstName, lastName].where((part) => part.isNotEmpty).join(' ').trim();

    return ClientSummary(
      id: json['id'] as String,
      displayName: (company?.isNotEmpty ?? false)
          ? company!
          : (composed.isNotEmpty ? composed : 'Client'),
      email: json['email'] as String? ?? '',
      type: json['type'] as String? ?? 'b2b',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_name': displayName,
      'email': email,
      'type': type,
    };
  }

  @override
  String toString() =>
      'ClientSummary(id: $id, displayName: $displayName, email: $email, type: $type)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClientSummary &&
        other.id == id &&
        other.displayName == displayName &&
        other.email == email &&
        other.type == type;
  }

  @override
  int get hashCode => Object.hash(id, displayName, email, type);
}
