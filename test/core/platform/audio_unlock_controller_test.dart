import 'package:flutter_test/flutter_test.dart';
import 'package:miqotul_khoir_tv/core/platform/audio_unlock_controller.dart';
import 'package:miqotul_khoir_tv/core/platform/audio_unlock_controller_web.dart'
    as web_factory;

void main() {
  group('AudioUnlockController', () {
    test('IO factory starts at notRequired and ignores gestures', () async {
      final controller = createAudioUnlockController();
      expect(controller.status.value, equals(WebAudioUnlockStatus.notRequired));

      await controller.markUserGesture();
      expect(controller.status.value, equals(WebAudioUnlockStatus.notRequired));

      controller.markBlockedByAutoplay();
      expect(controller.status.value, equals(WebAudioUnlockStatus.notRequired));

      controller.dispose();
    });

    test(
      'Web factory starts locked, unlocks idempotently, and resets on autoplay block',
      () async {
        final controller = web_factory.createAudioUnlockController();
        var notifyCount = 0;
        controller.status.addListener(() => notifyCount++);

        expect(controller.status.value, equals(WebAudioUnlockStatus.locked));

        await controller.markUserGesture();
        expect(controller.status.value, equals(WebAudioUnlockStatus.unlocked));
        expect(notifyCount, equals(1));

        // Idempotent repeated gestures do not re-notify
        await controller.markUserGesture();
        expect(notifyCount, equals(1));

        controller.markBlockedByAutoplay();
        expect(controller.status.value, equals(WebAudioUnlockStatus.locked));
        expect(notifyCount, equals(2));

        controller.dispose();
        // Post-dispose calls are safe no-ops
        await expectLater(controller.markUserGesture(), completes);
        controller.markBlockedByAutoplay();
      },
    );
  });
}
