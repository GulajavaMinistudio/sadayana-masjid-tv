import 'package:miqotul_khoir_tv/domain/services/error_reporting_service.dart';

/// Fallback factory when neither `dart:io` nor `dart:js_interop` is available.
ErrorReportingService createErrorReportingService() {
  throw UnsupportedError(
    'ErrorReportingService is not supported on this platform.',
  );
}
