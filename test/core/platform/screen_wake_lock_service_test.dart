import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:miqotul_khoir_tv/core/platform/screen_wake_lock_service.dart';

void main() {
  group('ScreenWakeLockService', () {
    test('IO factory provides no-op enable and disable', () async {
      final service = createScreenWakeLockService();
      await expectLater(service.enable(onBecameVisible: () {}), completes);
      await expectLater(service.disable(), completes);
    });

    test(
      'DelegateScreenWakeLockService is idempotent, recovers on visibility, and cleans up symmetrically',
      () async {
        var acquireCount = 0;
        var releaseCount = 0;
        var attachCount = 0;
        var detachCount = 0;
        var becameVisibleCount = 0;
        void Function(bool isVisible)? visibilityCallback;

        final service = DelegateScreenWakeLockService(
          acquireFn: () async {
            acquireCount++;
            if (acquireCount == 2) {
              throw StateError('wake lock denied');
            }
          },
          releaseFn: () async => releaseCount++,
          attachVisibilityFn: (cb) {
            attachCount++;
            visibilityCallback = cb;
          },
          detachVisibilityFn: () {
            detachCount++;
            visibilityCallback = null;
          },
        );

        await service.enable(onBecameVisible: () => becameVisibleCount++);
        await service.enable(onBecameVisible: () => becameVisibleCount++);

        expect(attachCount, equals(1));
        expect(acquireCount, equals(1));

        // Hidden transition does not re-acquire or fire callback
        visibilityCallback?.call(false);
        expect(becameVisibleCount, equals(0));
        expect(acquireCount, equals(1));

        // Visible transition fires callback and swallows wake lock rejection
        visibilityCallback?.call(true);
        await Future<void>.delayed(Duration.zero);
        expect(becameVisibleCount, equals(1));
        expect(acquireCount, equals(2));

        await service.disable();
        await service.disable();
        expect(detachCount, equals(1));
        expect(releaseCount, equals(1));
        expect(visibilityCallback, isNull);
      },
    );

    test(
      'releases sentinel immediately when disable() completes before in-flight acquireFn settles',
      () async {
        final completer = Completer<void>();
        var releaseCount = 0;

        final service = DelegateScreenWakeLockService(
          acquireFn: () => completer.future,
          releaseFn: () async => releaseCount++,
          attachVisibilityFn: (_) {},
          detachVisibilityFn: () {},
        );

        final enableFuture = service.enable(onBecameVisible: () {});
        await service.disable();
        expect(releaseCount, equals(1));

        completer.complete();
        await enableFuture;

        expect(releaseCount, equals(2));
      },
    );
  });
}
