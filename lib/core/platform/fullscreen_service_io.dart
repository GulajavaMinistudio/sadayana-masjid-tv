import 'fullscreen_service.dart' show FullscreenService;

class _NoopFullscreenService implements FullscreenService {
  @override
  bool get isSupported => false;

  @override
  Future<void> toggle() async {}
}

FullscreenService createFullscreenService() => _NoopFullscreenService();
