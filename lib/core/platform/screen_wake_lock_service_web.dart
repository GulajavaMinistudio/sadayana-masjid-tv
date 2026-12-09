import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'screen_wake_lock_service.dart'
    show DelegateScreenWakeLockService, ScreenWakeLockService;

class _BrowserWakeLockBridge {
  web.WakeLockSentinel? _sentinel;
  web.EventListener? _visibilityListener;

  Future<void> acquire() async {
    if (_sentinel != null && !_sentinel!.released) return;
    _sentinel = null;
    final navigatorObj = web.window.navigator as JSObject;
    if (!navigatorObj.has('wakeLock')) return;

    final sentinel = await web.window.navigator.wakeLock
        .request('screen')
        .toDart;
    _sentinel = sentinel;
  }

  Future<void> release() async {
    final sentinel = _sentinel;
    _sentinel = null;
    if (sentinel != null) {
      await sentinel.release().toDart;
    }
  }

  void attachVisibilityListener(void Function(bool isVisible) onChanged) {
    detachVisibilityListener();
    _visibilityListener = ((web.Event _) {
      final isVisible = web.document.visibilityState == 'visible';
      if (isVisible) {
        // Browser drops wake lock sentinel automatically when tab hides.
        _sentinel = null;
      }
      onChanged(isVisible);
    }).toJS;
    web.document.addEventListener('visibilitychange', _visibilityListener);
  }

  void detachVisibilityListener() {
    if (_visibilityListener != null) {
      web.document.removeEventListener('visibilitychange', _visibilityListener);
      _visibilityListener = null;
    }
  }
}

ScreenWakeLockService createScreenWakeLockService() {
  final bridge = _BrowserWakeLockBridge();
  return DelegateScreenWakeLockService(
    acquireFn: bridge.acquire,
    releaseFn: bridge.release,
    attachVisibilityFn: bridge.attachVisibilityListener,
    detachVisibilityFn: bridge.detachVisibilityListener,
  );
}
