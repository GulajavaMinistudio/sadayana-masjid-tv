import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/islamic_colors.dart';
import '../../core/theme/islamic_typography.dart';

/// Concise Web-only notice informing DKM operators that settings and slideshow
/// images are persisted locally inside this browser profile.
class WebStorageNotice extends StatelessWidget {
  final bool? isWebOverride;
  final double? maxWidth;

  const WebStorageNotice({super.key, this.isWebOverride, this.maxWidth});

  static const String noticeCopy =
      'Data pengaturan dan gambar slideshow disimpan secara lokal di profil browser ini. '
      'Membersihkan data situs browser akan menghapus konfigurasi aplikasi.';

  @override
  Widget build(BuildContext context) {
    final isWeb = isWebOverride ?? kIsWeb;
    if (!isWeb) {
      return const SizedBox.shrink();
    }

    final card = Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: IslamicColors.surfaceDark.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: IslamicColors.glassBorder, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: IslamicColors.goldAmber,
            size: 24.w,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              noticeCopy,
              style: IslamicTypography.caption(
                color: IslamicColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );

    if (maxWidth != null) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth!),
        child: card,
      );
    }
    return card;
  }
}
