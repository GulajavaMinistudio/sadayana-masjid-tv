import 'platform_bootstrap_contract.dart';

/// Fallback factory when neither `dart:io` nor `dart:js_interop` is available.
PlatformBootstrap createPlatformBootstrap() {
  throw UnsupportedError(
    'PlatformBootstrap is not supported on this platform.',
  );
}
