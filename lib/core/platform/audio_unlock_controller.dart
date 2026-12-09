import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;

export 'audio_unlock_controller_stub.dart'
    if (dart.library.io) 'audio_unlock_controller_io.dart'
    if (dart.library.js_interop) 'audio_unlock_controller_web.dart';

/// Audio autoplay unlock state across platforms.
enum WebAudioUnlockStatus { notRequired, locked, unlocked }

/// Coordinates browser audio autoplay unlock state (IO is always [notRequired]).
abstract class AudioUnlockController {
  ValueListenable<WebAudioUnlockStatus> get status;

  /// Marks that the user performed a click/tap/key gesture on Web.
  Future<void> markUserGesture();

  /// Marks that browser autoplay policy rejected playback (`NotAllowedError`).
  void markBlockedByAutoplay();

  void dispose();
}

/// Shared notifier-backed implementation parameterized by initial status.
class NotifierAudioUnlockController implements AudioUnlockController {
  final ValueNotifier<WebAudioUnlockStatus> _status;
  final bool _isInteractive;
  bool _disposed = false;

  NotifierAudioUnlockController({required WebAudioUnlockStatus initialStatus})
    : _status = ValueNotifier<WebAudioUnlockStatus>(initialStatus),
      _isInteractive = initialStatus != WebAudioUnlockStatus.notRequired;

  @override
  ValueListenable<WebAudioUnlockStatus> get status => _status;

  @override
  Future<void> markUserGesture() async {
    if (_disposed || !_isInteractive) return;
    if (_status.value != WebAudioUnlockStatus.unlocked) {
      _status.value = WebAudioUnlockStatus.unlocked;
    }
  }

  @override
  void markBlockedByAutoplay() {
    if (_disposed || !_isInteractive) return;
    _status.value = WebAudioUnlockStatus.locked;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _status.dispose();
  }
}
