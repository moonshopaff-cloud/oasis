import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Catalogue produits',
      moduleKey: 'catalog',
      functionName: 'modules_catalog',
    );
  }
}
