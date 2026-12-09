import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/islamic_colors.dart';
import '../../core/theme/islamic_typography.dart';
import '../../core/theme/tv_safe_area.dart';
import '../../domain/errors/web_storage_unavailable_exception.dart';
import '../../domain/repositories/settings_repository.dart';
import '../cubits/display_state/display_state_cubit.dart';
import '../cubits/prayer_time/prayer_time_cubit.dart';
import '../cubits/settings/settings_cubit.dart';
import '../widgets/focusable_widget.dart';
import '../widgets/glassmorphism_card.dart';
import '../widgets/islamic_background.dart';
import 'main_display_page.dart';
import 'setup_wizard/setup_wizard_page.dart';

/// Halaman splash screen yang menangani logika routing awal.
///
/// Memeriksa status `isFirstRun` dari [SettingsRepository]:
/// - Jika true (pertama kali install/data clear) → navigasi ke [SetupWizardPage].
/// - Jika false (sudah setup) → navigasi ke [MainDisplayPage].
/// - Jika Web browser memblokir IndexedDB ([WebStorageUnavailableException]) →
///   tampilkan layar pemulihan dengan tombol coba muat ulang.
class SplashPage extends StatefulWidget {
  final Duration startupDelay;

  const SplashPage({super.key, this.startupDelay = const Duration(seconds: 2)});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  String? _storageErrorMessage;

  @override
  void initState() {
    super.initState();
    _checkFirstRun();
  }

  void _retryInitialization() {
    setState(() {
      _storageErrorMessage = null;
    });
    _checkFirstRun();
  }

  Future<void> _refreshGlobalCubitsIfPresent({
    required bool reloadSettings,
  }) async {
    if (reloadSettings) {
      await context.read<SettingsCubit>().loadSettings();
    }
    if (!mounted) return;
    try {
      await context.read<PrayerTimeCubit>().recalculate();
    } on ProviderNotFoundException {
      // Optional in isolated SplashPage widget tests.
    }
    if (!mounted) return;
    try {
      await context.read<DisplayStateCubit>().onSettingsChanged();
    } on ProviderNotFoundException {
      // Optional in isolated SplashPage widget tests.
    }
  }

  Future<void> _checkFirstRun() async {
    // Artificial delay untuk menampilkan logo branding (min 2 detik)
    // Agar user sempat melihat branding masjid/aplikasi
    if (widget.startupDelay > Duration.zero) {
      await Future.delayed(widget.startupDelay);
    }

    if (!mounted) return;

    try {
      final settingsRepo = context.read<SettingsRepository>();
      final isFirstRun = await settingsRepo.isFirstRun();

      if (!mounted) return;

      if (isFirstRun) {
        // Reload prayer/display cubits cleanly in case storage recovered after retry.
        await _refreshGlobalCubitsIfPresent(reloadSettings: false);
        if (!mounted) return;

        // Navigasi ke Setup Wizard
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const SetupWizardPage()),
        );
      } else {
        // PERBAIKAN: Paksa SettingsCubit me-reload data dari DB
        // Karena SettingsCubit di-keep global, datanya mungkin masih
        // versi lama (kosong) saat pertama kali buka app sebelum wizard selesai.
        await _refreshGlobalCubitsIfPresent(reloadSettings: true);

        if (!mounted) return;

        // Navigasi ke Main Display
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainDisplayPage()),
        );
      }
    } on WebStorageUnavailableException catch (e) {
      if (!mounted) return;
      setState(() {
        _storageErrorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      // Fallback jika terjadi error baca settings (sangat jarang)
      // Default ke Setup Wizard untuk safety
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SetupWizardPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_storageErrorMessage != null) {
      return _buildStorageErrorView(_storageErrorMessage!);
    }

    return Scaffold(
      backgroundColor: IslamicColors.darkBackground,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo App
            ClipOval(
              child: SizedBox(
                width: 140.w,
                height: 140.w,
                child: Image.asset(
                  'assets/images/mktv_icon_large.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 48.h),

            // Nama Aplikasi
            Text(
              'Miqotul Khoir TV',
              style: IslamicTypography.heading(
                color: IslamicColors.goldAmber,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),

            // Loading Indicator
            SizedBox(
              width: 200.w,
              child: const LinearProgressIndicator(
                color: IslamicColors.goldAmber,
                backgroundColor: IslamicColors.surfaceLight,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'Memuat pengaturan...',
              style: IslamicTypography.body(color: IslamicColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStorageErrorView(String errorMessage) {
    return Scaffold(
      backgroundColor: IslamicColors.darkBackground,
      body: IslamicBackground(
        child: TVSafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 780.w),
              child: GlassmorphismCard(
                padding: EdgeInsets.symmetric(horizontal: 48.w, vertical: 40.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.storage_rounded,
                      size: 64.w,
                      color: IslamicColors.warning,
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      'Penyimpanan Browser Tidak Tersedia',
                      textAlign: TextAlign.center,
                      style: IslamicTypography.title(
                        color: IslamicColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: IslamicTypography.body(
                        color: IslamicColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 32.h),
                    FocusableWidget(
                      autofocus: true,
                      onSelect: _retryInitialization,
                      builder: (isFocused) {
                        return Container(
                          constraints: BoxConstraints(minHeight: 56.h),
                          padding: EdgeInsets.symmetric(
                            horizontal: 32.w,
                            vertical: 14.h,
                          ),
                          decoration: BoxDecoration(
                            color: isFocused
                                ? IslamicColors.goldAmber
                                : IslamicColors.primaryTeal,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: isFocused
                                  ? IslamicColors.lightGold
                                  : IslamicColors.glassBorder,
                              width: 2.w,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh_rounded,
                                size: 24.w,
                                color: isFocused
                                    ? IslamicColors.darkBackground
                                    : IslamicColors.textPrimary,
                              ),
                              SizedBox(width: 12.w),
                              Text(
                                'Coba Muat Ulang',
                                style: IslamicTypography.body(
                                  color: isFocused
                                      ? IslamicColors.darkBackground
                                      : IslamicColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
