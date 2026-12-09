import 'package:flutter_test/flutter_test.dart';
import 'package:miqotul_khoir_tv/core/platform/fullscreen_service.dart';

void main() {
  group('FullscreenService', () {
    test('IO factory reports unsupported and no-ops toggle', () async {
      final service = createFullscreenService();
      expect(service.isSupported, isFalse);
      await expectLater(service.toggle(), completes);
    });

    test(
      'DelegateFullscreenService gates on isSupported and swallows toggle errors',
      () async {
        var toggled = 0;
        final unsupported = DelegateFullscreenService(
          isSupportedFn: () => false,
          toggleFn: () async => toggled++,
        );
        await unsupported.toggle();
        expect(toggled, equals(0));

        final failing = DelegateFullscreenService(
          isSupportedFn: () => true,
          toggleFn: () async {
            toggled++;
            throw StateError('fullscreen rejected');
          },
        );
        expect(failing.isSupported, isTrue);
        await expectLater(failing.toggle(), completes);
        expect(toggled, equals(1));
      },
    );
  });
}
