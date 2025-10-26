import 'package:flutter/material.dart';
import 'package:oasis/modules/shared/module_records_page.dart';

class AnomalyDetectionPage extends StatelessWidget {
  const AnomalyDetectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleRecordsPage(
      title: 'Detection anomalies',
      moduleKey: 'anomaly_detection',
      functionName: 'modules_anomaly_detection',
    );
  }
}
