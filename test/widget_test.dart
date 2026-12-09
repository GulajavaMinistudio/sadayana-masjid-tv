// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:miqotul_khoir_tv/main.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/display_state/display_state_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/prayer_time/prayer_time_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/pages/splash_page.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MiqotulKhoirApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    // Verify that the app starts and shows the splash screen.
    expect(find.text('Miqotul Khoir TV'), findsOneWidget);
    expect(find.text('Memuat pengaturan...'), findsOneWidget);
  });

  testWidgets(
    'MiqotulKhoirApp preserves global Cubit instances across metric resize',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MiqotulKhoirApp());
      await tester.pump();

      final splashCtx1 = tester.element(find.byType(SplashPage));
      final prayerBefore = splashCtx1.read<PrayerTimeCubit>();
      final displayBefore = splashCtx1.read<DisplayStateCubit>();
      final settingsBefore = splashCtx1.read<SettingsCubit>();

      // Simulate Web window resize triggering ScreenUtilInit.didChangeMetrics()
      tester.view.physicalSize = const Size(960, 540);
      await tester.pump();

      final splashCtx2 = tester.element(find.byType(SplashPage));
      expect(
        identical(splashCtx2.read<PrayerTimeCubit>(), prayerBefore),
        isTrue,
      );
      expect(
        identical(splashCtx2.read<DisplayStateCubit>(), displayBefore),
        isTrue,
      );
      expect(
        identical(splashCtx2.read<SettingsCubit>(), settingsBefore),
        isTrue,
      );

      await tester.pump(const Duration(seconds: 3));
    },
  );
}
