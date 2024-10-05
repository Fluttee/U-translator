import 'package:flutter/foundation.dart';

/// Utility class for logging
class LogUtils {
  const LogUtils._();

  /// Whether to enable logging to show details error messages
  ///
  /// Default is false
  ///
  /// Should be set when initializing the package
  static bool enableLogging = false;

  /// Print the given [log] if [enableLogging] is true in the debug mode
  static void printLog(Object? log) {
    if (enableLogging && kDebugMode) {
      var message = '';

      if (log is String) {
        message = log;
      } else if (log is Exception) {
        message = '❌ [UTranslator] ❌ $log';
      } else {
        message = log?.toString() ?? '';
      }

      debugPrint(message);
    }
  }
}
