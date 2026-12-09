import 'package:flutter/gestures.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqotul_khoir_tv/core/theme/app_scroll_behavior.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_colors.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_theme.dart';
import 'package:miqotul_khoir_tv/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('AppScrollBehavior & IslamicTheme.scrollbarTheme (TASK-001, AC-001)', () {
    test('dragDevices includes mouse, touch, stylus, and trackpad', () {
      const behavior = AppScrollBehavior();

      expect(behavior.dragDevices, contains(PointerDeviceKind.mouse));
      expect(behavior.dragDevices, contains(PointerDeviceKind.touch));
      expect(behavior.dragDevices, contains(PointerDeviceKind.stylus));
      expect(behavior.dragDevices, contains(PointerDeviceKind.invertedStylus));
      expect(behavior.dragDevices, contains(PointerDeviceKind.trackpad));
    });

    testWidgets(
      'MUT-01: MiqotulKhoirApp registers AppScrollBehavior on MaterialApp',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const MiqotulKhoirApp());
        await tester.pump();

        final materialApp = tester.widget<MaterialApp>(
          find.byType(MaterialApp),
        );
        expect(materialApp.scrollBehavior, isA<AppScrollBehavior>());

        // Flush SplashPage startup timer cleanly.
        await tester.pump(const Duration(seconds: 3));
        await tester.pump();
      },
    );

    testWidgets('vertical mouse drag scrolls ListView cleanly', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1920, 1080),
          builder: (_, _) => MaterialApp(
            scrollBehavior: const AppScrollBehavior(),
            theme: IslamicTheme.darkTheme(),
            home: Scaffold(
              body: ListView.builder(
                controller: controller,
                itemExtent: 100,
                itemCount: 30,
                itemBuilder: (_, index) => Text('Item $index'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.offset, 0.0);

      final gesture = await tester.startGesture(
        const Offset(500, 600),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(0, -250));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(controller.offset, greaterThan(0.0));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'IslamicTheme.darkTheme configures interactive glassmorphism scrollbarTheme',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        late ScrollbarThemeData scrollbarTheme;

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(1920, 1080),
            builder: (_, _) {
              final theme = IslamicTheme.darkTheme();
              scrollbarTheme = theme.scrollbarTheme;
              return MaterialApp(theme: theme, home: const SizedBox.shrink());
            },
          ),
        );

        expect(scrollbarTheme.interactive, isTrue);
        expect(
          scrollbarTheme.thumbColor?.resolve({WidgetState.hovered}),
          equals(IslamicColors.goldAmber),
        );
        expect(
          scrollbarTheme.thumbColor?.resolve({WidgetState.dragged}),
          equals(IslamicColors.goldAmber),
        );
        expect(
          scrollbarTheme.thumbColor?.resolve({}),
          equals(IslamicColors.goldAmber.withValues(alpha: 0.55)),
        );
        expect(scrollbarTheme.thickness?.resolve({}), equals(8.0));
        expect(scrollbarTheme.radius, equals(const Radius.circular(8.0)));
        expect(scrollbarTheme.minThumbLength, equals(48.0));
        expect(
          scrollbarTheme.trackColor?.resolve({}),
          equals(IslamicColors.glassWhite.withValues(alpha: 0.4)),
        );
      },
    );
  });
}
