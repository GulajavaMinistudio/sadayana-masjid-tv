import 'package:flutter/foundation.dart';
import 'package:miqotul_khoir_tv/domain/services/error_reporting_service.dart';

/// Web implementation that logs structured non-PII diagnostics to console.
class ConsoleErrorReporter implements ErrorReportingService {
  final void Function(String message)? _logger;

  ConsoleErrorReporter([this._logger]);

  @override
  Future<void> setCustomKey(String key, Object value) async {
    // Custom keys are intentionally not persisted globally on Web to avoid PII leaks.
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    try {
      final safeReason = reason ?? 'none';
      final line =
          '[MKT-Web][Error] reason=$safeReason type=${error.runtimeType} fatal=$fatal';
      if (_logger != null) {
        _logger(line);
      } else {
        debugPrint(line);
      }
    } catch (_) {
      // Never throw from error reporter.
    }
  }
}

/// Creates the Web [ErrorReportingService] backed by console diagnostics.
ErrorReportingService createErrorReportingService() {
  return ConsoleErrorReporter();
}
