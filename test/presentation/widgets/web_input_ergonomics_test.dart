import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_colors.dart';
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
import 'package:miqotul_khoir_tv/presentation/pages/main_display_page.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/pin_gate_page.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/settings_menu_page.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/focusable_text_field.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/pin_input_widget.dart';

class MockDisplayStateCubit extends Mock implements DisplayStateCubit {}

class MockSettingsCubit extends Mock implements SettingsCubit {}

class MockWisdomQuoteRepository extends Mock implements WisdomQuoteRepository {}

class MockSlideshowImageRepository extends Mock
    implements SlideshowImageRepository {}

class MockSlideshowFileStorageService extends Mock
    implements SlideshowFileStorageService {}

class MockImamRepository extends Mock implements ImamRepository {}

class MockImamScheduleRepository extends Mock
    implements ImamScheduleRepository {}

void main() {
  testWidgets(
    'FocusableTextField on Web blurs cleanly to another field without stealing focus back',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controllerA = TextEditingController();
      final controllerB = TextEditingController();
      addTearDown(controllerA.dispose);
      addTearDown(controllerB.dispose);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1920, 1080),
          minTextAdapt: true,
          builder: (_, _) => MaterialApp(
            theme: IslamicTheme.darkTheme(),
            home: Scaffold(
              body: Column(
                children: [
                  FocusableTextField(
                    controller: controllerA,
                    hintText: 'Field A',
                    isWebOverride: true,
                  ),
                  FocusableTextField(
                    controller: controllerB,
                    hintText: 'Field B',
                    isWebOverride: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final fieldA = find.widgetWithText(TextField, 'Field A');
      final fieldB = find.widgetWithText(TextField, 'Field B');

      await tester.tap(fieldA);
      await tester.pump();
      await tester.enterText(fieldA, 'Masjid Al-Fajr');
      await tester.pump();

      await tester.tap(fieldB);
      await tester.pump();
      await tester.enterText(fieldB, 'Jl. Merdeka');
      await tester.pump(const Duration(milliseconds: 250));

      expect(controllerA.text, equals('Masjid Al-Fajr'));
      expect(controllerB.text, equals('Jl. Merdeka'));
      final textFieldBWidget = tester.widget<TextField>(fieldB);
      expect(textFieldBWidget.focusNode?.hasFocus, isTrue);
    },
  );

  testWidgets(
    'PinInputWidget on Web ignores duplicate keydown digits while hidden TextField owns focus',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? completedPin;
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1920, 1080),
          minTextAdapt: true,
          builder: (_, _) => MaterialApp(
            theme: IslamicTheme.darkTheme(),
            home: Scaffold(
              body: PinInputWidget(
                isWebOverride: true,
                onCompleted: (pin) => completedPin = pin,
              ),
            ),
          ),
        ),
      );

      // Tap PIN widget so _hiddenFocusNode becomes focused
      await tester.tap(find.byType(PinInputWidget));
      await tester.pump();
      await tester.pump();

      final hiddenTextField = tester.widget<TextField>(
        find.byType(TextField, skipOffstage: false),
      );
      expect(hiddenTextField.focusNode?.hasFocus, isTrue);

      // Active digit box keeps its golden focus highlight while hidden TextField owns focus
      final containers = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(PinInputWidget),
              matching: find.byType(Container),
            ),
          )
          .where((c) => c.decoration is BoxDecoration)
          .toList();
      expect(
        ((containers.first.decoration! as BoxDecoration).border! as Border)
            .top
            .color,
        equals(IslamicColors.goldAmber),
      );

      // Sending a keydown digit while hidden TextField has focus on Web is ignored by
      // Focus handler (preventing double-entry alongside DOM input).
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await tester.pump();
      expect(completedPin, isNull);

      // Typing via TextField input records exact 6 digits once
      for (final d in ['1', '2', '3', '4', '5', '6']) {
        hiddenTextField.controller!.text = d;
        await tester.pump();
      }
      expect(completedPin, equals('123456'));
    },
  );

  group('Web Escape semantics (D-008)', () {
    late MockDisplayStateCubit mockDisplayCubit;
    late MockSettingsCubit mockSettingsCubit;
    late MockWisdomQuoteRepository mockWisdomRepo;
    late MockSlideshowImageRepository mockSlideshowRepo;
    late MockSlideshowFileStorageService mockSlideshowStorage;
    late MockImamRepository mockImamRepo;
    late MockImamScheduleRepository mockScheduleRepo;

    setUp(() {
      mockDisplayCubit = MockDisplayStateCubit();
      mockSettingsCubit = MockSettingsCubit();
      mockWisdomRepo = MockWisdomQuoteRepository();
      mockSlideshowRepo = MockSlideshowImageRepository();
      mockSlideshowStorage = MockSlideshowFileStorageService();
      mockImamRepo = MockImamRepository();
      mockScheduleRepo = MockImamScheduleRepository();

      final midnight = MidnightStandbyState(
        currentTime: DateTime(2026, 3, 16, 23, 45),
        subuhTime: DateTime(2026, 3, 17, 4, 30),
        subuhLabel: 'Subuh - 04:30',
      );
      when(() => mockDisplayCubit.state).thenReturn(midnight);
      when(
        () => mockDisplayCubit.stream,
      ).thenAnswer((_) => Stream.value(midnight));
      when(() => mockDisplayCubit.onAppResumed()).thenAnswer((_) {});
      when(() => mockDisplayCubit.onSettingsChanged()).thenAnswer((_) async {});

      when(
        () => mockSettingsCubit.state,
      ).thenReturn(SettingsLoaded(settings: const Settings()));
      when(() => mockSettingsCubit.stream).thenAnswer(
        (_) => Stream.value(SettingsLoaded(settings: const Settings())),
      );
      when(() => mockSettingsCubit.isPinEnabled).thenReturn(true);

      when(() => mockWisdomRepo.getAll()).thenAnswer((_) async => const []);
      when(
        () => mockWisdomRepo.getByIds(any()),
      ).thenAnswer((_) async => const []);
      when(() => mockSlideshowRepo.getAll()).thenAnswer((_) async => const []);
      when(() => mockImamRepo.getAll()).thenAnswer((_) async => const []);
      when(
        () => mockScheduleRepo.getRawScheduleForDay(any()),
      ).thenAnswer((_) async => const <ImamSchedule>[]);
      when(
        () => mockScheduleRepo.getScheduleForDay(any()),
      ).thenAnswer((_) async => const []);
    });

    Widget wrapProviders(Widget home) {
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
              value: mockScheduleRepo,
            ),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider<DisplayStateCubit>.value(value: mockDisplayCubit),
              BlocProvider<SettingsCubit>.value(value: mockSettingsCubit),
            ],
            child: MaterialApp(theme: IslamicTheme.darkTheme(), home: home),
          ),
        ),
      );
    }

    testWidgets(
      'MainDisplayPage on Web ignores Escape while Enter still opens PinGatePage',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrapProviders(const MainDisplayPage(isWebOverride: true)),
        );
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(find.byType(PinGatePage), findsNothing);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(PinGatePage), findsOneWidget);
      },
    );

    testWidgets('PinGatePage and SettingsMenuPage pop on Escape when on Web', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var pinPopped = false;
      await tester.pumpWidget(
        wrapProviders(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PinGatePage(isWebOverride: true),
                  ),
                );
                pinPopped = true;
              },
              child: const Text('OpenPIN'),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('OpenPIN'));
      await tester.pumpAndSettle();
      expect(find.byType(PinGatePage), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(pinPopped, isTrue);

      var menuPopped = false;
      await tester.pumpWidget(
        wrapProviders(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SettingsMenuPage(isWebOverride: true),
                  ),
                );
                menuPopped = true;
              },
              child: const Text('OpenMenu'),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('OpenMenu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SettingsMenuPage), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(menuPopped, isTrue);
    });
  });
}
