import 'package:miqotul_khoir_tv/core/platform/audio_unlock_controller.dart';
import 'package:miqotul_khoir_tv/core/platform/fullscreen_service.dart';
import 'package:miqotul_khoir_tv/core/platform/screen_wake_lock_service.dart';
import 'package:miqotul_khoir_tv/domain/services/error_reporting_service.dart';

/// Upper bound for non-critical Web telemetry (D-002). Never on the critical path.
const Duration kWebTelemetryTimeout = Duration(seconds: 5);

/// Result of storage-critical application bootstrap initialization.
sealed class BootstrapResult {
  const BootstrapResult();
}

/// Bootstrap succeeded and runtime context is ready.
final class BootstrapReady extends BootstrapResult {
  final PlatformBootstrapContext context;

  const BootstrapReady(this.context);
}

/// Browser storage (IndexedDB) is unavailable during startup.
final class BootstrapStorageFailure extends BootstrapResult {
  final String userMessage;
  final Object cause;

  const BootstrapStorageFailure(this.userMessage, this.cause);
}

/// Immutable runtime configuration returned by platform bootstrap.
final class PlatformBootstrapContext {
  final String platformName;
  final bool isWeb;
  final ErrorReportingService errorReporter;
  final ScreenWakeLockService wakeLockService;
  final FullscreenService fullscreenService;
  final AudioUnlockController audioUnlockController;

  const PlatformBootstrapContext({
    required this.platformName,
    required this.isWeb,
    required this.errorReporter,
    required this.wakeLockService,
    required this.fullscreenService,
    required this.audioUnlockController,
  });
}

/// Platform-specific bootstrap contract implemented by IO and Web factories.
abstract class PlatformBootstrap {
  /// Critical path awaited in `main()` before `runApp`. Must complete offline.
  Future<PlatformBootstrapContext> initialize();

  /// Non-critical telemetry invoked post-first-frame via `unawaited(...)`.
  /// Must never throw or delay any frame.
  Future<void> startTelemetry(PlatformBootstrapContext context);
}
