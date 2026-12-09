export 'fullscreen_service_stub.dart'
    if (dart.library.io) 'fullscreen_service_io.dart'
    if (dart.library.js_interop) 'fullscreen_service_web.dart';

/// Best-effort browser Fullscreen toggle seam (`IO: isSupported == false`).
abstract class FullscreenService {
  bool get isSupported;

  Future<void> toggle();
}

/// Platform-neutral delegate wrapper for [FullscreenService].
class DelegateFullscreenService implements FullscreenService {
  final bool Function() _isSupportedFn;
  final Future<void> Function() _toggleFn;

  const DelegateFullscreenService({
    required bool Function() isSupportedFn,
    required Future<void> Function() toggleFn,
  }) : _isSupportedFn = isSupportedFn,
       _toggleFn = toggleFn;

  @override
  bool get isSupported {
    try {
      return _isSupportedFn();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> toggle() async {
    if (!isSupported) return;
    try {
      await _toggleFn();
    } catch (_) {
      // Silently swallow browser fullscreen rejection/error.
    }
  }
}
