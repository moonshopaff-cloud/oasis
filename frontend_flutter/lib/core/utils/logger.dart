/// Enhanced logger with JSON export, Sentry integration, and remote logging
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:oasis/services/logging_service.dart';

enum LogLevel { debug, info, warning, error, critical }

/// Global logger for Oasis app with structured logging and remote integration
class AppLogger {
  AppLogger._();

  static Function(Map<String, dynamic>)? _remoteLogCallback;

  /// Initialize logger with remote callback for Supabase logging
  static void init({Function(Map<String, dynamic>)? remoteLogCallback}) {
    _remoteLogCallback = remoteLogCallback;
  }

  /// Initialize with default remote logging to Supabase Edge Function
  static void initWithRemoteLogging() {
    _remoteLogCallback = (logEntry) {
      // Send to remote logging service asynchronously
      LoggingService.sendLog(logEntry);
    };
  }

  /// Log debug message (development only)
  static void debug(String message, {Map<String, dynamic>? context}) {
    _log(LogLevel.debug, message, context: context);
  }

  /// Log info message
  static void info(String message, {Map<String, dynamic>? context}) {
    _log(LogLevel.info, message, context: context);
  }

  /// Log warning message
  static void warning(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
  }) {
    _log(
      LogLevel.warning,
      message,
      error: error,
      stackTrace: stackTrace,
      context: context,
    );
  }

  /// Log error message
  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
  }) {
    _log(
      LogLevel.error,
      message,
      error: error,
      stackTrace: stackTrace,
      context: context,
    );
  }

  /// Log critical error (always sent to Sentry)
  static void critical(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
  }) {
    _log(
      LogLevel.critical,
      message,
      error: error,
      stackTrace: stackTrace,
      context: context,
    );
  }

  /// Internal logging method
  static void _log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
  }) {
    // Skip debug logs in production
    if (!kDebugMode && level == LogLevel.debug) return;

    final logEntry = _createLogEntry(
      level,
      message,
      error: error,
      stackTrace: stackTrace,
      context: context,
    );

    // Console logging
    if (kDebugMode) {
      _printLog(logEntry);
    }

    // Send to Sentry for errors and critical
    if (level == LogLevel.error || level == LogLevel.critical) {
      _sendToSentry(logEntry, error, stackTrace);
    }

    // Send to remote logging (Supabase) for warning+
    if (level.index >= LogLevel.warning.index && _remoteLogCallback != null) {
      _remoteLogCallback!(logEntry);
    }
  }

  /// Create structured log entry
  static Map<String, dynamic> _createLogEntry(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? context,
  }) {
    return {
      'timestamp': DateTime.now().toIso8601String(),
      'level': level.name,
      'message': message,
      if (error != null) 'error': error.toString(),
      if (stackTrace != null) 'stackTrace': stackTrace.toString(),
      if (context != null) 'context': context,
      'platform': kIsWeb ? 'web' : 'mobile',
      'environment': kDebugMode ? 'development' : 'production',
    };
  }

  /// Export log as JSON string
  static String exportAsJson(Map<String, dynamic> logEntry) {
    try {
      return jsonEncode(logEntry);
    } catch (e) {
      return jsonEncode({
        'timestamp': DateTime.now().toIso8601String(),
        'level': 'error',
        'message': 'Failed to encode log entry',
        'error': e.toString(),
      });
    }
  }

  /// Print log to console with formatting
  static void _printLog(Map<String, dynamic> logEntry) {
    final level = logEntry['level'] as String;
    final timestamp = logEntry['timestamp'] as String;
    final message = logEntry['message'] as String;
    final prefix = '[$level] $timestamp';

    debugPrint('$prefix $message');

    if (logEntry.containsKey('error')) {
      debugPrint('  Error: ${logEntry['error']}');
    }
    if (logEntry.containsKey('context')) {
      debugPrint('  Context: ${logEntry['context']}');
    }
    if (logEntry.containsKey('stackTrace')) {
      debugPrint('  StackTrace: ${logEntry['stackTrace']}');
    }
  }

  /// Send log to Sentry
  static void _sendToSentry(
    Map<String, dynamic> logEntry,
    Object? error,
    StackTrace? stackTrace,
  ) {
    try {
      final level = logEntry['level'] as String;
      final message = logEntry['message'] as String;

      Sentry.captureMessage(
        message,
        level: level == 'critical' ? SentryLevel.fatal : SentryLevel.error,
      );

      if (error != null) {
        Sentry.captureException(
          error,
          stackTrace: stackTrace,
          hint: Hint.withMap({'context': logEntry['context']}),
        );
      }
    } catch (e) {
      debugPrint('Failed to send log to Sentry: $e');
    }
  }
}

/// Legacy Logger class for backward compatibility
class Logger {
  Logger._();

  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    AppLogger.debug(message);
  }

  static void info(String message) {
    AppLogger.info(message);
  }

  static void warning(String message, [Object? error]) {
    AppLogger.warning(message, error: error);
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    AppLogger.error(message, error: error, stackTrace: stackTrace);
  }
}
