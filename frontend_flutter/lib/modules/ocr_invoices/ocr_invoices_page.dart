import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class OcrInvoicesPage extends StatelessWidget {
  const OcrInvoicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'OCR Factures',
      moduleKey: 'ocr_invoices',
      functionName: 'modules_ocr_invoices',
    );
  }
}
