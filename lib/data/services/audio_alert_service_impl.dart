import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:miqotul_khoir_tv/domain/services/audio_alert_service.dart';
import 'package:miqotul_khoir_tv/domain/services/error_reporting_service.dart';

/// Implementasi konkret [AudioAlertService] menggunakan package `audioplayers`.
///
/// Memutar file audio alarm dari bundled asset tanpa memerlukan koneksi
/// internet atau permission storage eksternal (SEC-002).
///
/// Instance ini dikelola oleh `DisplayStateCubit` dan wajib di-[dispose]
/// saat cubit di-close untuk mencegah memory leak (CON-006).
///
/// Error handling — dua lapisan:
/// 1. **try-catch** di [playAlert]: menangkap PlatformException / browser
///    autoplay error saat pemanggilan `player.play()`.
/// 2. **eventStream.onError listener**: menangkap error asinkron seperti
///    MEDIA_ERROR_SYSTEM lalu meneruskannya ke [ErrorReportingService].
///
/// Ref: plan/feature-alarm-alert-1.md — TASK-009, CON-004, CON-006
class AudioAlertServiceImpl implements AudioAlertService {
  final ErrorReportingService _errorReporter;
  final void Function()? _onAutoplayBlocked;
  final AudioPlayer Function() _playerFactory;
  final bool? _isWebOverride;
  final Duration _webPlayTimeout;

  // Mutable agar bisa di-recreate setelah platform error.
  late AudioPlayer _player;

  // Serialisasi command player untuk mencegah race condition play/stop/dispose.
  Future<void> _operationQueue = Future<void>.value();

  bool _isDisposed = false;

  // Subscription untuk eventStream error listener.
  // Wajib di-cancel saat player di-dispose atau di-recreate.
  StreamSubscription<AudioEvent>? _eventSubscription;

  /// Path audio relatif terhadap direktori `assets/`.
  ///
  /// Prefix `assets/` adalah default package dari `audioplayers`,
  /// sehingga path dimulai dari subdirektori `sound/` (CON-004).
  static const String _alertAssetPath =
      'sound/alarm_before_adhan_and_iqamah.mp3';

  static const Duration _defaultWebPlayTimeout = Duration(seconds: 2);

  AudioAlertServiceImpl({
    required ErrorReportingService errorReporter,
    void Function()? onAutoplayBlocked,
    @visibleForTesting AudioPlayer Function()? playerFactory,
    @visibleForTesting bool? isWebOverride,
    @visibleForTesting Duration webPlayTimeout = _defaultWebPlayTimeout,
  }) : _errorReporter = errorReporter,
       _onAutoplayBlocked = onAutoplayBlocked,
       _playerFactory = playerFactory ?? AudioPlayer.new,
       _isWebOverride = isWebOverride,
       _webPlayTimeout = webPlayTimeout {
    _initPlayer();
  }

  bool get _isWeb => _isWebOverride ?? kIsWeb;

  /// Membuat instance [AudioPlayer] baru dan memasang error listener
  /// pada [AudioPlayer.eventStream].
  ///
  /// Listener `onError` pada stream mencegah MEDIA_ERROR_SYSTEM yang dipropagasi
  /// secara asinkron dari platform Android naik ke `PlatformDispatcher.onError`
  /// sebagai fatal crash. Error tetap dicatat sebagai non-fatal via
  /// [ErrorReportingService].
  void _initPlayer() {
    if (_isDisposed) {
      return;
    }

    _player = _playerFactory();
    _eventSubscription = _player.eventStream.listen(
      null, // data events tidak diproses
      onError: (Object e, StackTrace stackTrace) {
        // Absorb asynchronous stream errors dari native MediaPlayer/ExoPlayer.
        // Tanpa listener ini, error naik ke PlatformDispatcher → fatal error.
        unawaited(
          _errorReporter.recordError(
            e,
            stackTrace,
            reason:
                'AudioAlertService: stream error dari AudioPlayer (MEDIA_ERROR_SYSTEM)',
            fatal: false,
          ),
        );
      },
      // cancelOnError: false agar subscription tidak otomatis dibatalkan
      // setelah satu error — player mungkin bisa recover atau di-recreate.
      cancelOnError: false,
    );
  }

  @override
  Future<void> playAlert() async {
    await _enqueueOperation(() async {
      if (_isDisposed) {
        return;
      }

      try {
        await _playOnce();
      } catch (e, stackTrace) {
        if (_isAutoplayBlockedError(e) || (_isWeb && e is TimeoutException)) {
          _onAutoplayBlocked?.call();
          await _recordPlayError(
            e,
            stackTrace,
            isRetryAttempt: false,
            reason:
                'AudioAlertService: playAlert diblokir kebijakan autoplay browser',
          );
          await _recreatePlayer();
          return;
        }

        await _recordPlayError(
          e,
          stackTrace,
          isRetryAttempt: false,
          reason:
              'AudioAlertService: playAlert gagal — MediaPlayer platform error',
        );

        // Timeout 30 detik adalah known pattern di audioplayers Android.
        // Lakukan recreate + retry sekali untuk recovery transient failure.
        if (_isTimeoutPreparationError(e)) {
          await _recreatePlayer();
          try {
            await _playOnce();
            return;
          } catch (retryError, retryStackTrace) {
            await _recordPlayError(
              retryError,
              retryStackTrace,
              isRetryAttempt: true,
              reason:
                  'AudioAlertService: retry playAlert gagal setelah timeout preparation',
            );
          }
        } else {
          // Untuk non-timeout error tetap recreate agar cycle berikutnya sehat.
          await _recreatePlayer();
        }
      }
    });
  }

  @override
  Future<void> stopAlert() async {
    await _enqueueOperation(() async {
      if (_isDisposed) {
        return;
      }

      try {
        await _player.stop();
      } catch (e) {
        debugPrint('AudioAlertService: stopAlert gagal ($e).');
      }
    });
  }

  @override
  Future<void> dispose() async {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;

    await _enqueueOperation(() async {
      await _eventSubscription?.cancel();
      _eventSubscription = null;
      try {
        await _player.dispose();
      } catch (e) {
        debugPrint('AudioAlertService: dispose gagal ($e).');
      }
    });
  }

  Future<void> _playOnce() {
    final playFuture = _player.play(AssetSource(_alertAssetPath));
    if (_isWeb) {
      return playFuture.timeout(_webPlayTimeout);
    }
    return playFuture;
  }

  bool _isTimeoutPreparationError(Object error) {
    return error is TimeoutException ||
        error.toString().contains('TimeoutException after 0:00:30.000000');
  }

  bool _isAutoplayBlockedError(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('notallowederror') ||
        message.contains("user didn't interact") ||
        message.contains('autoplay');
  }

  Future<void> _recordPlayError(
    Object error,
    StackTrace stackTrace, {
    required bool isRetryAttempt,
    required String reason,
  }) async {
    await _errorReporter.setCustomKey(
      'audio_alert_error_type',
      error.runtimeType.toString(),
    );
    await _errorReporter.setCustomKey('audio_alert_retry', isRetryAttempt);
    await _errorReporter.setCustomKey(
      'audio_alert_timeout_signature',
      _isTimeoutPreparationError(error),
    );

    await _errorReporter.recordError(
      error,
      stackTrace,
      reason: reason,
      fatal: false,
    );
  }

  Future<void> _enqueueOperation(Future<void> Function() operation) {
    _operationQueue = _operationQueue.then((_) => operation()).catchError((
      Object _,
      StackTrace _,
    ) {
      // Jaga queue tetap hidup meskipun ada operasi yang gagal.
    });
    return _operationQueue;
  }

  /// Cancel subscription lama, dispose player yang rusak, lalu buat instance baru.
  ///
  /// Dipanggil saat [playAlert] gagal dengan PlatformException,
  /// sehingga [AudioPlayer] tidak terjebak dalam error state permanen.
  Future<void> _recreatePlayer() async {
    if (_isDisposed) {
      return;
    }

    await _eventSubscription?.cancel();
    _eventSubscription = null;
    try {
      await _player.dispose();
    } catch (_) {
      // Abaikan error dispose pada player yang sudah rusak.
    }
    _initPlayer();
  }
}
