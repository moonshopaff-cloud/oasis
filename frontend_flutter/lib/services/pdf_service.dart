import 'dart:typed_data';

import 'package:oasis/services/supabase_service.dart';

class PdfService {
  Future<Uint8List> fetchInvoicePdf(String documentId) async {
    if (SupabaseService.isSimulated) {
      return Uint8List.fromList(const [0x25, 0x50, 0x44, 0x46]);
    }

    final client = SupabaseService.clientOrNull;
    if (client == null) {
      throw Exception('Supabase client indisponible');
    }

    final response = await client.functions.invoke(
      'pdf_invoice',
      body: {'documentId': documentId},
      headers: {'Accept': 'application/pdf'},
    );

    final data = response.data;
    if (data is Uint8List) {
      return data;
    }
    if (data is List<int>) {
      return Uint8List.fromList(data);
    }
    if (data is List<dynamic>) {
      return Uint8List.fromList(List<int>.from(data));
    }

    throw Exception('Format de reponse inattendu pour le PDF');
  }
}
