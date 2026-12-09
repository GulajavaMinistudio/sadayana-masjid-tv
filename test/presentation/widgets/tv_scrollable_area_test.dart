import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_theme.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/focusable_widget.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/tv_scrollable_area.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrapTv({required Widget child, Size size = const Size(1920, 1080)}) {
    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      builder: (_, _) => MaterialApp(
        theme: IslamicTheme.darkTheme(),
        home: Scaffold(
          body: SizedBox(width: size.width, height: size.height, child: child),
        ),
      ),
    );
  }

  InkWell inkWellForLabel(WidgetTester tester, String label) {
    return tester.widget<InkWell>(
      find.descendant(
        of: find.bySemanticsLabel(label),
        matching: find.byType(InkWell),
      ),
    );
  }

  group('TvScrollableArea (TASK-002, AC-002..AC-004, DEF-02, DEF-05)', () {
    testWidgets(
      'AC-002a: hides ▲/▼ when content fits viewport even on Web, keeps trailingFooterWidget',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrapTv(
            child: TvScrollableArea(
              layout: TvScrollControlLayout.footerBar,
              shrinkWrap: true,
              isWebOverride: true,
              trailingFooterWidget: const Text('Tutup'),
              builder: (_, controller) => ListView.builder(
                controller: controller,
                shrinkWrap: true,
                itemExtent: 64,
                itemCount: 3,
                itemBuilder: (_, i) => Text('Item $i'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('Gulir ke atas'), findsNothing);
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsNothing);
        expect(find.text('Tutup'), findsOneWidget);
        expect(find.byType(Scrollbar), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AC-002b: hides ▲/▼ on Android TV (isWebOverride: false) with 0.w rail cost and keeps footerBar trailing widget',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrapTv(
            size: const Size(600, 400),
            child: TvScrollableArea(
              layout: TvScrollControlLayout.sideRail,
              isWebOverride: false,
              builder: (_, controller) => ListView.builder(
                controller: controller,
                itemExtent: 80,
                itemCount: 25,
                itemBuilder: (_, i) => Text('Row $i'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('Gulir ke atas'), findsNothing);
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsNothing);
        expect(find.byType(Scrollbar), findsOneWidget);
        // 0.w rail width cost: ListView claims full 600.0 width.
        expect(tester.getSize(find.byType(ListView)).width, equals(600.0));

        // FooterBar on Android TV also hides ▲/▼ while preserving trailing widget.
        await tester.pumpWidget(
          wrapTv(
            size: const Size(600, 400),
            child: TvScrollableArea(
              layout: TvScrollControlLayout.footerBar,
              isWebOverride: false,
              trailingFooterWidget: const Text('Tutup'),
              builder: (_, controller) => ListView.builder(
                controller: controller,
                itemExtent: 80,
                itemCount: 25,
                itemBuilder: (_, i) => Text('Row $i'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('Gulir ke atas'), findsNothing);
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsNothing);
        expect(find.text('Tutup'), findsOneWidget);
        expect(find.byType(Scrollbar), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AC-003 & MUT-02: Web sideRail uses exact 0.65 step, disables InkWell at bounds, meets 48x48 & zero overlap',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final controller = ScrollController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          wrapTv(
            size: const Size(800, 400),
            child: TvScrollableArea(
              controller: controller,
              layout: TvScrollControlLayout.sideRail,
              isWebOverride: true,
              builder: (_, ctrl) => ListView.builder(
                controller: ctrl,
                itemExtent: 80,
                itemCount: 20,
                itemBuilder: (_, i) => SizedBox(
                  key: ValueKey('row_$i'),
                  height: 80,
                  child: Text('Row $i'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final upFinder = find.bySemanticsLabel('Gulir ke atas');
        final downFinder = find.bySemanticsLabel('Gulir ke bawah');
        expect(upFinder, findsOneWidget);
        expect(downFinder, findsOneWidget);

        // Minimum 48x48 logical pixel hit targets.
        final upSize = tester.getSize(upFinder);
        final downSize = tester.getSize(downFinder);
        expect(upSize.width, greaterThanOrEqualTo(48));
        expect(upSize.height, greaterThanOrEqualTo(48));
        expect(downSize.width, greaterThanOrEqualTo(48));
        expect(downSize.height, greaterThanOrEqualTo(48));

        // Zero horizontal overlap between ListView and sideRail buttons.
        final listRight = tester.getTopRight(find.byType(ListView)).dx;
        final downLeft = tester.getTopLeft(downFinder).dx;
        expect(listRight, lessThanOrEqualTo(downLeft));

        // At top: ▲ button InkWell.onTap MUST be null (disabled), ▼ enabled.
        expect(controller.offset, 0.0);
        expect(inkWellForLabel(tester, 'Gulir ke atas').onTap, isNull);
        expect(inkWellForLabel(tester, 'Gulir ke bawah').onTap, isNotNull);

        // Single tap down advances by exact 400 * 0.65 = 260.0.
        await tester.tap(downFinder);
        await tester.pumpAndSettle();
        expect(controller.offset, closeTo(260.0, 0.1));
        expect(inkWellForLabel(tester, 'Gulir ke atas').onTap, isNotNull);

        // Rapid taps to bottom clamp cleanly at maxScrollExtent (1200.0).
        for (var i = 0; i < 8; i++) {
          await tester.tap(downFinder);
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.pumpAndSettle();
        expect(controller.offset, equals(controller.position.maxScrollExtent));

        // At bottom: ▼ button InkWell.onTap MUST be null (disabled), ▲ enabled.
        expect(inkWellForLabel(tester, 'Gulir ke bawah').onTap, isNull);
        expect(inkWellForLabel(tester, 'Gulir ke atas').onTap, isNotNull);

        // Tap up moves back by exact 260.0.
        await tester.tap(upFinder);
        await tester.pumpAndSettle();
        expect(
          controller.offset,
          closeTo(controller.position.maxScrollExtent - 260.0, 0.1),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'DEF-02: sideRail maintains >= 48x48 logical hit targets at 1280x720 (720p TV / WebViewportFrame letterbox)',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrapTv(
            size: const Size(800, 400),
            child: TvScrollableArea(
              layout: TvScrollControlLayout.sideRail,
              isWebOverride: true,
              scrollStep: 200.0,
              builder: (_, controller) => ListView.builder(
                controller: controller,
                itemExtent: 80,
                itemCount: 20,
                itemBuilder: (_, i) => Text('Row $i'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final upSize = tester.getSize(find.bySemanticsLabel('Gulir ke atas'));
        final downSize = tester.getSize(
          find.bySemanticsLabel('Gulir ke bawah'),
        );
        expect(upSize.width, greaterThanOrEqualTo(48.0));
        expect(upSize.height, greaterThanOrEqualTo(48.0));
        expect(downSize.width, greaterThanOrEqualTo(48.0));
        expect(downSize.height, greaterThanOrEqualTo(48.0));

        // Explicit scrollStep override (200.0) works cleanly.
        await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
        await tester.pumpAndSettle();
        final listView = tester.widget<ListView>(find.byType(ListView));
        expect(listView.controller!.offset, closeTo(200.0, 0.1));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AC-004: ExcludeFocus prevents D-Pad arrow traversal from landing on ▲/▼ controls',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final focusNodes = List.generate(12, (_) => FocusNode());
        addTearDown(() {
          for (final n in focusNodes) {
            n.dispose();
          }
        });

        await tester.pumpWidget(
          wrapTv(
            size: const Size(800, 320),
            child: TvScrollableArea(
              layout: TvScrollControlLayout.sideRail,
              isWebOverride: true,
              builder: (_, controller) => ListView.builder(
                controller: controller,
                itemExtent: 80,
                itemCount: focusNodes.length,
                itemBuilder: (_, i) => FocusableWidget(
                  autofocus: i == 0,
                  focusNode: focusNodes[i],
                  onSelect: () {},
                  builder: (focused) => Text('Item $i ($focused)'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(focusNodes[0].hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(focusNodes[1].hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(
          focusNodes.any((n) => n.hasFocus),
          isTrue,
          reason:
              'Focus must stay on content items, never on excluded ▲/▼ rail',
        );
      },
    );

    testWidgets(
      'CON-005 & DEF-05: external controller not double-disposed & controller swap resets pending target',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final controllerA = ScrollController();
        final controllerB = ScrollController();
        addTearDown(controllerA.dispose);
        addTearDown(controllerB.dispose);

        Widget buildWith(ScrollController ctrl) => wrapTv(
          size: const Size(800, 400),
          child: TvScrollableArea(
            controller: ctrl,
            isWebOverride: true,
            builder: (_, c) => SingleChildScrollView(
              key: ValueKey(c),
              controller: c,
              child: const SizedBox(height: 2000),
            ),
          ),
        );

        await tester.pumpWidget(buildWith(controllerA));
        await tester.pumpAndSettle();

        // Trigger two rapid taps on controllerA (pending target = 520.0), then swap mid-animation to controllerB.
        await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
        await tester.pump(const Duration(milliseconds: 30));
        await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pumpWidget(buildWith(controllerB));
        await tester.pumpAndSettle();

        expect(controllerB.offset, 0.0);
        await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
        await tester.pumpAndSettle();
        // Must scroll cleanly from controllerB's 0.0 (260.0), not stale controllerA target (520.0 + 260.0).
        expect(controllerB.offset, closeTo(260.0, 0.1));

        // Unmount and verify external controllers remain live.
        await tester.pumpWidget(wrapTv(child: const SizedBox.shrink()));
        await tester.pumpAndSettle();
        expect(() => controllerA.addListener(() {}), returnsNormally);
        expect(() => controllerB.addListener(() {}), returnsNormally);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'TASK-009: ScrollMetricsNotification reactively toggles ▲/▼ visibility when content expands and shrinks at 1600x720',
      (tester) async {
        tester.view.physicalSize = const Size(1600, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final countNotifier = ValueNotifier<int>(2);
        addTearDown(countNotifier.dispose);

        await tester.pumpWidget(
          wrapTv(
            size: const Size(800, 400),
            child: ValueListenableBuilder<int>(
              valueListenable: countNotifier,
              builder: (_, count, _) => TvScrollableArea(
                layout: TvScrollControlLayout.sideRail,
                isWebOverride: true,
                builder: (_, controller) => ListView.builder(
                  controller: controller,
                  itemExtent: 80,
                  itemCount: count,
                  itemBuilder: (_, i) => Text('Dynamic $i'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('Gulir ke bawah'), findsNothing);

        countNotifier.value = 15;
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsOneWidget);
        expect(find.bySemanticsLabel('Gulir ke atas'), findsOneWidget);

        countNotifier.value = 2;
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
