class ClientSummary {
  const ClientSummary({
    required this.id,
    required this.displayName,
    required this.email,
    required this.type,
    this.firstName,
    this.lastName,
    this.phone,
    this.billingAddressLine1,
    this.notes,
  });

  final String id;
  final String displayName;
  final String email;
  final String type;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? billingAddressLine1;
  final String? notes;

  ClientSummary copyWith({
    String? id,
    String? displayName,
    String? email,
    String? type,
    String? firstName,
    String? lastName,
    String? phone,
    String? billingAddressLine1,
    String? notes,
  }) {
    return ClientSummary(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      type: type ?? this.type,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      billingAddressLine1:
          billingAddressLine1 ?? this.billingAddressLine1,
      notes: notes ?? this.notes,
    );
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
