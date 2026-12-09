import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/audio_unlock_controller.dart';
import '../../../core/platform/fullscreen_service.dart';
import '../../../core/platform/screen_wake_lock_service.dart';
import '../../../core/theme/islamic_colors.dart';
import '../../../core/theme/tv_safe_area.dart';
import '../../domain/entities/display_state.dart';
import '../../domain/entities/display_state_type.dart';
import '../cubits/display_state/display_state.dart';
import '../cubits/settings/settings_cubit.dart';
import '../cubits/settings/settings_state.dart';
import '../widgets/islamic_background.dart';
import '../widgets/web_audio_unlock_banner.dart';
import 'main_display/layouts/adzan_layout.dart';
import 'main_display/layouts/imam_schedule_layout.dart';
import 'main_display/layouts/iqomah_layout.dart';
import 'main_display/layouts/midnight_standby_layout.dart';
import 'main_display/layouts/pre_adzan_layout.dart';
import 'main_display/layouts/sholat_layout.dart';
import 'main_display/layouts/slideshow_layout.dart';
import 'main_display/layouts/standby_layout.dart';
import 'main_display/layouts/wisdom_quote_layout.dart';
import 'settings/pin_gate_page.dart';

class MainDisplayPage extends StatefulWidget {
  final bool? isWebOverride;

  const MainDisplayPage({super.key, @visibleForTesting this.isWebOverride});

  @override
  State<MainDisplayPage> createState() => _MainDisplayPageState();
}

class _MainDisplayPageState extends State<MainDisplayPage> {
  final FocusNode _focusNode = FocusNode();

  // --- Settings icon touch state ---
  bool _isSettingsIconVisible = false;
  Timer? _settingsIconTimer;

  // --- Platform services (optional lookup with IO no-op fallback for isolated tests) ---
  late final ScreenWakeLockService _wakeLockService;
  late final FullscreenService _fullscreenService;
  late final AudioUnlockController _audioUnlockController;
  bool _ownsAudioController = false;
  bool _platformServicesBound = false;

  @override
  void initState() {
    super.initState();
    context.read<DisplayStateCubit>().onAppResumed();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_platformServicesBound) return;
    _platformServicesBound = true;

    _wakeLockService = _readOptional<ScreenWakeLockService>(
      createScreenWakeLockService,
    );
    _fullscreenService = _readOptional<FullscreenService>(
      createFullscreenService,
    );
    final providedAudio = _tryRead<AudioUnlockController>();
    if (providedAudio != null) {
      _audioUnlockController = providedAudio;
    } else {
      _audioUnlockController = createAudioUnlockController();
      _ownsAudioController = true;
    }

    unawaited(
      _wakeLockService.enable(
        onBecameVisible: () {
          if (mounted) {
            context.read<DisplayStateCubit>().onAppResumed();
          }
        },
      ),
    );
  }

  T? _tryRead<T>() {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  T _readOptional<T>(T Function() fallback) {
    return _tryRead<T>() ?? fallback();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _settingsIconTimer?.cancel();
    if (_platformServicesBound) {
      unawaited(_wakeLockService.disable());
      if (_ownsAudioController) {
        _audioUnlockController.dispose();
      }
    }
    super.dispose();
  }

  /// Tampilkan icon settings dan mulai timer auto-hide 5 detik.
  void _showSettingsIcon() {
    _settingsIconTimer?.cancel();
    setState(() => _isSettingsIconVisible = true);
    _settingsIconTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _isSettingsIconVisible = false);
    });
  }

  /// Navigasi ke halaman Settings.
  void _openSettings() {
    _settingsIconTimer?.cancel();
    setState(() => _isSettingsIconVisible = false);

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const PinGatePage())).then((_) {
      if (mounted) {
        context.read<DisplayStateCubit>().onSettingsChanged();
        _focusNode.requestFocus();
      }
    });
  }

  bool _isAlertEnabledFromSettings(BuildContext context) {
    final settingsState = context.watch<SettingsCubit>().state;
    if (settingsState is SettingsLoaded) {
      return settingsState.settings.isPreAdzanAlertEnabled ||
          settingsState.settings.isPreIqomahAlertEnabled;
    }
    return false;
  }

  Widget _buildTopRightCircleButton({
    required IconData icon,
    required String semanticLabel,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40.r),
          child: Container(
            width: 72.w,
            height: 72.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: IslamicColors.glassWhite,
              border: Border.all(color: IslamicColors.glassBorder, width: 1.5),
            ),
            child: Icon(
              icon,
              color: IslamicColors.textPrimary.withValues(alpha: 0.85),
              size: 36.w,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAlertEnabled = _isAlertEnabledFromSettings(context);

    return Scaffold(
      body: IslamicBackground(
        child: TVSafeArea(
          child: Focus(
            autofocus: true,
            focusNode: _focusNode,
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent) {
                unawaited(_audioUnlockController.markUserGesture());
                final isWeb = widget.isWebOverride ?? kIsWeb;
                final isEscape = event.logicalKey == LogicalKeyboardKey.escape;
                if (event.logicalKey == LogicalKeyboardKey.select ||
                    event.logicalKey == LogicalKeyboardKey.enter ||
                    (!isWeb && isEscape) ||
                    event.logicalKey == LogicalKeyboardKey.mediaPlayPause) {
                  _openSettings();
                  return KeyEventResult.handled;
                }
              }
              return KeyEventResult.ignored;
            },
            // GestureDetector: tap di mana saja → unlock audio + tampilkan icon settings
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                unawaited(_audioUnlockController.markUserGesture());
                _showSettingsIcon();
              },
              child: Stack(
                children: [
                  // Layer utama: layout berdasarkan display state
                  BlocBuilder<DisplayStateCubit, DisplayState>(
                    buildWhen: (prev, next) {
                      if (prev.type != next.type) return true;
                      if (next.type == DisplayStateType.standby) {
                        return (prev as StandbyState).currentTime.minute !=
                            (next as StandbyState).currentTime.minute;
                      }
                      return true;
                    },
                    builder: (context, state) {
                      Widget layoutWidget;

                      switch (state.type) {
                        case DisplayStateType.standby:
                          layoutWidget = StandbyLayout(
                            key: const ValueKey('standby'),
                            state: state as StandbyState,
                            isSettingsVisible: _isSettingsIconVisible,
                          );
                          break;
                        case DisplayStateType.preAdzan:
                          layoutWidget = PreAdzanLayout(
                            key: const ValueKey('pre_adzan'),
                            state: state as PreAdzanState,
                            isSettingsVisible: _isSettingsIconVisible,
                          );
                          break;
                        case DisplayStateType.adzan:
                          layoutWidget = AdzanLayout(
                            key: const ValueKey('adzan'),
                            state: state as AdzanState,
                          );
                          break;
                        case DisplayStateType.iqomah:
                          layoutWidget = IqomahLayout(
                            key: const ValueKey('iqomah'),
                            state: state as IqomahState,
                          );
                          break;
                        case DisplayStateType.sholat:
                          layoutWidget = SholatLayout(
                            key: const ValueKey('sholat'),
                            state: state as SholatState,
                          );
                          break;
                        case DisplayStateType.slideshowAnnouncement:
                          layoutWidget = SlideshowLayout(
                            key: const ValueKey('slideshow_announcement'),
                            state: state as SlideshowAnnouncementState,
                          );
                          break;
                        case DisplayStateType.imamSchedule:
                          layoutWidget = ImamScheduleLayout(
                            key: const ValueKey('imam_schedule'),
                            state: state as ImamScheduleState,
                          );
                          break;
                        case DisplayStateType.wisdomQuote:
                          layoutWidget = WisdomQuoteLayout(
                            key: const ValueKey('wisdom_quote'),
                            state: state as WisdomQuoteState,
                          );
                          break;
                        case DisplayStateType.midnightStandby:
                          layoutWidget = MidnightStandbyLayout(
                            key: const ValueKey('midnight_standby'),
                            state: state as MidnightStandbyState,
                          );
                          break;
                      }

                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: layoutWidget,
                      );
                    },
                  ),

                  // Layer overlay: prompt aktivasi audio autoplay (khusus Web)
                  Positioned(
                    top: 16.h,
                    left: 16.w,
                    child: WebAudioUnlockBanner(
                      controller: _audioUnlockController,
                      isAlertEnabled: isAlertEnabled,
                      onTapUnlock: _showSettingsIcon,
                    ),
                  ),

                  // Layer overlay: fullscreen (khusus Web jika didukung) + settings icon
                  Positioned(
                    top: 16.h,
                    right: 16.w,
                    child: AnimatedOpacity(
                      opacity: _isSettingsIconVisible ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: ExcludeFocus(
                        excluding: !_isSettingsIconVisible,
                        child: IgnorePointer(
                          ignoring: !_isSettingsIconVisible,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_fullscreenService.isSupported) ...[
                                _buildTopRightCircleButton(
                                  icon: Icons.fullscreen_rounded,
                                  semanticLabel: 'Layar Penuh',
                                  onTap: () {
                                    unawaited(
                                      _audioUnlockController.markUserGesture(),
                                    );
                                    unawaited(_fullscreenService.toggle());
                                  },
                                ),
                                SizedBox(width: 12.w),
                              ],
                              _buildTopRightCircleButton(
                                icon: Icons.settings_rounded,
                                semanticLabel: 'Pengaturan',
                                onTap: _openSettings,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
