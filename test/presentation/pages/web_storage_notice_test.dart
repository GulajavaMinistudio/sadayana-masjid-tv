import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:miqotul_khoir_tv/core/theme/islamic_theme.dart';
import 'package:miqotul_khoir_tv/domain/entities/settings.dart';
import 'package:miqotul_khoir_tv/domain/entities/setup_wizard_data.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/settings/settings_state.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/setup_wizard/setup_wizard_cubit.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/setup_wizard/setup_wizard_state.dart';
import 'package:miqotul_khoir_tv/presentation/pages/settings/sections/reset_section.dart';
import 'package:miqotul_khoir_tv/presentation/pages/setup_wizard/steps/welcome_step.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/web_storage_notice.dart';

class MockSetupWizardCubit extends Mock implements SetupWizardCubit {}

class MockSettingsCubit extends Mock implements SettingsCubit {}

void main() {
  late MockSetupWizardCubit mockWizardCubit;
  late MockSettingsCubit mockSettingsCubit;

  setUp(() {
    mockWizardCubit = MockSetupWizardCubit();
    mockSettingsCubit = MockSettingsCubit();

    when(() => mockWizardCubit.state).thenReturn(
      const SetupWizardInProgress(currentStep: 0, data: SetupWizardData()),
    );
    when(
      () => mockWizardCubit.stream,
    ).thenAnswer((_) => const Stream<SetupWizardState>.empty());
    when(
      () => mockSettingsCubit.state,
    ).thenReturn(const SettingsLoaded(settings: Settings()));
    when(
      () => mockSettingsCubit.stream,
    ).thenAnswer((_) => const Stream<SettingsState>.empty());
  });

  Widget wrapWidget(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      builder: (_, _) => MultiBlocProvider(
        providers: [
          BlocProvider<SetupWizardCubit>.value(value: mockWizardCubit),
          BlocProvider<SettingsCubit>.value(value: mockSettingsCubit),
        ],
        child: MaterialApp(
          theme: IslamicTheme.darkTheme(),
          home: Scaffold(body: child),
        ),
      ),
    );
  }

  testWidgets('WelcomeStep shows storage notice on Web and hides it on IO', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrapWidget(const WelcomeStep(isWebOverride: true)));
    await tester.pump();
    expect(find.text(WebStorageNotice.noticeCopy), findsOneWidget);

    await tester.pumpWidget(
      wrapWidget(const WelcomeStep(isWebOverride: false)),
    );
    await tester.pump();
    expect(find.text(WebStorageNotice.noticeCopy), findsNothing);
  });

  testWidgets('ResetSection shows storage notice on Web and hides it on IO', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrapWidget(const ResetSection(isWebOverride: true)),
    );
    await tester.pump();
    expect(find.text(WebStorageNotice.noticeCopy), findsOneWidget);

    await tester.pumpWidget(
      wrapWidget(const ResetSection(isWebOverride: false)),
    );
    await tester.pump();
    expect(find.text(WebStorageNotice.noticeCopy), findsNothing);
  });
}
