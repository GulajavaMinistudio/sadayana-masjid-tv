import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:miqotul_khoir_tv/data/services/audio_alert_service_impl.dart';
import 'package:miqotul_khoir_tv/data/services/error_reporting_service_factory_io.dart';
import 'package:miqotul_khoir_tv/data/services/error_reporting_service_factory_web.dart';
import 'package:miqotul_khoir_tv/domain/services/error_reporting_service.dart';

class MockErrorReportingService extends Mock implements ErrorReportingService {}

class MockFirebaseCrashlytics extends Mock implements FirebaseCrashlytics {}

class MockAudioPlayer extends Mock implements AudioPlayer {}

void main() {
  setUpAll(() {
    registerFallbackValue(StackTrace.empty);
    registerFallbackValue(
      AssetSource('sound/alarm_before_adhan_and_iqamah.mp3'),
    );
  });

  group('ErrorReportingService adapters', () {
    test('ConsoleErrorReporter logs structured non-PII line', () async {
      final logged = <String>[];
      final reporter = ConsoleErrorReporter(logged.add);

      await reporter.setCustomKey('pin_hash', 'secret');
      await reporter.recordError(
        StateError('boom'),
        StackTrace.current,
        reason: 'audio failed',
        fatal: false,
      );

      expect(logged, hasLength(1));
      expect(
        logged.single,
        equals(
          '[MKT-Web][Error] reason=audio failed type=StateError fatal=false',
        ),
      );
    });

    test('ConsoleErrorReporter never throws if logger fails', () async {
      final reporter = ConsoleErrorReporter((_) => throw Exception('log fail'));

      await expectLater(
        reporter.recordError(Exception('err'), StackTrace.empty),
        completes,
      );
    });

    test('CrashlyticsErrorReporter delegates to FirebaseCrashlytics', () async {
      final crashlytics = MockFirebaseCrashlytics();
      when(
        () => crashlytics.setCustomKey(any(), any()),
      ).thenAnswer((_) async {});
      when(
        () => crashlytics.recordError(
          any(),
          any(),
          reason: any(named: 'reason'),
          fatal: any(named: 'fatal'),
        ),
      ).thenAnswer((_) async {});

      final reporter = CrashlyticsErrorReporter(crashlytics);
      final stack = StackTrace.current;
      await reporter.setCustomKey('k', 'v');
      await reporter.recordError(
        Exception('native'),
        stack,
        reason: 'r',
        fatal: true,
      );

      verify(() => crashlytics.setCustomKey('k', 'v')).called(1);
      verify(
        () => crashlytics.recordError(any(), stack, reason: 'r', fatal: true),
      ).called(1);
    });
  });

  group('AudioAlertServiceImpl', () {
    late MockErrorReportingService errorReporter;
    late StreamController<AudioEvent> eventController;
    late MockAudioPlayer player;

    setUp(() {
      errorReporter = MockErrorReportingService();
      when(
        () => errorReporter.setCustomKey(any(), any()),
      ).thenAnswer((_) async {});
      when(
        () => errorReporter.recordError(
          any(),
          any(),
          reason: any(named: 'reason'),
          fatal: any(named: 'fatal'),
        ),
      ).thenAnswer((_) async {});

      eventController = StreamController<AudioEvent>.broadcast();
      player = MockAudioPlayer();
      when(() => player.eventStream).thenAnswer((_) => eventController.stream);
      when(() => player.stop()).thenAnswer((_) async {});
      when(() => player.dispose()).thenAnswer((_) async {});
    });

    tearDown(() async {
      await eventController.close();
    });

    test('delegates playAlert error to ErrorReportingService', () async {
      when(() => player.play(any())).thenThrow(StateError('device busy'));

      var autoplayCalled = false;
      final service = AudioAlertServiceImpl(
        errorReporter: errorReporter,
        onAutoplayBlocked: () => autoplayCalled = true,
        playerFactory: () => player,
      );

      await service.playAlert();
      await service.dispose();

      expect(autoplayCalled, isFalse);
      verify(
        () =>
            errorReporter.setCustomKey('audio_alert_error_type', 'StateError'),
      ).called(1);
      verify(
        () => errorReporter.recordError(
          any(that: isA<StateError>()),
          any(),
          reason: any(named: 'reason'),
          fatal: false,
        ),
      ).called(1);
    });

    test(
      'invokes onAutoplayBlocked on NotAllowedError without retrying',
      () async {
        when(() => player.play(any())).thenThrow(
          Exception(
            'NotAllowedError: play() failed because the user didn\'t interact with the document first.',
          ),
        );

        var autoplayBlockedCount = 0;
        final service = AudioAlertServiceImpl(
          errorReporter: errorReporter,
          onAutoplayBlocked: () => autoplayBlockedCount++,
          playerFactory: () => player,
        );

        await service.playAlert();
        await service.dispose();

        expect(autoplayBlockedCount, equals(1));
        verify(() => player.play(any())).called(1);
        verify(
          () => errorReporter.recordError(
            any(),
            any(),
            reason: any(named: 'reason'),
            fatal: false,
          ),
        ).called(1);
      },
    );

    test('forwards async eventStream errors to ErrorReportingService', () async {
      final service = AudioAlertServiceImpl(
        errorReporter: errorReporter,
        playerFactory: () => player,
      );

      eventController.addError(Exception('MEDIA_ERROR_SYSTEM'));
      await Future<void>.delayed(Duration.zero);
      await service.dispose();

      verify(
        () => errorReporter.recordError(
          any(),
          any(),
          reason:
              'AudioAlertService: stream error dari AudioPlayer (MEDIA_ERROR_SYSTEM)',
          fatal: false,
        ),
      ).called(1);
    });

    test('retries once on TimeoutException preparation error', () async {
      var attempts = 0;
      when(() => player.play(any())).thenAnswer((_) async {
        attempts++;
        if (attempts == 1) {
          throw TimeoutException('TimeoutException after 0:00:30.000000');
        }
      });

      final service = AudioAlertServiceImpl(
        errorReporter: errorReporter,
        playerFactory: () => player,
      );

      await service.playAlert();
      await service.dispose();

      expect(attempts, equals(2));
      verify(
        () => errorReporter.recordError(
          any(that: isA<TimeoutException>()),
          any(),
          reason: any(named: 'reason'),
          fatal: false,
        ),
      ).called(1);
    });

    test(
      'Web playAlert times out when AudioContext resume stalls pre-gesture and keeps queue alive',
      () async {
        final hangingPlay = Completer<void>();
        when(() => player.play(any())).thenAnswer((_) => hangingPlay.future);

        var blockedCount = 0;
        final service = AudioAlertServiceImpl(
          errorReporter: errorReporter,
          onAutoplayBlocked: () => blockedCount++,
          playerFactory: () => player,
          isWebOverride: true,
          webPlayTimeout: const Duration(milliseconds: 30),
        );

        await service.playAlert();
        await service.stopAlert();
        await service.dispose();

        expect(blockedCount, equals(1));
        verify(
          () => errorReporter.recordError(
            any(that: isA<TimeoutException>()),
            any(),
            reason:
                'AudioAlertService: playAlert diblokir kebijakan autoplay browser',
            fatal: false,
          ),
        ).called(1);
      },
    );
  });
}
