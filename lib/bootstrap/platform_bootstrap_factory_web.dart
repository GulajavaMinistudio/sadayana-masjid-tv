import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:sqflite/sqflite.dart' show databaseFactory;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'package:miqotul_khoir_tv/core/platform/audio_unlock_controller.dart';
import 'package:miqotul_khoir_tv/core/platform/fullscreen_service.dart';
import 'package:miqotul_khoir_tv/core/platform/screen_wake_lock_service.dart';
import 'package:miqotul_khoir_tv/data/datasources/database_helper.dart';
import 'package:miqotul_khoir_tv/data/services/error_reporting_service_factory.dart';
import 'package:miqotul_khoir_tv/domain/errors/web_storage_unavailable_exception.dart';
import 'package:miqotul_khoir_tv/domain/services/error_reporting_service.dart';
import 'package:miqotul_khoir_tv/firebase_options.dart';

import 'platform_bootstrap_contract.dart';

/// Web PWA bootstrap implementation (IndexedDB SQLite + deferred Firebase Web).
class PlatformBootstrapWeb implements PlatformBootstrap {
  final ErrorReportingService Function() _errorReporterFactory;
  final void Function() _configureDatabaseFactoryFn;
  final Future<void> Function() _warmUpDatabaseFn;
  final Future<void> Function() _initFirebaseWebFn;
  final Future<void> Function(String platform) _logAppOpenFn;
  final Duration _telemetryTimeout;

  PlatformBootstrapWeb({
    @visibleForTesting ErrorReportingService Function()? errorReporterFactory,
    @visibleForTesting void Function()? configureDatabaseFactoryFn,
    @visibleForTesting Future<void> Function()? warmUpDatabaseFn,
    @visibleForTesting Future<void> Function()? initFirebaseWebFn,
    @visibleForTesting Future<void> Function(String platform)? logAppOpenFn,
    @visibleForTesting Duration telemetryTimeout = kWebTelemetryTimeout,
  }) : _errorReporterFactory =
           errorReporterFactory ?? createErrorReportingService,
       _configureDatabaseFactoryFn =
           configureDatabaseFactoryFn ?? _defaultConfigureDatabaseFactory,
       _warmUpDatabaseFn =
           warmUpDatabaseFn ?? (() => DatabaseHelper().database),
       _initFirebaseWebFn = initFirebaseWebFn ?? _defaultInitFirebaseWeb,
       _logAppOpenFn = logAppOpenFn ?? _defaultLogAppOpen,
       _telemetryTimeout = telemetryTimeout;

  static void _defaultConfigureDatabaseFactory() {
    databaseFactory = databaseFactoryFfiWeb;
  }

  static Future<void> _defaultInitFirebaseWeb() {
    return Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  static Future<void> _defaultLogAppOpen(String platform) {
    return FirebaseAnalytics.instance.logAppOpen(
      parameters: {'platform': platform},
    );
  }

  @override
  Future<PlatformBootstrapContext> initialize() async {
    final errorReporter = _errorReporterFactory();
    _configureDatabaseFactoryFn();

    // Warm up SQLite IndexedDB without aborting app startup if browser storage
    // is blocked — SplashPage will catch WebStorageUnavailableException and
    // render the Indonesian recovery UI.
    try {
      await _warmUpDatabaseFn();
    } on WebStorageUnavailableException catch (e, stackTrace) {
      unawaited(
        errorReporter.recordError(
          e,
          stackTrace,
          reason: 'Web bootstrap database warm-up blocked',
          fatal: false,
        ),
      );
    }

    return PlatformBootstrapContext(
      platformName: 'web',
      isWeb: true,
      errorReporter: errorReporter,
      wakeLockService: createScreenWakeLockService(),
      fullscreenService: createFullscreenService(),
      audioUnlockController: createAudioUnlockController(),
    );
  }

  @override
  Future<void> startTelemetry(PlatformBootstrapContext context) async {
    try {
      await _initFirebaseWebFn().timeout(_telemetryTimeout);
      await _logAppOpenFn(context.platformName).timeout(_telemetryTimeout);
    } catch (e, stackTrace) {
      await context.errorReporter.recordError(
        e,
        stackTrace,
        reason: 'Web analytics telemetry failed or timed out',
        fatal: false,
      );
    }
  }
}

/// Creates the Web [PlatformBootstrap] instance.
PlatformBootstrap createPlatformBootstrap() => PlatformBootstrapWeb();
