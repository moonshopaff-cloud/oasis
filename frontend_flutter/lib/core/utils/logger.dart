/// Simple logger for development and production
import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

class Logger {
  Logger._();

  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.debug, message, error, stackTrace);
  }

  static void info(String message) {
    _log(LogLevel.info, message);
  }

  static void warning(String message, [Object? error]) {
    _log(LogLevel.warning, message, error);
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.error, message, error, stackTrace);
  }

  static void _log(
    LogLevel level,
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    if (!kDebugMode && level == LogLevel.debug) return;

    final timestamp = DateTime.now().toIso8601String();
    final prefix = '[${level.name.toUpperCase()}]';
    
    if (kDebugMode) {
      debugPrint('$timestamp $prefix $message');
      if (error != null) debugPrint('Error: $error');
      if (stackTrace != null) debugPrint('StackTrace: $stackTrace');
    }
  }
}
