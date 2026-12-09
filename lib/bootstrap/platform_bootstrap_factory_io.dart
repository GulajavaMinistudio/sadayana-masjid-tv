import 'dart:io';
import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show FlutterError, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:miqotul_khoir_tv/core/platform/audio_unlock_controller.dart';
import 'package:miqotul_khoir_tv/core/platform/fullscreen_service.dart';
import 'package:miqotul_khoir_tv/core/platform/screen_wake_lock_service.dart';
import 'package:miqotul_khoir_tv/data/datasources/database_helper.dart';
import 'package:miqotul_khoir_tv/data/services/error_reporting_service_factory.dart';
import 'package:miqotul_khoir_tv/domain/services/error_reporting_service.dart';
import 'package:miqotul_khoir_tv/firebase_options.dart';

import 'platform_bootstrap_contract.dart';

/// IO (Android TV / Desktop) bootstrap implementation.
class PlatformBootstrapIo implements PlatformBootstrap {
  final ErrorReportingService Function() _errorReporterFactory;
  final Future<void> Function() _openDatabaseFn;
  final Future<void> Function() _lockLandscapeFn;
  final Future<void> Function() _initFirebaseFn;
  final void Function(ErrorReportingService reporter) _installErrorHooksFn;
  final Future<void> Function(String platform) _logAppOpenFn;

  PlatformBootstrapIo({
    @visibleForTesting ErrorReportingService Function()? errorReporterFactory,
    @visibleForTesting Future<void> Function()? openDatabaseFn,
    @visibleForTesting Future<void> Function()? lockLandscapeFn,
    @visibleForTesting Future<void> Function()? initFirebaseFn,
    @visibleForTesting
    void Function(ErrorReportingService reporter)? installErrorHooksFn,
    @visibleForTesting Future<void> Function(String platform)? logAppOpenFn,
  }) : _errorReporterFactory =
           errorReporterFactory ?? createErrorReportingService,
       _openDatabaseFn = openDatabaseFn ?? (() => DatabaseHelper().database),
       _lockLandscapeFn = lockLandscapeFn ?? _defaultLockLandscape,
       _initFirebaseFn = initFirebaseFn ?? _defaultInitFirebase,
       _installErrorHooksFn = installErrorHooksFn ?? _defaultInstallErrorHooks,
       _logAppOpenFn = logAppOpenFn ?? _defaultLogAppOpen;

  static Future<void> _defaultLockLandscape() {
    return SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  static Future<void> _defaultInitFirebase() {
    return Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  static void _defaultInstallErrorHooks(ErrorReportingService reporter) {
    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      reporter.recordError(error, stack, fatal: true);
      return true;
    };
  }

  static Future<void> _defaultLogAppOpen(String platform) {
    return FirebaseAnalytics.instance.logAppOpen(
      parameters: {'platform': platform},
    );
  }

  @override
  Future<PlatformBootstrapContext> initialize() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    await _openDatabaseFn();
    await _lockLandscapeFn();
    await _initFirebaseFn();

    final errorReporter = _errorReporterFactory();
    _installErrorHooksFn(errorReporter);

    return PlatformBootstrapContext(
      platformName: Platform.operatingSystem,
      isWeb: false,
      errorReporter: errorReporter,
      wakeLockService: createScreenWakeLockService(),
      fullscreenService: createFullscreenService(),
      audioUnlockController: createAudioUnlockController(),
    );
  }

  @override
  Future<void> startTelemetry(PlatformBootstrapContext context) async {
    try {
      await _logAppOpenFn(context.platformName);
    } catch (e, stackTrace) {
      await context.errorReporter.recordError(
        e,
        stackTrace,
        reason: 'IO analytics logAppOpen failed',
        fatal: false,
      );
    }
  }
}

/// Creates the IO [PlatformBootstrap] instance.
PlatformBootstrap createPlatformBootstrap() => PlatformBootstrapIo();
