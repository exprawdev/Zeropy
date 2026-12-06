
import 'package:flutter/foundation.dart';

import '../../app/app_config.dart';

enum LogLevel {
  debug,
  info,
  warning,
  error,
}

class AppLogger {
  AppLogger._();

  static void debug(
    String message, {
    String? tag,
  }) {
    _log(LogLevel.debug, message, tag: tag);
  }

  static void info(
    String message, {
    String? tag,
  }) {
    _log(LogLevel.info, message, tag: tag);
  }

  static void warning(
    String message, {
    String? tag,
  }) {
    _log(LogLevel.warning, message, tag: tag);
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {
    _log(
      LogLevel.error,
      message,
      error: error,
      stackTrace: stackTrace,
      tag: tag,
    );
  }

  static void _log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {
    if (!kDebugMode || !AppConfig.enableDebugLogs) {
      return;
    }

    final prefix = tag == null ? 'ZEROPY' : 'ZEROPY:$tag';

    debugPrint('[$prefix][${level.name.toUpperCase()}] $message');

    if (error != null) {
      debugPrint('Error: $error');
    }

    if (stackTrace != null) {
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
