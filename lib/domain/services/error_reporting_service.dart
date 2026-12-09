/// Domain-layer port for non-blocking error telemetry.
/// Pure Dart: zero Flutter or Firebase imports (INV-001).
abstract class ErrorReportingService {
  /// Attaches a diagnostic key/value pair for subsequent error reports.
  Future<void> setCustomKey(String key, Object value);

  /// Records a non-fatal or fatal error with its stack trace.
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  });
}
