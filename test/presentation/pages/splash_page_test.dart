import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_theme.dart';
import 'package:miqotul_khoir_tv/domain/entities/settings.dart';
import 'package:miqotul_khoir_tv/domain/errors/web_storage_unavailable_exception.dart';
import 'package:miqotul_khoir_tv/domain/repositories/city_repository.dart';
import 'package:miqotul_khoir_tv/domain/repositories/settings_repository.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_state.dart';
import 'package:miqotul_khoir_tv/presentation/pages/setup_wizard/setup_wizard_page.dart';
import 'package:miqotul_khoir_tv/presentation/pages/splash_page.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockCityRepository extends Mock implements CityRepository {}

class MockSettingsCubit extends Mock implements SettingsCubit {}

void main() {
  late MockSettingsRepository mockSettingsRepo;
  late MockCityRepository mockCityRepo;
  late MockSettingsCubit mockSettingsCubit;

  setUp(() {
    mockSettingsRepo = MockSettingsRepository();
    mockCityRepo = MockCityRepository();
    mockSettingsCubit = MockSettingsCubit();

    when(
      () => mockSettingsCubit.state,
    ).thenReturn(const SettingsLoaded(settings: Settings()));
    when(
      () => mockSettingsCubit.stream,
    ).thenAnswer((_) => const Stream<SettingsState>.empty());
    when(() => mockSettingsCubit.loadSettings()).thenAnswer((_) async {});
    when(() => mockCityRepo.getProvinces()).thenAnswer((_) async => const []);
  });

  Widget buildSplash({Duration startupDelay = Duration.zero}) {
    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      builder: (_, _) => MultiRepositoryProvider(
        providers: [
          RepositoryProvider<SettingsRepository>.value(value: mockSettingsRepo),
          RepositoryProvider<CityRepository>.value(value: mockCityRepo),
        ],
        child: BlocProvider<SettingsCubit>.value(
          value: mockSettingsCubit,
          child: MaterialApp(
            theme: IslamicTheme.darkTheme(),
            home: SplashPage(startupDelay: startupDelay),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'renders actionable Indonesian error state and retries on WebStorageUnavailableException',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      var callCount = 0;
      when(() => mockSettingsRepo.isFirstRun()).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          throw const WebStorageUnavailableException(
            'IndexedDB diblokir oleh mode Private.',
          );
        }
        return true;
      });

      await tester.pumpWidget(buildSplash());
      await tester.pump();
      await tester.pump();

      expect(find.text('Penyimpanan Browser Tidak Tersedia'), findsOneWidget);
      expect(find.text('Coba Muat Ulang'), findsOneWidget);
      expect(find.byType(SetupWizardPage), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Coba Muat Ulang'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(callCount, equals(2));
      expect(find.byType(SetupWizardPage), findsOneWidget);
    },
  );

  testWidgets('retry CTA is operable via keyboard Enter key', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    var callCount = 0;
    when(() => mockSettingsRepo.isFirstRun()).thenAnswer((_) async {
      callCount++;
      if (callCount == 1) {
        throw const WebStorageUnavailableException('IndexedDB blocked');
      }
      return true;
    });

    await tester.pumpWidget(buildSplash());
    await tester.pump();
    await tester.pump();

    expect(find.text('Coba Muat Ulang'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(callCount, equals(2));
    expect(find.byType(SetupWizardPage), findsOneWidget);
  });
}
