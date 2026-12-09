import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_theme.dart';
import 'package:miqotul_khoir_tv/core/theme/tv_safe_area.dart';
import 'package:miqotul_khoir_tv/domain/entities/display_state.dart';
import 'package:miqotul_khoir_tv/domain/entities/imam.dart';
import 'package:miqotul_khoir_tv/domain/entities/imam_schedule.dart';
import 'package:miqotul_khoir_tv/domain/entities/imam_schedule_display.dart';
import 'package:miqotul_khoir_tv/domain/entities/settings.dart';
import 'package:miqotul_khoir_tv/domain/repositories/imam_repository.dart';
import 'package:miqotul_khoir_tv/domain/repositories/imam_schedule_repository.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/display_state/display_state_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_state.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/imam_schedule_section.dart';
import 'package:mocktail/mocktail.dart';

class MockSettingsCubit extends Mock implements SettingsCubit {}

class MockImamRepository extends Mock implements ImamRepository {}

class MockImamScheduleRepository extends Mock
    implements ImamScheduleRepository {}

class MockDisplayStateCubit extends Mock implements DisplayStateCubit {}

void main() {
  late MockSettingsCubit mockSettingsCubit;
  late MockImamRepository mockImamRepo;
  late MockImamScheduleRepository mockImamScheduleRepo;
  late MockDisplayStateCubit mockDisplayStateCubit;

  final imams = [
    for (var i = 1; i <= 12; i++)
      Imam(id: i, name: 'Ust. Imam Contoh $i', isActive: true),
  ];

  final mondaySlots = [
    const ImamScheduleDisplay(
      dayOfWeek: 1,
      prayerName: 'subuh',
      prayerLabel: 'Subuh',
      imamId: 10,
      imamName: 'Ust. Imam Contoh 10',
    ),
    const ImamScheduleDisplay(
      dayOfWeek: 1,
      prayerName: 'dzuhur',
      prayerLabel: 'Dzuhur',
    ),
    const ImamScheduleDisplay(
      dayOfWeek: 1,
      prayerName: 'ashar',
      prayerLabel: 'Ashar',
    ),
    const ImamScheduleDisplay(
      dayOfWeek: 1,
      prayerName: 'maghrib',
      prayerLabel: 'Maghrib',
    ),
    const ImamScheduleDisplay(
      dayOfWeek: 1,
      prayerName: 'isya',
      prayerLabel: 'Isya',
    ),
  ];

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    mockSettingsCubit = MockSettingsCubit();
    mockImamRepo = MockImamRepository();
    mockImamScheduleRepo = MockImamScheduleRepository();
    mockDisplayStateCubit = MockDisplayStateCubit();

    const settings = Settings(isImamScheduleEnabled: true);
    when(
      () => mockSettingsCubit.state,
    ).thenReturn(const SettingsLoaded(settings: settings));
    when(
      () => mockSettingsCubit.stream,
    ).thenAnswer((_) => Stream.value(const SettingsLoaded(settings: settings)));
    when(() => mockImamRepo.getAll()).thenAnswer((_) async => imams);
    when(() => mockImamScheduleRepo.getRawScheduleForDay(any())).thenAnswer((
      invocation,
    ) async {
      final day = invocation.positionalArguments.first as int;
      if (day == 1) {
        return const [
          ImamSchedule(id: 1, dayOfWeek: 1, prayerName: 'subuh', imamId: 10),
        ];
      }
      return const <ImamSchedule>[];
    });
    when(
      () => mockImamScheduleRepo.getScheduleForDay(any()),
    ).thenAnswer((_) async => mondaySlots);
    when(
      () => mockDisplayStateCubit.state,
    ).thenReturn(StandbyState(currentTime: DateTime(2026, 12, 9, 10, 0)));
    when(
      () => mockDisplayStateCubit.stream,
    ).thenAnswer((_) => const Stream.empty());
  });

  Widget buildPanel({bool? isWebOverride}) {
    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      builder: (_, _) => MultiRepositoryProvider(
        providers: [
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
            home: Scaffold(
              body: TVSafeArea(
                child: Row(
                  children: [
                    SizedBox(width: 400.w),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(32.w),
                        child: ImamScheduleSection(
                          isWebOverride: isWebOverride,
                        ),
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

  group('ImamScheduleSection & _ImamPickerDialog scroll (TASK-004, AC-007)', () {
    testWidgets(
      'Web (1920x1080): section shows sideRail ▲/▼, picker auto-jumps to Ust. Imam Contoh 10 with 76.h rows & Batal',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildPanel(isWebOverride: true));
        await tester.pumpAndSettle();

        // Main section shows sideRail scroll controls when enabled & overflowing.
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsOneWidget);

        // Scroll down via sideRail cursor button — verify real scroll progress
        // WITHOUT calling tester.ensureVisible (MUT-05).
        final sectionScrollView = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView).first,
        );
        expect(sectionScrollView.controller!.offset, 0.0);

        for (var i = 0; i < 6; i++) {
          await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }
        await tester.pumpAndSettle();
        expect(sectionScrollView.controller!.offset, greaterThan(0.0));

        // Open _ImamPickerDialog by directly tapping the now-visible Subuh slot.
        await tester.tap(find.text('Subuh'));
        await tester.pumpAndSettle();

        expect(find.byType(Dialog), findsOneWidget);
        // Assigned imam #10 must be auto-scrolled into view inside the dialog.
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('Ust. Imam Contoh 10'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.bySemanticsLabel('Gulir ke atas'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.bySemanticsLabel('Gulir ke bawah'),
          ),
          findsOneWidget,
        );
        final batalFinder = find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Batal'),
        );
        expect(batalFinder, findsOneWidget);

        // Non-overlapping footer below picker ListView.
        final listBottom = tester
            .getBottomLeft(
              find.descendant(
                of: find.byType(Dialog),
                matching: find.byType(ListView),
              ),
            )
            .dy;
        final batalTop = tester.getTopLeft(batalFinder).dy;
        expect(listBottom, lessThanOrEqualTo(batalTop));

        // Dismiss via Batal.
        await tester.tap(batalFinder);
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'MUT-05: Web (1600x720) renders section and _ImamPickerDialog without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(1600, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildPanel(isWebOverride: true));
        await tester.pumpAndSettle();

        for (var i = 0; i < 8; i++) {
          await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }
        await tester.pumpAndSettle();

        await tester.tap(find.text('Subuh'));
        await tester.pumpAndSettle();

        expect(find.byType(Dialog), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('Batal'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'MUT-05: 0-imam empty list opens _ImamPickerDialog with Kosongkan & Batal and hides ▲/▼',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        when(() => mockImamRepo.getAll()).thenAnswer((_) async => const []);
        when(
          () => mockImamScheduleRepo.getRawScheduleForDay(any()),
        ).thenAnswer((_) async => const <ImamSchedule>[]);

        await tester.pumpWidget(buildPanel(isWebOverride: true));
        await tester.pumpAndSettle();

        for (var i = 0; i < 6; i++) {
          await tester.tap(find.bySemanticsLabel('Gulir ke bawah'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }
        await tester.pumpAndSettle();

        await tester.tap(find.text('Subuh'));
        await tester.pumpAndSettle();

        expect(find.byType(Dialog), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('— Kosongkan —'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.bySemanticsLabel('Gulir ke atas'),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.bySemanticsLabel('Gulir ke bawah'),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('Batal'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
