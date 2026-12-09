import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Custom [MaterialScrollBehavior] enabling pointer/mouse click-drag scrolling
/// across Web browsers, Smart TV virtual cursors, and desktop platforms.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
  };
}
