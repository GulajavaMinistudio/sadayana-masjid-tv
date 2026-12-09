import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:miqotul_khoir_tv/bootstrap/platform_bootstrap.dart';
import 'package:miqotul_khoir_tv/bootstrap/platform_bootstrap_factory_io.dart'
    show PlatformBootstrapIo;
import 'package:miqotul_khoir_tv/bootstrap/platform_bootstrap_factory_web.dart'
    show PlatformBootstrapWeb;
import 'package:miqotul_khoir_tv/core/platform/audio_unlock_controller.dart';
import 'package:miqotul_khoir_tv/core/platform/fullscreen_service.dart';
import 'package:miqotul_khoir_tv/core/platform/screen_wake_lock_service.dart';
import 'package:miqotul_khoir_tv/domain/errors/web_storage_unavailable_exception.dart';
import 'package:miqotul_khoir_tv/domain/services/error_reporting_service.dart';

class MockErrorReportingService extends Mock implements ErrorReportingService {}

PlatformBootstrapContext _buildContext(
  ErrorReportingService reporter, {
  String platformName = 'web',
  bool isWeb = true,
}) {
  return PlatformBootstrapContext(
    platformName: platformName,
    isWeb: isWeb,
    errorReporter: reporter,
    wakeLockService: createScreenWakeLockService(),
    fullscreenService: createFullscreenService(),
    audioUnlockController: createAudioUnlockController(),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(StackTrace.empty);
  });

  group('PlatformBootstrap conditional barrel', () {
    test(
      'createPlatformBootstrap resolves to PlatformBootstrapIo on IO/VM',
      () {
        expect(createPlatformBootstrap(), isA<PlatformBootstrapIo>());
      },
    );
  });

  group('PlatformBootstrapIo', () {
    test(
      'initialize wires database, landscape lock, firebase, and hooks',
      () async {
        final reporter = MockErrorReportingService();
        var dbOpened = false;
        var landscapeLocked = false;
        var firebaseInit = false;
        var hooksInstalled = false;

        final bootstrap = PlatformBootstrapIo(
          errorReporterFactory: () => reporter,
          openDatabaseFn: () async => dbOpened = true,
          lockLandscapeFn: () async => landscapeLocked = true,
          initFirebaseFn: () async => firebaseInit = true,
          installErrorHooksFn: (_) => hooksInstalled = true,
          logAppOpenFn: (_) async {},
        );

        final ctx = await bootstrap.initialize();

        expect(dbOpened, isTrue);
        expect(landscapeLocked, isTrue);
        expect(firebaseInit, isTrue);
        expect(hooksInstalled, isTrue);
        expect(ctx.isWeb, isFalse);
        expect(ctx.errorReporter, same(reporter));
        expect(ctx.platformName, isNotEmpty);
        expect(ctx.wakeLockService, isA<ScreenWakeLockService>());
        expect(ctx.fullscreenService, isA<FullscreenService>());
        expect(
          ctx.audioUnlockController.status.value,
          equals(WebAudioUnlockStatus.notRequired),
        );
        ctx.audioUnlockController.dispose();
      },
    );

    test(
      'startTelemetry swallows analytics failure and reports via errorReporter',
      () async {
        final reporter = MockErrorReportingService();
        when(
          () => reporter.recordError(
            any(),
            any(),
            reason: any(named: 'reason'),
            fatal: any(named: 'fatal'),
          ),
        ).thenAnswer((_) async {});

        final bootstrap = PlatformBootstrapIo(
          logAppOpenFn: (_) async => throw Exception('offline'),
        );
        final ctx = _buildContext(
          reporter,
          platformName: 'android',
          isWeb: false,
        );

        await expectLater(bootstrap.startTelemetry(ctx), completes);
        verify(
          () => reporter.recordError(
            any(),
            any(),
            reason: 'IO analytics logAppOpen failed',
            fatal: false,
          ),
        ).called(1);
      },
    );
  });

  group('PlatformBootstrapWeb', () {
    test(
      'initialize configures databaseFactory offline without calling Firebase',
      () async {
        final reporter = MockErrorReportingService();
        var dbFactoryConfigured = false;
        var dbWarmedUp = false;
        var firebaseCalled = false;

        final bootstrap = PlatformBootstrapWeb(
          errorReporterFactory: () => reporter,
          configureDatabaseFactoryFn: () => dbFactoryConfigured = true,
          warmUpDatabaseFn: () async => dbWarmedUp = true,
          initFirebaseWebFn: () async => firebaseCalled = true,
        );

        final ctx = await bootstrap.initialize();

        expect(dbFactoryConfigured, isTrue);
        expect(dbWarmedUp, isTrue);
        expect(firebaseCalled, isFalse);
        expect(ctx.isWeb, isTrue);
        expect(ctx.platformName, equals('web'));
        expect(ctx.errorReporter, same(reporter));
      },
    );

    test(
      'initialize absorbs WebStorageUnavailableException so SplashPage can show recovery UI',
      () async {
        final reporter = MockErrorReportingService();
        when(
          () => reporter.recordError(
            any(),
            any(),
            reason: any(named: 'reason'),
            fatal: any(named: 'fatal'),
          ),
        ).thenAnswer((_) async {});

        final bootstrap = PlatformBootstrapWeb(
          errorReporterFactory: () => reporter,
          configureDatabaseFactoryFn: () {},
          warmUpDatabaseFn: () async =>
              throw const WebStorageUnavailableException('IndexedDB blocked'),
        );

        final ctx = await bootstrap.initialize();
        expect(ctx.isWeb, isTrue);
        verify(
          () => reporter.recordError(
            any(that: isA<WebStorageUnavailableException>()),
            any(),
            reason: 'Web bootstrap database warm-up blocked',
            fatal: false,
          ),
        ).called(1);
      },
    );

    test(
      'startTelemetry logs app_open with platform web when online',
      () async {
        final reporter = MockErrorReportingService();
        String? loggedPlatform;

        final bootstrap = PlatformBootstrapWeb(
          initFirebaseWebFn: () async {},
          logAppOpenFn: (platform) async => loggedPlatform = platform,
        );
        final ctx = _buildContext(reporter);

        await bootstrap.startTelemetry(ctx);

        expect(loggedPlatform, equals('web'));
        verifyNever(
          () => reporter.recordError(
            any(),
            any(),
            reason: any(named: 'reason'),
            fatal: any(named: 'fatal'),
          ),
        );
      },
    );

    test(
      'startTelemetry times out within telemetryTimeout and swallows errors offline',
      () async {
        final reporter = MockErrorReportingService();
        when(
          () => reporter.recordError(
            any(),
            any(),
            reason: any(named: 'reason'),
            fatal: any(named: 'fatal'),
          ),
        ).thenAnswer((_) async {});

        final completer = Completer<void>();
        final bootstrap = PlatformBootstrapWeb(
          telemetryTimeout: const Duration(milliseconds: 25),
          initFirebaseWebFn: () => completer.future,
          logAppOpenFn: (_) async {},
        );
        final ctx = _buildContext(reporter);

        await expectLater(bootstrap.startTelemetry(ctx), completes);
        verify(
          () => reporter.recordError(
            any(that: isA<TimeoutException>()),
            any(),
            reason: 'Web analytics telemetry failed or timed out',
            fatal: false,
          ),
        ).called(1);
      },
    );

    test(
      'startTelemetry catches UnsupportedError when Firebase Web is not configured yet',
      () async {
        final reporter = MockErrorReportingService();
        when(
          () => reporter.recordError(
            any(),
            any(),
            reason: any(named: 'reason'),
            fatal: any(named: 'fatal'),
          ),
        ).thenAnswer((_) async {});

        final bootstrap = PlatformBootstrapWeb(
          initFirebaseWebFn: () async =>
              throw UnsupportedError('Not configured'),
        );
        final ctx = _buildContext(reporter);

        await expectLater(bootstrap.startTelemetry(ctx), completes);
        verify(
          () => reporter.recordError(
            any(that: isA<UnsupportedError>()),
            any(),
            reason: 'Web analytics telemetry failed or timed out',
            fatal: false,
          ),
        ).called(1);
      },
    );
  });
}
