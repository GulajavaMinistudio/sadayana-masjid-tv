import 'package:flutter/foundation.dart' show VoidCallback;

import 'screen_wake_lock_service.dart' show ScreenWakeLockService;

class _NoopScreenWakeLockService implements ScreenWakeLockService {
  @override
  Future<void> enable({VoidCallback? onBecameVisible}) async {}

  @override
  Future<void> disable() async {}
}

ScreenWakeLockService createScreenWakeLockService() {
  return _NoopScreenWakeLockService();
}
