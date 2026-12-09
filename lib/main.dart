import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'bootstrap/platform_bootstrap.dart';
import 'core/platform/audio_unlock_controller.dart';
import 'core/platform/fullscreen_service.dart';
import 'core/platform/screen_wake_lock_service.dart';
import 'core/theme/app_scroll_behavior.dart';
import 'core/theme/islamic_theme.dart';
import 'data/datasources/city_local_data_source.dart';
import 'data/datasources/database_helper.dart';
import 'data/datasources/imam_local_data_source.dart';
import 'data/datasources/imam_schedule_local_data_source.dart';
import 'data/datasources/settings_local_data_source.dart';
import 'data/datasources/slideshow_image_local_data_source.dart';
import 'data/datasources/wisdom_quote_local_data_source.dart';
import 'data/repositories/city_repository_impl.dart';
import 'data/repositories/imam_repository_impl.dart';
import 'data/repositories/imam_schedule_repository_impl.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'data/repositories/slideshow_image_repository_impl.dart';
import 'data/repositories/wisdom_quote_repository_impl.dart';
import 'data/services/audio_alert_service_impl.dart';
import 'data/services/error_reporting_service_factory.dart';
import 'data/services/slideshow_file_storage_service_factory.dart';
import 'domain/repositories/city_repository.dart';
import 'domain/repositories/imam_repository.dart';
import 'domain/repositories/imam_schedule_repository.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/repositories/slideshow_image_repository.dart';
import 'domain/repositories/wisdom_quote_repository.dart';
import 'domain/services/slideshow_file_storage_service.dart';
import 'domain/usecases/calculate_prayer_times_use_case.dart';
import 'domain/usecases/evaluate_display_state_use_case.dart';
import 'presentation/cubits/display_state/display_state_cubit.dart';
import 'presentation/cubits/prayer_time/prayer_time_cubit.dart';
import 'presentation/cubits/settings/settings_cubit.dart';
import 'presentation/pages/splash_page.dart';
import 'presentation/widgets/web_portrait_guidance_overlay.dart';
import 'presentation/widgets/web_viewport_frame.dart';

/// Entry point aplikasi Miqotul Khoir TV.
///
/// Inisialisasi:
/// - [WidgetsFlutterBinding.ensureInitialized] — wajib sebelum runApp (TASK-032)
/// - SQLite FFI (Windows) — init desktop database factory
/// - Landscape lock — Android TV selalu landscape
/// - [ScreenUtilInit] — design baseline 1920×1080 (TASK-030)
/// - [IslamicTheme.darkTheme] — Islamic Glassmorphism theme (TASK-031)
/// - Dependency Injection (RepositoryProvider) — Settings & City Repositories
void main() async {
  // TASK-032: Pastikan binding sudah diinisialisasi sebelum runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Nonaktifkan runtime fetching Google Fonts — app ini 100% offline (REQ-offline).
  GoogleFonts.config.allowRuntimeFetching = false;

  // Init locale untuk intl package (DateFormat dengan 'id_ID')
  await initializeDateFormatting('id_ID', null);

  final bootstrap = createPlatformBootstrap();
  final bootstrapContext = await bootstrap.initialize();

  runApp(MiqotulKhoirApp(bootstrapContext: bootstrapContext));

  // logAppOpen / Web Analytics dipanggil SETELAH frame pertama dirender (non-blocking).
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(bootstrap.startTelemetry(bootstrapContext));
  });
}

/// Root widget aplikasi.
///
/// Mengelola lifecycle repositori, service platform, dan 3 global Cubit pada
/// [State] agar resize viewport atau toggle Fullscreen di Web (`ScreenUtilInit`
/// `didChangeMetrics`) tidak memicu kebocoran Cubit, Timer, atau AudioPlayer.
class MiqotulKhoirApp extends StatefulWidget {
  final PlatformBootstrapContext? bootstrapContext;

  const MiqotulKhoirApp({super.key, this.bootstrapContext});

  @override
  State<MiqotulKhoirApp> createState() => _MiqotulKhoirAppState();
}

class _MiqotulKhoirAppState extends State<MiqotulKhoirApp> {
  late final SettingsRepository _settingsRepository;
  late final CityRepository _cityRepository;
  late final WisdomQuoteRepository _wisdomQuoteRepository;
  late final SlideshowImageRepository _slideshowImageRepository;
  late final SlideshowFileStorageService _slideshowFileStorageService;
  late final ImamRepository _imamRepository;
  late final ImamScheduleRepository _imamScheduleRepository;

  late final ScreenWakeLockService _wakeLockService;
  late final FullscreenService _fullscreenService;
  late final AudioUnlockController _audioUnlockController;
  late final bool _ownsAudioUnlockController;

  late final PrayerTimeCubit _prayerTimeCubit;
  late final DisplayStateCubit _displayStateCubit;
  late final SettingsCubit _settingsCubit;

  @override
  void initState() {
    super.initState();

    final dbHelper = DatabaseHelper();

    final settingsDataSource = SettingsLocalDataSource(dbHelper);
    final cityDataSource = CityLocalDataSource(dbHelper);

    _settingsRepository = SettingsRepositoryImpl(settingsDataSource);
    _cityRepository = CityRepositoryImpl(cityDataSource);

    // TASK-057: Instansiasi WisdomQuoteRepository (baca dari JSON asset)
    final wisdomDataSource = WisdomQuoteLocalDataSource();
    _wisdomQuoteRepository = WisdomQuoteRepositoryImpl(wisdomDataSource);

    // TASK-044: Instansiasi SlideshowImageRepository dan SlideshowFileStorageService
    final slideshowDataSource = SlideshowImageLocalDataSource(dbHelper);
    _slideshowImageRepository = SlideshowImageRepositoryImpl(
      slideshowDataSource,
    );
    _slideshowFileStorageService = createSlideshowFileStorageService(dbHelper);

    // TASK-041: Instansiasi ImamRepository dan ImamScheduleRepository
    final imamScheduleDataSource = ImamScheduleLocalDataSource(dbHelper);
    _imamRepository = ImamRepositoryImpl(ImanLocalDataSource(dbHelper));
    _imamScheduleRepository = ImamScheduleRepositoryImpl(
      imamScheduleDataSource,
    );

    _wakeLockService =
        widget.bootstrapContext?.wakeLockService ??
        createScreenWakeLockService();
    _fullscreenService =
        widget.bootstrapContext?.fullscreenService ?? createFullscreenService();
    _ownsAudioUnlockController =
        widget.bootstrapContext?.audioUnlockController == null;
    _audioUnlockController =
        widget.bootstrapContext?.audioUnlockController ??
        createAudioUnlockController();

    // Use Cases — bergantung pada SettingsRepository
    final calculateUseCase = CalculatePrayerTimesUseCase(_settingsRepository);
    final evaluateUseCase = EvaluateDisplayStateUseCase();

    // Cubit instances — dibuat sekali di initState(), ditutup di dispose()
    _prayerTimeCubit = PrayerTimeCubit(calculateUseCase);
    final errorReporter =
        widget.bootstrapContext?.errorReporter ?? createErrorReportingService();
    final audioAlertService = AudioAlertServiceImpl(
      errorReporter: errorReporter,
      onAutoplayBlocked: _audioUnlockController.markBlockedByAutoplay,
    );
    _displayStateCubit = DisplayStateCubit(
      evaluateUseCase: evaluateUseCase,
      prayerTimeCubit: _prayerTimeCubit,
      settingsRepository: _settingsRepository,
      // TASK-059: Inject WisdomQuoteRepository ke DisplayStateCubit
      wisdomQuoteRepository: _wisdomQuoteRepository,
      // TASK-045: Inject SlideshowImageRepository ke DisplayStateCubit
      slideshowImageRepository: _slideshowImageRepository,
      audioAlertService: audioAlertService,
      // TASK-042: Inject ImamScheduleRepository ke DisplayStateCubit
      imamScheduleRepository: _imamScheduleRepository,
    );
    _settingsCubit = SettingsCubit(
      settingsRepository: _settingsRepository,
      prayerTimeCubit: _prayerTimeCubit,
      displayStateCubit: _displayStateCubit,
    );
  }

  @override
  void dispose() {
    unawaited(_settingsCubit.close());
    unawaited(_displayStateCubit.close());
    unawaited(_prayerTimeCubit.close());
    if (_ownsAudioUnlockController) {
      _audioUnlockController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // TASK-030: Wrap tree dengan WebViewportFrame (16:9), letakkan providers
    // di luar ScreenUtilInit agar resize / Fullscreen tidak membuat ulang Cubit.
    return WebViewportFrame(
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<SettingsRepository>.value(
            value: _settingsRepository,
          ),
          RepositoryProvider<CityRepository>.value(value: _cityRepository),
          RepositoryProvider<WisdomQuoteRepository>.value(
            value: _wisdomQuoteRepository,
          ),
          RepositoryProvider<SlideshowImageRepository>.value(
            value: _slideshowImageRepository,
          ),
          RepositoryProvider<SlideshowFileStorageService>.value(
            value: _slideshowFileStorageService,
          ),
          RepositoryProvider<ImamRepository>.value(value: _imamRepository),
          RepositoryProvider<ImamScheduleRepository>.value(
            value: _imamScheduleRepository,
          ),
          RepositoryProvider<ScreenWakeLockService>.value(
            value: _wakeLockService,
          ),
          RepositoryProvider<FullscreenService>.value(
            value: _fullscreenService,
          ),
          RepositoryProvider<AudioUnlockController>.value(
            value: _audioUnlockController,
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<PrayerTimeCubit>.value(value: _prayerTimeCubit),
            BlocProvider<DisplayStateCubit>.value(value: _displayStateCubit),
            BlocProvider<SettingsCubit>.value(value: _settingsCubit),
          ],
          child: ScreenUtilInit(
            // Design baseline: 1920×1080 (REQ-002)
            designSize: const Size(1920, 1080),
            // Adaptasi minimum text size otomatis
            minTextAdapt: true,
            // Tidak perlu split screen mode untuk TV
            splitScreenMode: false,
            builder: (context, child) {
              WebViewportFrame.syncScreenUtil(context);
              return MaterialApp(
                title: 'Miqotul Khoir TV',
                debugShowCheckedModeBanner: false,
                scrollBehavior: const AppScrollBehavior(),
                // TASK-031: Gunakan Islamic Glassmorphism dark theme
                theme: IslamicTheme.darkTheme(),
                builder: (context, child) => WebPortraitGuidanceOverlay(
                  child: child ?? const SizedBox.shrink(),
                ),
                // Route awal ke SplashPage untuk check first-run
                home: const SplashPage(),
              );
            },
          ),
        ),
      ),
    );
  }
}
