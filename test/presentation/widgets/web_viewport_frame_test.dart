import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_theme.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/web_portrait_guidance_overlay.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/web_viewport_frame.dart';

void main() {
  Widget buildHarness({
    required bool isWeb,
    required void Function(Size mediaSize) onMediaSize,
  }) {
    return WebViewportFrame(
      isWebOverride: isWeb,
      child: ScreenUtilInit(
        designSize: const Size(1920, 1080),
        minTextAdapt: true,
        builder: (context, _) {
          WebViewportFrame.syncScreenUtil(context);
          return MaterialApp(
            theme: IslamicTheme.darkTheme(),
            builder: (_, child) => WebPortraitGuidanceOverlay(
              isWebOverride: isWeb,
              child: child ?? const SizedBox.shrink(),
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  onMediaSize(MediaQuery.sizeOf(context));
                  return const SizedBox.expand();
                },
              ),
            ),
          );
        },
      ),
    );
  }

  test(
    'computeLetterboxSize handles landscape, ultrawide, square, and portrait',
    () {
      expect(
        WebViewportFrame.computeLetterboxSize(const Size(1920, 1080)),
        equals(const Size(1920, 1080)),
      );
      expect(
        WebViewportFrame.computeLetterboxSize(const Size(2560, 1080)),
        equals(const Size(1920, 1080)),
      );
      final squareBox = WebViewportFrame.computeLetterboxSize(
        const Size(1080, 1080),
      );
      expect(squareBox.width, closeTo(1080, 0.01));
      expect(squareBox.height, closeTo(607.5, 0.01));

      final portraitBox = WebViewportFrame.computeLetterboxSize(
        const Size(390, 844),
      );
      expect(portraitBox.width, closeTo(390, 0.01));
      expect(portraitBox.height, closeTo(219.375, 0.01));
    },
  );

  testWidgets(
    '1920x1080 landscape Web renders exact 16:9 without portrait banner',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Size? observedSize;
      await tester.pumpWidget(
        buildHarness(isWeb: true, onMediaSize: (s) => observedSize = s),
      );
      await tester.pump();

      expect(observedSize, equals(const Size(1920, 1080)));
      expect(find.byIcon(Icons.screen_rotation_rounded), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('2560x1080 ultrawide Web letterboxes MediaQuery to 1920x1080', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(2560, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Size? observedSize;
    await tester.pumpWidget(
      buildHarness(isWeb: true, onMediaSize: (s) => observedSize = s),
    );
    await tester.pump();

    expect(observedSize?.width, closeTo(1920, 0.01));
    expect(observedSize?.height, closeTo(1080, 0.01));
    expect(find.byIcon(Icons.screen_rotation_rounded), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    '390x844 portrait Web frames 16:9 box and shows dismissible guidance without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Size? observedSize;
      await tester.pumpWidget(
        buildHarness(isWeb: true, onMediaSize: (s) => observedSize = s),
      );
      await tester.pump();

      expect(observedSize?.width, closeTo(390, 0.01));
      expect(observedSize?.height, closeTo(219.375, 0.01));
      expect(1920.w, closeTo(390, 0.5));
      expect(1080.h, closeTo(219.375, 0.5));
      expect(
        find.text(
          'Gunakan mode lanskap atau layar penuh agar tampilan masjid optimal.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();

      expect(
        find.text(
          'Gunakan mode lanskap atau layar penuh agar tampilan masjid optimal.',
        ),
        findsNothing,
      );
    },
  );

  testWidgets('IO mode passes through unmodified without portrait guidance', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Size? observedSize;
    await tester.pumpWidget(
      buildHarness(isWeb: false, onMediaSize: (s) => observedSize = s),
    );
    await tester.pump();

    expect(observedSize, equals(const Size(390, 844)));
    expect(find.byIcon(Icons.screen_rotation_rounded), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
