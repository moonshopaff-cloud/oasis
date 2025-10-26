import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final isIntegration = Platform.environment['INTEGRATION_TEST'] == 'true';
  if (isIntegration) {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  } else {
    TestWidgetsFlutterBinding.ensureInitialized();
  }
  await testMain();
}
