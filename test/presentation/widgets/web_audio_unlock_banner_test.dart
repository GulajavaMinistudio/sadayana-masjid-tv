import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqotul_khoir_tv/core/platform/audio_unlock_controller.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_theme.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/web_audio_unlock_banner.dart';

void main() {
  Widget buildBanner({
    required AudioUnlockController controller,
    required bool isAlertEnabled,
  }) {
    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      builder: (_, _) => MaterialApp(
        theme: IslamicTheme.darkTheme(),
        home: Scaffold(
          body: WebAudioUnlockBanner(
            controller: controller,
            isAlertEnabled: isAlertEnabled,
          ),
        ),
      ),
    );
  }

  testWidgets('hidden when status is notRequired (Android TV)', (tester) async {
    final controller = NotifierAudioUnlockController(
      initialStatus: WebAudioUnlockStatus.notRequired,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      buildBanner(controller: controller, isAlertEnabled: true),
    );
    await tester.pump();

    expect(
      find.text('Klik layar untuk mengaktifkan suara alarm'),
      findsNothing,
    );
  });

  testWidgets('hidden when locked on Web but alerts are OFF', (tester) async {
    final controller = NotifierAudioUnlockController(
      initialStatus: WebAudioUnlockStatus.locked,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      buildBanner(controller: controller, isAlertEnabled: false),
    );
    await tester.pump();

    expect(
      find.text('Klik layar untuk mengaktifkan suara alarm'),
      findsNothing,
    );
  });

  testWidgets('shown when locked and alert ON, then hides after tap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = NotifierAudioUnlockController(
      initialStatus: WebAudioUnlockStatus.locked,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      buildBanner(controller: controller, isAlertEnabled: true),
    );
    await tester.pump();

    expect(
      find.text('Klik layar untuk mengaktifkan suara alarm'),
      findsOneWidget,
    );

    await tester.tap(find.text('Klik layar untuk mengaktifkan suara alarm'));
    await tester.pump();

    expect(controller.status.value, equals(WebAudioUnlockStatus.unlocked));
    expect(
      find.text('Klik layar untuk mengaktifkan suara alarm'),
      findsNothing,
    );
  });
}
