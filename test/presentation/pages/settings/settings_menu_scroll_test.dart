import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_theme.dart';
import 'package:miqotul_khoir_tv/domain/entities/display_state.dart';
import 'package:miqotul_khoir_tv/domain/entities/imam_schedule.dart';
import 'package:miqotul_khoir_tv/domain/entities/settings.dart';
import 'package:miqotul_khoir_tv/domain/repositories/imam_repository.dart';
import 'package:miqotul_khoir_tv/domain/repositories/imam_schedule_repository.dart';
import 'package:miqotul_khoir_tv/domain/repositories/slideshow_image_repository.dart';
import 'package:miqotul_khoir_tv/domain/repositories/wisdom_quote_repository.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/display_state/display_state_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_state.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/about_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/settings_menu_page.dart';
import 'package:mocktail/mocktail.dart';

class MockSettingsCubit extends Mock implements SettingsCubit {}

class MockWisdomQuoteRepository extends Mock implements WisdomQuoteRepository {}

class MockSlideshowImageRepository extends Mock
    implements SlideshowImageRepository {}

class MockSlideshowFileStorageService extends Mock
    implements SlideshowFileStorageService {}

class MockImamRepository extends Mock implements ImamRepository {}

class MockImamScheduleRepository extends Mock
    implements ImamScheduleRepository {}

class MockDisplayStateCubit extends Mock implements DisplayStateCubit {}

void main() {
  late MockSettingsCubit mockSettingsCubit;
  late MockWisdomQuoteRepository mockWisdomRepo;
  late MockSlideshowImageRepository mockSlideshowRepo;
  late MockSlideshowFileStorageService mockSlideshowStorage;
  late MockImamRepository mockImamRepo;
  late MockImamScheduleRepository mockImamScheduleRepo;
  late MockDisplayStateCubit mockDisplayStateCubit;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    mockSettingsCubit = MockSettingsCubit();
    mockWisdomRepo = MockWisdomQuoteRepository();
    mockSlideshowRepo = MockSlideshowImageRepository();
    mockSlideshowStorage = MockSlideshowFileStorageService();
    mockImamRepo = MockImamRepository();
    mockImamScheduleRepo = MockImamScheduleRepository();
    mockDisplayStateCubit = MockDisplayStateCubit();

    const settings = Settings();
    when(
      () => mockSettingsCubit.state,
    ).thenReturn(const SettingsLoaded(settings: settings));
    when(
      () => mockSettingsCubit.stream,
    ).thenAnswer((_) => Stream.value(const SettingsLoaded(settings: settings)));
    when(() => mockSettingsCubit.isPinEnabled).thenReturn(false);
    when(() => mockWisdomRepo.getAll()).thenAnswer((_) async => const []);
    when(
      () => mockWisdomRepo.getByIds(any()),
    ).thenAnswer((_) async => const []);
    when(() => mockSlideshowRepo.getAll()).thenAnswer((_) async => const []);
    when(() => mockImamRepo.getAll()).thenAnswer((_) async => const []);
    when(
      () => mockImamScheduleRepo.getRawScheduleForDay(any()),
    ).thenAnswer((_) async => const <ImamSchedule>[]);
    when(
      () => mockImamScheduleRepo.getScheduleForDay(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => mockDisplayStateCubit.state,
    ).thenReturn(StandbyState(currentTime: DateTime(2026, 12, 9, 10, 0)));
    when(
      () => mockDisplayStateCubit.stream,
    ).thenAnswer((_) => const Stream.empty());
  });

  Widget buildMenu({bool? isWebOverride}) {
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
          RepositoryProvider<ImamRepository>.value(value: mockImamRepo),
          RepositoryProvider<ImamScheduleRepository>.value(
            value: mockImamScheduleRepo,
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: mockSettingsCubit),
            BlocProvider<DisplayStateCubit>.value(value: mockDisplayStateCubit),
          ],
          child: MaterialApp(
            theme: IslamicTheme.darkTheme(),
            home: SettingsMenuPage(isWebOverride: isWebOverride),
          ),
        ),
      ),
    );
  }

  group('SettingsMenuPage sidebar cursor scroll (TASK-003, AC-006)', () {
    testWidgets(
      'Web (1920x1080): clicking Gulir ke bawah reveals Mode Hemat Daya, Reset Data, Tentang Aplikasi without overlap',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildMenu(isWebOverride: true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final downFinder = find.bySemanticsLabel('Gulir ke bawah').first;
        final upFinder = find.bySemanticsLabel('Gulir ke atas').first;
        expect(downFinder, findsOneWidget);
        expect(upFinder, findsOneWidget);

        // Footer controls must sit above 'Tutup Pengaturan' without overlapping.
        final downBottom = tester.getBottomLeft(downFinder).dy;
        final closeTop = tester.getTopLeft(find.text('Tutup Pengaturan')).dy;
        expect(downBottom, lessThanOrEqualTo(closeTop));

        // Scroll to bottom via cursor button clicks.
        for (var i = 0; i < 8; i++) {
          await tester.tap(downFinder);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }

        expect(find.text('Mode Hemat Daya'), findsWidgets);
        expect(find.text('Reset Data'), findsWidgets);
        expect(find.text('Tentang Aplikasi'), findsWidgets);

        // MUT-04 & DEF-04: actually tap 'Tentang Aplikasi' in the sidebar to prove
        // viewport clickability (not cacheExtent) AND verify AboutSection receives
        // forwarded isWebOverride: true showing its own sideRail ▲/▼ controls.
        await tester.tap(find.text('Tentang Aplikasi').first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.descendant(
            of: find.byType(AboutSection),
            matching: find.bySemanticsLabel('Gulir ke bawah'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Web (1600x720): sidebar cursor scroll renders without layout overflow',
      (tester) async {
        tester.view.physicalSize = const Size(1600, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildMenu(isWebOverride: true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.bySemanticsLabel('Gulir ke bawah'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Android TV (isWebOverride: false): hides ▲/▼ sidebar buttons while keeping Scrollbar & Tutup Pengaturan',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildMenu(isWebOverride: false));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.bySemanticsLabel('Gulir ke atas'), findsNothing);
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsNothing);
        expect(find.byType(Scrollbar), findsWidgets);
        expect(find.text('Tutup Pengaturan'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
