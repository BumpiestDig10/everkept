import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// The only logging entry point. Both methods do nothing in release builds.
///
/// Messages may contain only area names, error codes, counts, durations and
/// booleans. Never record text, names, IDs, file names, keys, passwords, PINs
/// or exception messages that could contain them.
abstract final class Log {
  /// Logs a debug message for [area] (debug builds only).
  static void d(String area, String message) {
    if (!kDebugMode) return;
    developer.log(message, name: area);
  }

  /// Logs an error [code] for [area], plus the error's type only (debug only).
  static void e(String area, String code, [Object? error]) {
    if (!kDebugMode) return;
    final type = error == null ? '' : ' ${error.runtimeType}';
    developer.log('$code$type', name: area);
  }
}
