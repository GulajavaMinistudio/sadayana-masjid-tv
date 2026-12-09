import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_theme.dart';
import 'package:miqotul_khoir_tv/domain/entities/city.dart';
import 'package:miqotul_khoir_tv/domain/entities/setup_wizard_data.dart';
import 'package:miqotul_khoir_tv/domain/repositories/city_repository.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/setup_wizard/setup_wizard.dart';
import 'package:miqotul_khoir_tv/presentation/pages/setup_wizard/steps/location_step.dart';
import 'package:mocktail/mocktail.dart';

class MockSetupWizardCubit extends MockCubit<SetupWizardState>
    implements SetupWizardCubit {}

class MockCityRepository extends Mock implements CityRepository {}

void main() {
  late MockSetupWizardCubit mockCubit;
  late MockCityRepository mockCityRepo;

  final jawaBaratCities = [
    for (var i = 1; i <= 20; i++)
      City(
        id: i,
        provinceName: 'Jawa Barat',
        cityName: 'Kabupaten Contoh ${i.toString().padLeft(2, '0')}',
        latitude: -6.9,
        longitude: 107.6,
      ),
    const City(
      id: 21,
      provinceName: 'Jawa Barat',
      cityName: 'Kota Bandung',
      latitude: -6.9175,
      longitude: 107.6191,
    ),
    const City(
      id: 22,
      provinceName: 'Jawa Barat',
      cityName: 'Kota Bekasi',
      latitude: -6.2349,
      longitude: 106.9896,
    ),
    const City(
      id: 23,
      provinceName: 'Jawa Barat',
      cityName: 'Kabupaten Penukal Abab Lematang Ilir',
      latitude: -3.2,
      longitude: 103.9,
    ),
  ];

  final dkiCities = [
    for (var i = 1; i <= 4; i++)
      City(
        id: 100 + i,
        provinceName: 'DKI Jakarta',
        cityName: 'Kota Jakarta $i',
        latitude: -6.2,
        longitude: 106.8,
      ),
  ];

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(jawaBaratCities.first);
  });

  setUp(() {
    mockCubit = MockSetupWizardCubit();
    mockCityRepo = MockCityRepository();

    when(
      () => mockCityRepo.getProvinces(),
    ).thenAnswer((_) async => ['DKI Jakarta', 'Jawa Barat']);
    when(
      () => mockCityRepo.getCitiesByProvince('Jawa Barat'),
    ).thenAnswer((_) async => jawaBaratCities);
    when(
      () => mockCityRepo.getCitiesByProvince('DKI Jakarta'),
    ).thenAnswer((_) async => dkiCities);
  });

  Widget buildTestable({bool? isWebOverride}) {
    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      builder: (_, _) => MaterialApp(
        theme: IslamicTheme.darkTheme(),
        home: Scaffold(
          body: RepositoryProvider<CityRepository>.value(
            value: mockCityRepo,
            child: BlocProvider<SetupWizardCubit>.value(
              value: mockCubit,
              child: LocationStep(isWebOverride: isWebOverride),
            ),
          ),
        ),
      ),
    );
  }

  group('LocationStep _DropdownPickerDialog (TASK-002, AC-005)', () {
    testWidgets(
      'Web: auto-jumps to preselected Kota Bandung, shows ▲/▼ & Tutup, scrolls up, and dismisses cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        when(() => mockCubit.state).thenReturn(
          const SetupWizardInProgress(
            currentStep: 2,
            data: SetupWizardData(
              provinceName: 'Jawa Barat',
              cityName: 'Kota Bandung',
            ),
          ),
        );

        await tester.pumpWidget(buildTestable(isWebOverride: true));
        await tester.pumpAndSettle();

        // Tap City dropdown showing 'Kota Bandung'.
        await tester.tap(find.text('Kota Bandung'));
        await tester.pumpAndSettle();

        expect(find.byType(Dialog), findsOneWidget);
        // Selected item 'Kota Bandung' must be visible immediately after open (auto-jumped).
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('Kota Bandung'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.byIcon(Icons.check),
          ),
          findsOneWidget,
        );
        // Longest city name (36 chars) renders without overflow.
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('Kabupaten Penukal Abab Lematang Ilir'),
          ),
          findsOneWidget,
        );

        final upFinder = find.bySemanticsLabel('Gulir ke atas');
        final downFinder = find.bySemanticsLabel('Gulir ke bawah');
        final closeFinder = find.text('Tutup');
        expect(upFinder, findsOneWidget);
        expect(downFinder, findsOneWidget);
        expect(closeFinder, findsOneWidget);

        // Non-overlapping footer below ListView.
        final listBottom = tester
            .getBottomLeft(
              find.descendant(
                of: find.byType(Dialog),
                matching: find.byType(ListView),
              ),
            )
            .dy;
        final closeTop = tester.getTopLeft(closeFinder).dy;
        expect(listBottom, lessThanOrEqualTo(closeTop));

        // Tapping 'Gulir ke atas' scrolls toward earlier items.
        final listView = tester.widget<ListView>(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.byType(ListView),
          ),
        );
        final initialOffset = listView.controller!.offset;
        expect(initialOffset, greaterThan(0.0));

        await tester.tap(upFinder);
        await tester.pumpAndSettle();
        expect(listView.controller!.offset, lessThan(initialOffset));

        // Tapping 'Tutup' dismisses dialog without changing selection.
        await tester.tap(closeFinder);
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(find.text('Kota Bandung'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Short list (DKI Jakarta, 4 cities) hides ▲/▼ on Web while keeping Tutup and zero overflow at 1600x720',
      (tester) async {
        tester.view.physicalSize = const Size(1600, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        when(() => mockCubit.state).thenReturn(
          const SetupWizardInProgress(
            currentStep: 2,
            data: SetupWizardData(
              provinceName: 'DKI Jakarta',
              cityName: 'Kota Jakarta 1',
            ),
          ),
        );

        await tester.pumpWidget(buildTestable(isWebOverride: true));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kota Jakarta 1'));
        await tester.pumpAndSettle();

        expect(find.byType(Dialog), findsOneWidget);
        expect(find.bySemanticsLabel('Gulir ke atas'), findsNothing);
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsNothing);
        expect(find.text('Tutup'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Android TV (isWebOverride: false) hides ▲/▼ even on 23-city list, preserves auto-jump and Tutup',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        when(() => mockCubit.state).thenReturn(
          const SetupWizardInProgress(
            currentStep: 2,
            data: SetupWizardData(
              provinceName: 'Jawa Barat',
              cityName: 'Kota Bandung',
            ),
          ),
        );

        await tester.pumpWidget(buildTestable(isWebOverride: false));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kota Bandung'));
        await tester.pumpAndSettle();

        expect(find.byType(Dialog), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('Kota Bandung'),
          ),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('Gulir ke atas'), findsNothing);
        expect(find.bySemanticsLabel('Gulir ke bawah'), findsNothing);
        expect(find.text('Tutup'), findsOneWidget);
        expect(find.byType(Scrollbar), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'DEF-03 & MUT-03: 23-city list with longest 36-char city at 1600x720 has >= 48px rows and clamps last-index jump cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(1600, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        when(() => mockCubit.state).thenReturn(
          const SetupWizardInProgress(
            currentStep: 2,
            data: SetupWizardData(
              provinceName: 'Jawa Barat',
              cityName: 'Kabupaten Penukal Abab Lematang Ilir',
            ),
          ),
        );

        await tester.pumpWidget(buildTestable(isWebOverride: true));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kabupaten Penukal Abab Lematang Ilir'));
        await tester.pumpAndSettle();

        expect(find.byType(Dialog), findsOneWidget);
        final longestCityFinder = find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Kabupaten Penukal Abab Lematang Ilir'),
        );
        expect(longestCityFinder, findsOneWidget);

        // Verify row height satisfies >= 48px TV hit-target minimum even at 720p.
        final listView = tester.widget<ListView>(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.byType(ListView),
          ),
        );
        expect(listView.itemExtent, greaterThanOrEqualTo(48.0));
        expect(
          listView.controller!.offset,
          equals(listView.controller!.position.maxScrollExtent),
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
