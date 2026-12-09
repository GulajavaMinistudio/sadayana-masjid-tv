import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:miqotul_khoir_tv/domain/services/error_reporting_service.dart';

/// IO (Android TV / Desktop) implementation delegating to [FirebaseCrashlytics].
class CrashlyticsErrorReporter implements ErrorReportingService {
  final FirebaseCrashlytics? _crashlytics;

  CrashlyticsErrorReporter([this._crashlytics]);

  FirebaseCrashlytics get _instance =>
      _crashlytics ?? FirebaseCrashlytics.instance;

  @override
  Future<void> setCustomKey(String key, Object value) {
    return _instance.setCustomKey(key, value);
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) {
    return _instance.recordError(
      error,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
  }
}

/// Creates the IO [ErrorReportingService] backed by Firebase Crashlytics.
ErrorReportingService createErrorReportingService() {
  return CrashlyticsErrorReporter();
}
