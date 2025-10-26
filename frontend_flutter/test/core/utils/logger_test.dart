import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/core/utils/logger.dart';

void main() {
  group('Logger', () {
    late List<String> logs;
    late DebugPrintCallback original;

    setUp(() {
      logs = <String>[];
      original = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) {
          logs.add(message);
        }
      };
    });

    tearDown(() {
      debugPrint = original;
    });

    test('Logger.debug prints in debug mode', () {
      Logger.debug('Loading client list');
      expect(logs, isNotEmpty);
      expect(logs.first, contains('[DEBUG]'));
      expect(logs.first, contains('Loading client list'));
    });

    test('Logger.error prints message and error when provided', () {
      Logger.error('Failed to sync', Exception('boom'));
      expect(
        logs.where((line) => line.contains('[ERROR] Failed to sync')),
        isNotEmpty,
      );
      expect(
        logs.where((line) => line.contains('Error: Exception: boom')),
        isNotEmpty,
      );
    });
  });
}
