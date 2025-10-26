import 'package:oasis/modules/clients/domain/entities/client_summary.dart';

class ClientMapper {
  const ClientMapper();

  ClientSummary fromMap(Map<String, dynamic> json) {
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
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      phone: json['phone'] as String?,
      billingAddressLine1: json['billing_address_line1'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap(ClientSummary client) {
    // Store displayName as 'company' to match DB schema
    // The fromMap logic will reconstruct displayName from company/first_name/last_name
    return {
      'id': client.id,
      'company': client.displayName,
      'first_name': client.firstName ?? '',
      'last_name': client.lastName ?? '',
      'email': client.email,
      'type': client.type,
      if (client.phone != null) 'phone': client.phone,
      if (client.billingAddressLine1 != null)
        'billing_address_line1': client.billingAddressLine1,
      if (client.notes != null) 'notes': client.notes,
    };
  }
}
