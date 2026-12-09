import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'fullscreen_service.dart'
    show DelegateFullscreenService, FullscreenService;

FullscreenService createFullscreenService() {
  return DelegateFullscreenService(
    isSupportedFn: () => web.document.fullscreenEnabled,
    toggleFn: () async {
      if (web.document.fullscreenElement != null) {
        await web.document.exitFullscreen().toDart;
      } else {
        final root = web.document.documentElement;
        if (root != null) {
          await root.requestFullscreen().toDart;
        }
      }
    },
  );
}
