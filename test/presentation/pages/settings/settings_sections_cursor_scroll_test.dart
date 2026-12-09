import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_theme.dart';
import 'package:miqotul_khoir_tv/core/theme/tv_safe_area.dart';
import 'package:miqotul_khoir_tv/domain/entities/display_state.dart';
import 'package:miqotul_khoir_tv/domain/entities/settings.dart';
import 'package:miqotul_khoir_tv/domain/entities/wisdom_quote.dart';
import 'package:miqotul_khoir_tv/domain/repositories/slideshow_image_repository.dart';
import 'package:miqotul_khoir_tv/domain/repositories/wisdom_quote_repository.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/display_state/display_state_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_state.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/about_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/alert_settings_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/dhuha_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/display_timing_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/identity_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/ihtiyat_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/iqomah_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/midnight_mode_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/reset_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/running_text_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/security_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/slideshow_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/treasury_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/wisdom_quote_section.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/tv_scrollable_area.dart';
import 'package:mocktail/mocktail.dart';

class MockSettingsCubit extends Mock implements SettingsCubit {}

class MockWisdomQuoteRepository extends Mock implements WisdomQuoteRepository {}

class MockSlideshowImageRepository extends Mock
    implements SlideshowImageRepository {}

class MockSlideshowFileStorageService extends Mock
    implements SlideshowFileStorageService {}

class MockDisplayStateCubit extends Mock implements DisplayStateCubit {}

void main() {
  late MockSettingsCubit mockSettingsCubit;
  late MockWisdomQuoteRepository mockWisdomRepo;
  late MockSlideshowImageRepository mockSlideshowRepo;
  late MockSlideshowFileStorageService mockSlideshowStorage;
  late MockDisplayStateCubit mockDisplayStateCubit;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    mockSettingsCubit = MockSettingsCubit();
    mockWisdomRepo = MockWisdomQuoteRepository();
    mockSlideshowRepo = MockSlideshowImageRepository();
    mockSlideshowStorage = MockSlideshowFileStorageService();
    mockDisplayStateCubit = MockDisplayStateCubit();

    const settings = Settings(
      isWisdomEnabled: true,
      isSlideshowEnabled: true,
      isMidnightModeEnabled: true,
      isTreasuryEnabled: true,
      isPreAdzanAlertEnabled: true,
      isPreIqomahAlertEnabled: true,
    );
    when(
      () => mockSettingsCubit.state,
    ).thenReturn(const SettingsLoaded(settings: settings));
    when(
      () => mockSettingsCubit.stream,
    ).thenAnswer((_) => Stream.value(const SettingsLoaded(settings: settings)));
    when(() => mockSettingsCubit.isPinEnabled).thenReturn(false);

    final quotes = [
      for (var i = 1; i <= 6; i++)
        WisdomQuote(
          id: 'q_$i',
          label: 'Kutipan $i',
          type: 'hadith',
          translationText: 'Teks kutipan nomor $i untuk pengujian scroll.',
          reference: 'HR. Contoh $i',
        ),
    ];
    when(() => mockWisdomRepo.getAll()).thenAnswer((_) async => quotes);
    when(() => mockWisdomRepo.getByIds(any())).thenAnswer((_) async => quotes);
    when(() => mockSlideshowRepo.getAll()).thenAnswer((_) async => const []);
    when(
      () => mockDisplayStateCubit.state,
    ).thenReturn(StandbyState(currentTime: DateTime(2026, 12, 9, 10, 0)));
    when(
      () => mockDisplayStateCubit.stream,
    ).thenAnswer((_) => const Stream.empty());
  });

  Widget buildInSettingsPanel(Widget section) {
    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      builder: (_, _) => MultiRepositoryProvider(
        providers: [
          RepositoryProvider<WisdomQuoteRepository>.value(
            value: mockWisdomRepo,
          ),
          RepositoryProvider<SlideshowImageRepository>.value(
            value: mockSlideshowRepo,
          ),
          RepositoryProvider<SlideshowFileStorageService>.value(
            value: mockSlideshowStorage,
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: mockSettingsCubit),
            BlocProvider<DisplayStateCubit>.value(value: mockDisplayStateCubit),
          ],
          child: MaterialApp(
            theme: IslamicTheme.darkTheme(),
            home: Scaffold(
              body: TVSafeArea(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 400.w),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(32.w),
                        child: section,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('Settings sections TvScrollableArea coverage (TASK-005..008, AC-008)', () {
    final allSections = <String, Widget Function()>{
      'IhtiyatSection': () => const IhtiyatSection(isWebOverride: true),
      'IqomahSection': () => const IqomahSection(isWebOverride: true),
      'DhuhaSection': () => const DhuhaSection(isWebOverride: true),
      'DisplayTimingSection': () =>
          const DisplayTimingSection(isWebOverride: true),
      'IdentitySection': () => const IdentitySection(isWebOverride: true),
      'AlertSettingsSection': () =>
          const AlertSettingsSection(isWebOverride: true),
      'RunningTextSection': () => const RunningTextSection(isWebOverride: true),
      'TreasurySection': () => const TreasurySection(isWebOverride: true),
      'SecuritySection': () => const SecuritySection(isWebOverride: true),
      'WisdomQuoteSection': () => const WisdomQuoteSection(isWebOverride: true),
      'SlideshowSection': () => const SlideshowSection(isWebOverride: true),
      'MidnightModeSection': () =>
          const MidnightModeSection(isWebOverride: true),
      'ResetSection': () => const ResetSection(isWebOverride: true),
      'AboutSection': () => const AboutSection(isWebOverride: true),
    };

    for (final entry in allSections.entries) {
      testWidgets(
        '${entry.key} renders with TvScrollableArea and zero overflow at 1920x1080 & 1600x720',
        (tester) async {
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          for (final viewport in const [Size(1920, 1080), Size(1600, 720)]) {
            tester.view.physicalSize = viewport;
            tester.view.devicePixelRatio = 1.0;

            await tester.pumpWidget(buildInSettingsPanel(entry.value()));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));

            expect(find.byType(TvScrollableArea), findsOneWidget);
            expect(find.byType(Scrollbar), findsOneWidget);
            expect(
              tester.takeException(),
              isNull,
              reason: '${entry.key} overflowed at $viewport',
            );
          }
        },
      );
    }

    testWidgets(
      'Short DhuhaSection hides Web ▲/▼ controls while overflowing IhtiyatSection displays them',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          buildInSettingsPanel(const DhuhaSection(isWebOverride: true)),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Gulir ke atas'), findsNothing);
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsNothing);

        await tester.pumpWidget(
          buildInSettingsPanel(const IhtiyatSection(isWebOverride: true)),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Gulir ke atas'), findsOneWidget);
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
        await tester.pumpAndSettle();
        final listView = tester.widget<ListView>(find.byType(ListView));
        expect(listView.controller!.offset, greaterThan(0.0));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AboutSection preserves both D-Pad arrow scrolling and Web cursor ▲/▼ without double-dispose',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          buildInSettingsPanel(const AboutSection(isWebOverride: true)),
        );
        await tester.pumpAndSettle();

        final scrollView = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView),
        );
        final controller = scrollView.controller!;
        expect(controller.offset, 0.0);

        // D-Pad arrowDown moves exactly 120.0.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(controller.offset, 120.0);

        // Web cursor ▼ scrolls further cleanly.
        await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
        await tester.pumpAndSettle();
        expect(controller.offset, greaterThan(120.0));

        // Unmount cleanly without double-disposing _scrollController.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'DEF-01 & MUT-06: WisdomQuoteSection & MidnightModeSection remain scrollable via Web ▲/▼ even when feature toggle is OFF',
      (tester) async {
        tester.view.physicalSize = const Size(1600, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const disabledSettings = Settings(
          isWisdomEnabled: false,
          isMidnightModeEnabled: false,
        );
        when(
          () => mockSettingsCubit.state,
        ).thenReturn(const SettingsLoaded(settings: disabledSettings));
        when(() => mockSettingsCubit.stream).thenAnswer(
          (_) => Stream.value(const SettingsLoaded(settings: disabledSettings)),
        );

        // WisdomQuoteSection when OFF: ▲/▼ must NOT be blocked by IgnorePointer.
        await tester.pumpWidget(
          buildInSettingsPanel(const WisdomQuoteSection(isWebOverride: true)),
        );
        await tester.pumpAndSettle();

        final wisdomScroll = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView),
        );
        expect(wisdomScroll.controller!.offset, 0.0);
        await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
        await tester.pumpAndSettle();
        expect(wisdomScroll.controller!.offset, greaterThan(0.0));

        // MidnightModeSection when OFF: ▲/▼ must NOT be blocked by IgnorePointer.
        await tester.pumpWidget(
          buildInSettingsPanel(const MidnightModeSection(isWebOverride: true)),
        );
        await tester.pumpAndSettle();

        final midnightScroll = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView),
        );
        expect(midnightScroll.controller!.offset, 0.0);
        await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
        await tester.pumpAndSettle();
        expect(midnightScroll.controller!.offset, greaterThan(0.0));
        expect(tester.takeException(), isNull);
      },
    );
  });
}
