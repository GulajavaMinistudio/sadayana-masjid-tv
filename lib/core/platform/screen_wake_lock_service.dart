import 'package:flutter/foundation.dart' show VoidCallback;

export 'screen_wake_lock_service_stub.dart'
    if (dart.library.io) 'screen_wake_lock_service_io.dart'
    if (dart.library.js_interop) 'screen_wake_lock_service_web.dart';

/// Best-effort screen wake lock + tab-visibility recovery seam.
///
/// Must remain pure Flutter (zero `domain`/`data`/`presentation` imports).
abstract class ScreenWakeLockService {
  /// Acquires wake lock and registers visibility recovery callback. Idempotent.
  Future<void> enable({VoidCallback? onBecameVisible});

  /// Releases wake lock sentinel and removes visibility listeners.
  Future<void> disable();
}

/// Platform-neutral state/lifecycle coordinator for [ScreenWakeLockService].
class DelegateScreenWakeLockService implements ScreenWakeLockService {
  final Future<void> Function() _acquireFn;
  final Future<void> Function() _releaseFn;
  final void Function(void Function(bool isVisible) onVisibilityChanged)
  _attachVisibilityFn;
  final void Function() _detachVisibilityFn;

  bool _enabled = false;
  VoidCallback? _onBecameVisible;

  DelegateScreenWakeLockService({
    required Future<void> Function() acquireFn,
    required Future<void> Function() releaseFn,
    required void Function(void Function(bool isVisible) onVisibilityChanged)
    attachVisibilityFn,
    required void Function() detachVisibilityFn,
  }) : _acquireFn = acquireFn,
       _releaseFn = releaseFn,
       _attachVisibilityFn = attachVisibilityFn,
       _detachVisibilityFn = detachVisibilityFn;

  @override
  Future<void> enable({VoidCallback? onBecameVisible}) async {
    _onBecameVisible = onBecameVisible;
    if (_enabled) {
      return;
    }
    _enabled = true;
    _attachVisibilityFn(_handleVisibilityChanged);
    await _safeAcquire();
  }

  void _handleVisibilityChanged(bool isVisible) {
    if (!_enabled || !isVisible) return;
    _onBecameVisible?.call();
    _safeAcquire();
  }

  Future<void> _safeAcquire() async {
    try {
      await _acquireFn();
      if (!_enabled) {
        await _releaseFn();
      }
    } catch (_) {
      // Silently degrade when browser Wake Lock API is unsupported or denied.
    }
  }

  @override
  Future<void> disable() async {
    if (!_enabled) return;
    _enabled = false;
    _onBecameVisible = null;
    _detachVisibilityFn();
    try {
      await _releaseFn();
    } catch (_) {
      // Ignore release failures during teardown.
    }
  }
}
