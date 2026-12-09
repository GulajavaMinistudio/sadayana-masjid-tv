import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:miqotul_khoir_tv/domain/entities/daily_prayer_times.dart';
import 'package:miqotul_khoir_tv/domain/entities/display_state.dart';
import 'package:miqotul_khoir_tv/domain/entities/prayer_time.dart';
import 'package:miqotul_khoir_tv/domain/entities/settings.dart';
import 'package:miqotul_khoir_tv/domain/entities/transition_config.dart';
import 'package:miqotul_khoir_tv/domain/entities/wisdom_quote.dart';
import 'package:miqotul_khoir_tv/domain/errors/web_storage_unavailable_exception.dart';
import 'package:miqotul_khoir_tv/domain/repositories/imam_schedule_repository.dart';
import 'package:miqotul_khoir_tv/domain/repositories/settings_repository.dart';
import 'package:miqotul_khoir_tv/domain/repositories/slideshow_image_repository.dart';
import 'package:miqotul_khoir_tv/domain/repositories/wisdom_quote_repository.dart';
import 'package:miqotul_khoir_tv/domain/services/audio_alert_service.dart';
import 'package:miqotul_khoir_tv/domain/usecases/evaluate_display_state_use_case.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/display_state/display_state.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/prayer_time/prayer_time.dart';

// Mocks
class MockEvaluateDisplayStateUseCase extends Mock
    implements EvaluateDisplayStateUseCase {}

class MockPrayerTimeCubit extends Mock implements PrayerTimeCubit {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockWisdomQuoteRepository extends Mock implements WisdomQuoteRepository {}

class MockSlideshowImageRepository extends Mock
    implements SlideshowImageRepository {}

class MockImamScheduleRepository extends Mock
    implements ImamScheduleRepository {}

class MockAudioAlertService extends Mock implements AudioAlertService {}

class MockDailyPrayerTimes extends Mock implements DailyPrayerTimes {}

class MockPrayerTime extends Mock implements PrayerTime {}

// Fakes
// Removed FakeDisplayState as DisplayState is sealed.

void main() {
  late EvaluateDisplayStateUseCase evaluateUseCase;
  late PrayerTimeCubit prayerTimeCubit;
  late SettingsRepository settingsRepository;
  late WisdomQuoteRepository wisdomQuoteRepository;
  late AudioAlertService audioAlertService;
  late SlideshowImageRepository slideshowImageRepository;
  late ImamScheduleRepository imamScheduleRepository;
  late DailyPrayerTimes dailyPrayerTimes;
  late StreamController<PrayerTimeState> prayerTimeStreamController;

  setUpAll(() {
    registerFallbackValue(StandbyState(currentTime: DateTime.now()));
    registerFallbackValue(
      TransitionConfig(
        preAdzanMinutes: 10,
        adzanDurationSeconds: 180,
        sholatDurationMinutes: 15, // Aligned with Settings default
        iqomahMinutes: {},
      ),
    );

    // Create valid dummy data for fallbacks
    final dummyTime = DateTime.now();
    final dummyPT = PrayerTime(
      name: 'Subuh',
      time: dummyTime,
      originalTime: dummyTime,
      ihtiyatMinutes: 0,
    );

    final dummyDPT = DailyPrayerTimes(
      date: dummyTime,
      hijriDate: '',
      subuh: dummyPT,
      syuruq: dummyPT,
      dhuha: dummyPT,
      dzuhur: dummyPT,
      ashar: dummyPT,
      maghrib: dummyPT,
      isya: dummyPT,
    );

    registerFallbackValue(
      DailyPrayerTimes(
        date: dummyTime,
        hijriDate: '',
        subuh: dummyPT,
        syuruq: dummyPT,
        dhuha: dummyPT,
        dzuhur: dummyPT,
        ashar: dummyPT,
        maghrib: dummyPT,
        isya: dummyPT,
      ),
    );

    registerFallbackValue(
      PrayerTimeLoaded(dailyPrayerTimes: dummyDPT, lastCalculatedAt: dummyTime),
    );
    registerFallbackValue(PrayerTimeInitial());
  });

  int evaluateCallCount = 0;

  setUp(() {
    evaluateCallCount = 0;
    evaluateUseCase = MockEvaluateDisplayStateUseCase();
    prayerTimeCubit = MockPrayerTimeCubit();
    settingsRepository = MockSettingsRepository();
    wisdomQuoteRepository = MockWisdomQuoteRepository();
    audioAlertService = MockAudioAlertService();
    slideshowImageRepository = MockSlideshowImageRepository();
    imamScheduleRepository = MockImamScheduleRepository();
    dailyPrayerTimes = MockDailyPrayerTimes();
    prayerTimeStreamController = StreamController<PrayerTimeState>();

    // Stub AudioAlertService — semua methods harus di-stub agar tidak crash saat close()
    when(() => audioAlertService.playAlert()).thenAnswer((_) async {});
    when(() => audioAlertService.stopAlert()).thenAnswer((_) async {});
    when(() => audioAlertService.dispose()).thenAnswer((_) async {});

    // Default Mocks
    when(
      () => slideshowImageRepository.getAll(),
    ).thenAnswer((_) async => const []);
    when(
      () => imamScheduleRepository.getScheduleForDay(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => wisdomQuoteRepository.getByIds(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => prayerTimeCubit.stream,
    ).thenAnswer((_) => prayerTimeStreamController.stream);
    when(() => prayerTimeCubit.state).thenReturn(PrayerTimeInitial());
    when(() => dailyPrayerTimes.hijriDate).thenReturn('');
    when(() => dailyPrayerTimes.date).thenReturn(DateTime.now());
    when(
      () => settingsRepository.getSettings(),
    ).thenAnswer((_) async => const Settings());

    // Default Evaluate Behavior with Counter
    when(
      () => evaluateUseCase.evaluate(
        now: any(named: 'now'),
        dailyPrayerTimes: any(named: 'dailyPrayerTimes'),
        config: any(named: 'config'),
        hijriDate: any(named: 'hijriDate'),
        activeQuotes: any(named: 'activeQuotes'),
        slideshowImages: any(named: 'slideshowImages'),
        todayImamSchedule: any(named: 'todayImamSchedule'),
      ),
    ).thenAnswer((invocation) {
      evaluateCallCount++;
      return StandbyState(currentTime: DateTime.now());
    });
  });

  tearDown(() {
    prayerTimeStreamController.close();
  });

  group('DisplayStateCubit', () {
    test('initial state is StandbyState', () {
      final cubit = DisplayStateCubit(
        evaluateUseCase: evaluateUseCase,
        prayerTimeCubit: prayerTimeCubit,
        settingsRepository: settingsRepository,
        wisdomQuoteRepository: wisdomQuoteRepository,
        slideshowImageRepository: slideshowImageRepository,
        imamScheduleRepository: imamScheduleRepository,
        audioAlertService: audioAlertService,
      );
      expect(cubit.state, isA<StandbyState>());
      cubit.close();
    });

    test('updates state when PrayerTimeCubit emits Loaded', () async {
      final cubit = DisplayStateCubit(
        evaluateUseCase: evaluateUseCase,
        prayerTimeCubit: prayerTimeCubit,
        settingsRepository: settingsRepository,
        wisdomQuoteRepository: wisdomQuoteRepository,
        slideshowImageRepository: slideshowImageRepository,
        imamScheduleRepository: imamScheduleRepository,
        audioAlertService: audioAlertService,
      );

      // Verify initialization
      await Future.delayed(const Duration(milliseconds: 50));
      verify(() => settingsRepository.getSettings()).called(1);

      // Emit PrayerTimeLoaded
      final newState = StandbyState(currentTime: DateTime.now());
      when(
        () => evaluateUseCase.evaluate(
          now: any(named: 'now'),
          dailyPrayerTimes: any(named: 'dailyPrayerTimes'),
          config: any(named: 'config'),
          hijriDate: any(named: 'hijriDate'),
          activeQuotes: any(named: 'activeQuotes'),
          slideshowImages: any(named: 'slideshowImages'),
          todayImamSchedule: any(named: 'todayImamSchedule'),
        ),
      ).thenReturn(newState);

      // Fix: Named arguments
      prayerTimeStreamController.add(
        PrayerTimeLoaded(
          dailyPrayerTimes: dailyPrayerTimes,
          lastCalculatedAt: DateTime.now(),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      expect(cubit.state, isA<StandbyState>());
      cubit.close();
    });

    test('tick timer triggers regular evaluation', () async {
      final cubit = DisplayStateCubit(
        evaluateUseCase: evaluateUseCase,
        prayerTimeCubit: prayerTimeCubit,
        settingsRepository: settingsRepository,
        wisdomQuoteRepository: wisdomQuoteRepository,
        slideshowImageRepository: slideshowImageRepository,
        imamScheduleRepository: imamScheduleRepository,
        audioAlertService: audioAlertService,
      );

      // Verify initialization
      await Future.delayed(const Duration(milliseconds: 50));

      // Pre-load prayer times
      prayerTimeStreamController.add(
        PrayerTimeLoaded(
          dailyPrayerTimes: dailyPrayerTimes,
          lastCalculatedAt: DateTime.now(),
        ),
      );

      // Allow listener to fire & initial tick
      await Future.delayed(const Duration(milliseconds: 50));

      // Initial call count check
      expect(
        evaluateCallCount,
        greaterThan(0),
        reason: 'Should evaluate immediately upon data load',
      );
      final initialCount = evaluateCallCount;

      // Advance 2 seconds (real time)
      await Future.delayed(const Duration(milliseconds: 2100));

      // Should be called roughly 2 more times
      expect(
        evaluateCallCount,
        greaterThan(initialCount + 1),
        reason: 'Should evaluate periodically',
      );

      cubit.close();
    });

    test('onAppPaused stops the timer', () async {
      final cubit = DisplayStateCubit(
        evaluateUseCase: evaluateUseCase,
        prayerTimeCubit: prayerTimeCubit,
        settingsRepository: settingsRepository,
        wisdomQuoteRepository: wisdomQuoteRepository,
        slideshowImageRepository: slideshowImageRepository,
        imamScheduleRepository: imamScheduleRepository,
        audioAlertService: audioAlertService,
      );

      await Future.delayed(const Duration(milliseconds: 50));

      // Load data
      prayerTimeStreamController.add(
        PrayerTimeLoaded(
          dailyPrayerTimes: dailyPrayerTimes,
          lastCalculatedAt: DateTime.now(),
        ),
      );
      await Future.delayed(const Duration(milliseconds: 50));

      // Pause
      cubit.onAppPaused();

      // Reset logic: capture current count
      final countBeforePause = evaluateCallCount;

      // Advance 2 seconds
      await Future.delayed(const Duration(milliseconds: 2000));

      // Should NOT increase count
      expect(
        evaluateCallCount,
        equals(countBeforePause),
        reason: 'Timer should be paused',
      );

      cubit.close();
    });

    test('onAppResumed restarts the timer and evaluates immediately', () async {
      final cubit = DisplayStateCubit(
        evaluateUseCase: evaluateUseCase,
        prayerTimeCubit: prayerTimeCubit,
        settingsRepository: settingsRepository,
        wisdomQuoteRepository: wisdomQuoteRepository,
        slideshowImageRepository: slideshowImageRepository,
        imamScheduleRepository: imamScheduleRepository,
        audioAlertService: audioAlertService,
      );

      await Future.delayed(const Duration(milliseconds: 50));

      prayerTimeStreamController.add(
        PrayerTimeLoaded(
          dailyPrayerTimes: dailyPrayerTimes,
          lastCalculatedAt: DateTime.now(),
        ),
      );
      await Future.delayed(const Duration(milliseconds: 50));

      cubit.onAppPaused();

      final countBeforeResume = evaluateCallCount;

      // Resume
      cubit.onAppResumed();

      // Should evaluate immediately
      expect(
        evaluateCallCount,
        greaterThan(countBeforeResume),
        reason: 'Should evaluate immediately on resume',
      );

      final countAfterResume = evaluateCallCount;

      // Advance 1.1 second -> should evaluate again
      await Future.delayed(const Duration(milliseconds: 1100));
      expect(
        evaluateCallCount,
        greaterThan(countAfterResume),
        reason: 'Timer should resume ticking',
      );

      cubit.close();
    });

    test('onSettingsChanged reloads config and re-evaluates', () async {
      final cubit = DisplayStateCubit(
        evaluateUseCase: evaluateUseCase,
        prayerTimeCubit: prayerTimeCubit,
        settingsRepository: settingsRepository,
        wisdomQuoteRepository: wisdomQuoteRepository,
        slideshowImageRepository: slideshowImageRepository,
        imamScheduleRepository: imamScheduleRepository,
        audioAlertService: audioAlertService,
      );

      // Verify initialization
      await Future.delayed(const Duration(milliseconds: 50));

      // Emit PrayerTimeLoaded so that _tick has data to work with
      prayerTimeStreamController.add(
        PrayerTimeLoaded(
          dailyPrayerTimes: dailyPrayerTimes,
          lastCalculatedAt: DateTime.now(),
        ),
      );
      await Future.delayed(const Duration(milliseconds: 50));

      final countBeforeChange = evaluateCallCount;
      expect(countBeforeChange, greaterThan(0));

      // Simulate Settings Change
      await cubit.onSettingsChanged();

      // Verify Config Reloaded & Tick Called
      verify(() => settingsRepository.getSettings()).called(2); // Init + Change

      // Check if evaluate was called AGAIN
      expect(
        evaluateCallCount,
        greaterThan(countBeforeChange),
        reason: 'Should evaluate again after settings change',
      );

      cubit.close();
    });

    test('loads wisdomQuoteRepository.getByIds saat init()', () async {
      // Verifikasi bahwa _loadConfig memanggil wisdomQuoteRepository.getByIds dengan
      // settings.wisdomSelectedIds (default = [] → getByIds([]) dipanggil)
      final cubit = DisplayStateCubit(
        evaluateUseCase: evaluateUseCase,
        prayerTimeCubit: prayerTimeCubit,
        settingsRepository: settingsRepository,
        wisdomQuoteRepository: wisdomQuoteRepository,
        slideshowImageRepository: slideshowImageRepository,
        imamScheduleRepository: imamScheduleRepository,
        audioAlertService: audioAlertService,
      );

      await Future.delayed(const Duration(milliseconds: 50));

      // Default settings.wisdomSelectedIds = [] → getByIds([]) harus dipanggil
      verify(() => wisdomQuoteRepository.getByIds(any())).called(1);

      cubit.close();
    });

    test(
      '_tick meneruskan activeQuotes ke evaluate saat WisdomQuoteRepository menyediakan data',
      () async {
        final wisdomQuote = const WisdomQuote(
          id: 'quran_001',
          type: 'quran',
          label: 'Ayat Al-Quran',
          translationText:
              'Karena sesungguhnya bersama kesulitan ada kemudahan.',
          reference: 'QS. Al-Insyirah [94]: 6',
        );

        // Stub settings dengan wisdomSelectedIds non-kosong
        const settingsWithWisdom = Settings(
          isWisdomEnabled: true,
          wisdomSelectedIds: ['quran_001'],
          wisdomIntervalMinutes: 15,
          wisdomDurationMinutes: 3,
          wisdomStartHour: 6,
          wisdomStartMinute: 0,
          wisdomEndHour: 21,
          wisdomEndMinute: 0,
        );

        when(
          () => settingsRepository.getSettings(),
        ).thenAnswer((_) async => settingsWithWisdom);
        when(
          () => wisdomQuoteRepository.getByIds(['quran_001']),
        ).thenAnswer((_) async => [wisdomQuote]);

        // evaluate tetap return StandbyState — kita hanya verifikasi argument passing
        int callsWithWisdom = 0;
        when(
          () => evaluateUseCase.evaluate(
            now: any(named: 'now'),
            dailyPrayerTimes: any(named: 'dailyPrayerTimes'),
            config: any(named: 'config'),
            hijriDate: any(named: 'hijriDate'),
            activeQuotes: any(named: 'activeQuotes'),
            slideshowImages: any(named: 'slideshowImages'),
            todayImamSchedule: any(named: 'todayImamSchedule'),
          ),
        ).thenAnswer((invocation) {
          final quotes =
              invocation.namedArguments[const Symbol('activeQuotes')]
                  as List<WisdomQuote>?;
          if (quotes != null && quotes.isNotEmpty) callsWithWisdom++;
          evaluateCallCount++;
          return StandbyState(currentTime: DateTime.now());
        });

        final cubit = DisplayStateCubit(
          evaluateUseCase: evaluateUseCase,
          prayerTimeCubit: prayerTimeCubit,
          settingsRepository: settingsRepository,
          wisdomQuoteRepository: wisdomQuoteRepository,
          slideshowImageRepository: slideshowImageRepository,
          imamScheduleRepository: imamScheduleRepository,
          audioAlertService: audioAlertService,
        );

        await Future.delayed(const Duration(milliseconds: 50));

        // Emit PrayerTimeLoaded agar _tick dipanggil
        prayerTimeStreamController.add(
          PrayerTimeLoaded(
            dailyPrayerTimes: dailyPrayerTimes,
            lastCalculatedAt: DateTime.now(),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 50));

        // Verify getByIds dipanggil dengan ids yang benar
        verify(() => wisdomQuoteRepository.getByIds(['quran_001'])).called(1);

        // evaluate seharusnya dipanggil dengan activeQuotes non-kosong
        expect(
          callsWithWisdom,
          greaterThan(0),
          reason: 'evaluate harus menerima activeQuotes yang berisi 1 item',
        );

        cubit.close();
      },
    );
  });

  group('Alarm Alert', () {
    late PrayerTime tPrayerTime;

    setUp(() {
      tPrayerTime = PrayerTime(
        name: 'Subuh',
        time: DateTime.now(),
        originalTime: DateTime.now(),
        ihtiyatMinutes: 0,
      );
    });

    test(
      'playAlert() dipanggil saat PreAdzanState remaining <= threshold dan toggle ON',
      () async {
        const alertSettings = Settings(
          isPreAdzanAlertEnabled: true,
          preAdzanAlertSeconds: 10,
        );
        when(
          () => settingsRepository.getSettings(),
        ).thenAnswer((_) async => alertSettings);
        when(
          () => evaluateUseCase.evaluate(
            now: any(named: 'now'),
            dailyPrayerTimes: any(named: 'dailyPrayerTimes'),
            config: any(named: 'config'),
            hijriDate: any(named: 'hijriDate'),
            activeQuotes: any(named: 'activeQuotes'),
            slideshowImages: any(named: 'slideshowImages'),
            todayImamSchedule: any(named: 'todayImamSchedule'),
          ),
        ).thenReturn(
          PreAdzanState(
            upcomingPrayer: tPrayerTime,
            remainingDuration: const Duration(seconds: 8), // 8 <= 10
            totalPreAdzanMinutes: 10,
            dailyPrayerTimes: dailyPrayerTimes,
          ),
        );

        final cubit = DisplayStateCubit(
          evaluateUseCase: evaluateUseCase,
          prayerTimeCubit: prayerTimeCubit,
          settingsRepository: settingsRepository,
          wisdomQuoteRepository: wisdomQuoteRepository,
          slideshowImageRepository: slideshowImageRepository,
          imamScheduleRepository: imamScheduleRepository,
          audioAlertService: audioAlertService,
        );

        await Future.delayed(const Duration(milliseconds: 50));
        prayerTimeStreamController.add(
          PrayerTimeLoaded(
            dailyPrayerTimes: dailyPrayerTimes,
            lastCalculatedAt: DateTime.now(),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 50));

        verify(() => audioAlertService.playAlert()).called(1);
        cubit.close();
      },
    );

    test(
      'playAlert() tidak dipanggil saat isPreAdzanAlertEnabled = false (toggle OFF)',
      () async {
        // Default Settings: isPreAdzanAlertEnabled = false
        when(
          () => evaluateUseCase.evaluate(
            now: any(named: 'now'),
            dailyPrayerTimes: any(named: 'dailyPrayerTimes'),
            config: any(named: 'config'),
            hijriDate: any(named: 'hijriDate'),
            activeQuotes: any(named: 'activeQuotes'),
            slideshowImages: any(named: 'slideshowImages'),
            todayImamSchedule: any(named: 'todayImamSchedule'),
          ),
        ).thenReturn(
          PreAdzanState(
            upcomingPrayer: tPrayerTime,
            remainingDuration: const Duration(seconds: 5),
            totalPreAdzanMinutes: 10,
            dailyPrayerTimes: dailyPrayerTimes,
          ),
        );

        final cubit = DisplayStateCubit(
          evaluateUseCase: evaluateUseCase,
          prayerTimeCubit: prayerTimeCubit,
          settingsRepository: settingsRepository,
          wisdomQuoteRepository: wisdomQuoteRepository,
          slideshowImageRepository: slideshowImageRepository,
          imamScheduleRepository: imamScheduleRepository,
          audioAlertService: audioAlertService,
        );

        await Future.delayed(const Duration(milliseconds: 50));
        prayerTimeStreamController.add(
          PrayerTimeLoaded(
            dailyPrayerTimes: dailyPrayerTimes,
            lastCalculatedAt: DateTime.now(),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 50));

        verifyNever(() => audioAlertService.playAlert());
        cubit.close();
      },
    );

    test(
      'playAlert() hanya dipanggil sekali meski tick berulang (fired flag guard)',
      () async {
        const alertSettings = Settings(
          isPreAdzanAlertEnabled: true,
          preAdzanAlertSeconds: 10,
        );
        when(
          () => settingsRepository.getSettings(),
        ).thenAnswer((_) async => alertSettings);
        when(
          () => evaluateUseCase.evaluate(
            now: any(named: 'now'),
            dailyPrayerTimes: any(named: 'dailyPrayerTimes'),
            config: any(named: 'config'),
            hijriDate: any(named: 'hijriDate'),
            activeQuotes: any(named: 'activeQuotes'),
            slideshowImages: any(named: 'slideshowImages'),
            todayImamSchedule: any(named: 'todayImamSchedule'),
          ),
        ).thenReturn(
          PreAdzanState(
            upcomingPrayer: tPrayerTime,
            remainingDuration: const Duration(seconds: 8),
            totalPreAdzanMinutes: 10,
            dailyPrayerTimes: dailyPrayerTimes,
          ),
        );

        final cubit = DisplayStateCubit(
          evaluateUseCase: evaluateUseCase,
          prayerTimeCubit: prayerTimeCubit,
          settingsRepository: settingsRepository,
          wisdomQuoteRepository: wisdomQuoteRepository,
          slideshowImageRepository: slideshowImageRepository,
          imamScheduleRepository: imamScheduleRepository,
          audioAlertService: audioAlertService,
        );

        await Future.delayed(const Duration(milliseconds: 50));
        prayerTimeStreamController.add(
          PrayerTimeLoaded(
            dailyPrayerTimes: dailyPrayerTimes,
            lastCalculatedAt: DateTime.now(),
          ),
        );
        // Tunggu 2+ detik agar timer periodic fire beberapa kali
        await Future.delayed(const Duration(milliseconds: 2100));

        // Meski ada banyak ticks, playAlert hanya boleh dipanggil 1 kali
        verify(() => audioAlertService.playAlert()).called(1);
        cubit.close();
      },
    );

    test(
      'stopAlert() dan flag reset saat transisi PreAdzanState → AdzanState',
      () async {
        const alertSettings = Settings(
          isPreAdzanAlertEnabled: true,
          preAdzanAlertSeconds: 10,
        );
        when(
          () => settingsRepository.getSettings(),
        ).thenAnswer((_) async => alertSettings);

        var tickCount = 0;
        when(
          () => evaluateUseCase.evaluate(
            now: any(named: 'now'),
            dailyPrayerTimes: any(named: 'dailyPrayerTimes'),
            config: any(named: 'config'),
            hijriDate: any(named: 'hijriDate'),
            activeQuotes: any(named: 'activeQuotes'),
            slideshowImages: any(named: 'slideshowImages'),
            todayImamSchedule: any(named: 'todayImamSchedule'),
          ),
        ).thenAnswer((_) {
          tickCount++;
          if (tickCount == 1) {
            return PreAdzanState(
              upcomingPrayer: tPrayerTime,
              remainingDuration: const Duration(seconds: 8),
              totalPreAdzanMinutes: 10,
              dailyPrayerTimes: dailyPrayerTimes,
            );
          }
          return AdzanState(
            currentPrayer: tPrayerTime,
            remainingDuration: const Duration(seconds: 180),
            totalAdzanSeconds: 180,
            dailyPrayerTimes: dailyPrayerTimes,
          );
        });

        final cubit = DisplayStateCubit(
          evaluateUseCase: evaluateUseCase,
          prayerTimeCubit: prayerTimeCubit,
          settingsRepository: settingsRepository,
          wisdomQuoteRepository: wisdomQuoteRepository,
          slideshowImageRepository: slideshowImageRepository,
          imamScheduleRepository: imamScheduleRepository,
          audioAlertService: audioAlertService,
        );

        await Future.delayed(const Duration(milliseconds: 50));
        cubit.onAppPaused(); // Hentikan timer agar tick hanya dari stream

        // Tick 1: PreAdzanState → playAlert() dipanggil
        prayerTimeStreamController.add(
          PrayerTimeLoaded(
            dailyPrayerTimes: dailyPrayerTimes,
            lastCalculatedAt: DateTime.now(),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 50));

        // Tick 2: AdzanState → _checkAlertStop() → stopAlert() dan flag reset
        prayerTimeStreamController.add(
          PrayerTimeLoaded(
            dailyPrayerTimes: dailyPrayerTimes,
            lastCalculatedAt: DateTime.now(),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 50));

        verify(() => audioAlertService.stopAlert()).called(1);
        cubit.close();
      },
    );

    test(
      'playAlert() dipanggil saat IqomahState remaining <= threshold dan toggle ON',
      () async {
        const alertSettings = Settings(
          isPreIqomahAlertEnabled: true,
          preIqomahAlertSeconds: 10,
        );
        when(
          () => settingsRepository.getSettings(),
        ).thenAnswer((_) async => alertSettings);
        when(
          () => evaluateUseCase.evaluate(
            now: any(named: 'now'),
            dailyPrayerTimes: any(named: 'dailyPrayerTimes'),
            config: any(named: 'config'),
            hijriDate: any(named: 'hijriDate'),
            activeQuotes: any(named: 'activeQuotes'),
            slideshowImages: any(named: 'slideshowImages'),
            todayImamSchedule: any(named: 'todayImamSchedule'),
          ),
        ).thenReturn(
          IqomahState(
            currentPrayer: tPrayerTime,
            remainingDuration: const Duration(seconds: 7), // 7 <= 10
            totalIqomahMinutes: 10,
            dailyPrayerTimes: dailyPrayerTimes,
          ),
        );

        final cubit = DisplayStateCubit(
          evaluateUseCase: evaluateUseCase,
          prayerTimeCubit: prayerTimeCubit,
          settingsRepository: settingsRepository,
          wisdomQuoteRepository: wisdomQuoteRepository,
          slideshowImageRepository: slideshowImageRepository,
          imamScheduleRepository: imamScheduleRepository,
          audioAlertService: audioAlertService,
        );

        await Future.delayed(const Duration(milliseconds: 50));
        prayerTimeStreamController.add(
          PrayerTimeLoaded(
            dailyPrayerTimes: dailyPrayerTimes,
            lastCalculatedAt: DateTime.now(),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 50));

        verify(() => audioAlertService.playAlert()).called(1);
        cubit.close();
      },
    );

    test('dispose() dipanggil pada AudioAlertService saat cubit di-close', () {
      final cubit = DisplayStateCubit(
        evaluateUseCase: evaluateUseCase,
        prayerTimeCubit: prayerTimeCubit,
        settingsRepository: settingsRepository,
        wisdomQuoteRepository: wisdomQuoteRepository,
        slideshowImageRepository: slideshowImageRepository,
        imamScheduleRepository: imamScheduleRepository,
        audioAlertService: audioAlertService,
      );

      cubit.close();

      verify(() => audioAlertService.dispose()).called(1);
    });

    test(
      'init() absorbs WebStorageUnavailableException cleanly and keeps subscription alive for retry',
      () async {
        var calls = 0;
        when(() => settingsRepository.getSettings()).thenAnswer((_) async {
          calls++;
          if (calls == 1) {
            throw const WebStorageUnavailableException('IndexedDB blocked');
          }
          return const Settings();
        });
        when(
          () => evaluateUseCase.evaluate(
            now: any(named: 'now'),
            dailyPrayerTimes: any(named: 'dailyPrayerTimes'),
            config: any(named: 'config'),
            hijriDate: any(named: 'hijriDate'),
            activeQuotes: any(named: 'activeQuotes'),
            slideshowImages: any(named: 'slideshowImages'),
            todayImamSchedule: any(named: 'todayImamSchedule'),
          ),
        ).thenReturn(StandbyState(currentTime: DateTime(2026, 12, 8)));

        final cubit = DisplayStateCubit(
          evaluateUseCase: evaluateUseCase,
          prayerTimeCubit: prayerTimeCubit,
          settingsRepository: settingsRepository,
          wisdomQuoteRepository: wisdomQuoteRepository,
          slideshowImageRepository: slideshowImageRepository,
          imamScheduleRepository: imamScheduleRepository,
          audioAlertService: audioAlertService,
        );

        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(cubit.isClosed, isFalse);

        // Simulated recovery after user clicks retry in SplashPage
        await cubit.onSettingsChanged();
        prayerTimeStreamController.add(
          PrayerTimeLoaded(
            dailyPrayerTimes: dailyPrayerTimes,
            lastCalculatedAt: DateTime.now(),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));

        verify(() => settingsRepository.getSettings()).called(2);
        await cubit.close();
      },
    );
  });
}
