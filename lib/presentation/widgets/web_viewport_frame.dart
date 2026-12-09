import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

/// Outer 16:9 letterbox frame for Web browsers.
///
/// Sits outside `ScreenUtilInit` and `MaterialApp`, renders zero UI text, and
/// injects a scoped 16:9 [MediaQuery] size so `ScreenUtilInit` (`1920x1080`)
/// and `TVSafeArea` maintain exact 16:9 proportions on any monitor ratio.
/// Transparent pass-through on IO platforms.
class WebViewportFrame extends StatelessWidget {
  static const double targetAspectRatio = 16 / 9;

  final Widget child;
  final bool? isWebOverride;

  const WebViewportFrame({
    super.key,
    required this.child,
    @visibleForTesting this.isWebOverride,
  });

  /// Computes the largest centered 16:9 rectangle fitting within [available].
  static Size computeLetterboxSize(Size available) {
    if (available.width <= 0 || available.height <= 0) {
      return Size.zero;
    }
    final currentRatio = available.width / available.height;
    if (currentRatio > targetAspectRatio) {
      final height = available.height;
      return Size(height * targetAspectRatio, height);
    }
    final width = available.width;
    return Size(width, width / targetAspectRatio);
  }

  /// Syncs [ScreenUtil] against the scoped 16:9 [MediaQuery] provided by
  /// [WebViewportFrame] so `.w`/`.h`/`.sp` match exact 16:9 proportions even
  /// though `ScreenUtilInit` reads the raw `FlutterView` dimensions.
  static void syncScreenUtil(
    BuildContext context, {
    Size designSize = const Size(1920, 1080),
    bool minTextAdapt = true,
    bool splitScreenMode = false,
  }) {
    ScreenUtil.configure(
      data: MediaQuery.of(context),
      designSize: designSize,
      minTextAdapt: minTextAdapt,
      splitScreenMode: splitScreenMode,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = isWebOverride ?? kIsWeb;
    if (!isWeb) {
      return child;
    }

    final baseData = MediaQueryData.fromView(View.of(context));

    return ColoredBox(
      color: Colors.black,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final available =
                constraints.hasBoundedWidth && constraints.hasBoundedHeight
                ? constraints.biggest
                : baseData.size;
            final boxSize = computeLetterboxSize(available);

            return Center(
              child: SizedBox(
                width: boxSize.width,
                height: boxSize.height,
                child: MediaQuery(
                  data: baseData.copyWith(size: boxSize),
                  child: child,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
