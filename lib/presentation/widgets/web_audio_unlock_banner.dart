import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform/audio_unlock_controller.dart';
import '../../core/theme/islamic_colors.dart';
import '../../core/theme/islamic_typography.dart';

/// Non-intrusive banner prompting browser operators to unlock alarm audio.
///
/// Never renders when [AudioUnlockController.status] is [WebAudioUnlockStatus.notRequired]
/// (Android TV / Desktop) or when both alarm alert toggles are disabled.
class WebAudioUnlockBanner extends StatelessWidget {
  final AudioUnlockController controller;
  final bool isAlertEnabled;
  final VoidCallback? onTapUnlock;

  const WebAudioUnlockBanner({
    super.key,
    required this.controller,
    required this.isAlertEnabled,
    this.onTapUnlock,
  });

  @override
  Widget build(BuildContext context) {
    if (!isAlertEnabled) {
      return const SizedBox.shrink();
    }

    return ValueListenableBuilder<WebAudioUnlockStatus>(
      valueListenable: controller.status,
      builder: (context, status, _) {
        if (status != WebAudioUnlockStatus.locked) {
          return const SizedBox.shrink();
        }

        return Semantics(
          button: true,
          label: 'Klik layar untuk mengaktifkan suara alarm',
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                controller.markUserGesture();
                onTapUnlock?.call();
              },
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                constraints: BoxConstraints(minHeight: 48.h),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: IslamicColors.surfaceDark.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: IslamicColors.goldAmber,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      offset: const Offset(0, 4),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.volume_up_rounded,
                      color: IslamicColors.goldAmber,
                      size: 24.w,
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      'Klik layar untuk mengaktifkan suara alarm',
                      style: IslamicTypography.caption(
                        color: IslamicColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
