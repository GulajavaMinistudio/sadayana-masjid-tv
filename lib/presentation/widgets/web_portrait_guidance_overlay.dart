import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/islamic_colors.dart';

/// Inner dismissible portrait-orientation banner mounted inside `MaterialApp.builder`.
///
/// Inspects raw window physical dimensions so `Theme`, `Directionality`, and
/// `Overlay` are already available. Renders nothing on IO or landscape viewports.
class WebPortraitGuidanceOverlay extends StatefulWidget {
  final Widget child;
  final bool? isWebOverride;

  const WebPortraitGuidanceOverlay({
    super.key,
    required this.child,
    @visibleForTesting this.isWebOverride,
  });

  @override
  State<WebPortraitGuidanceOverlay> createState() =>
      _WebPortraitGuidanceOverlayState();
}

class _WebPortraitGuidanceOverlayState extends State<WebPortraitGuidanceOverlay>
    with WidgetsBindingObserver {
  bool _dismissed = false;

  bool get _isWeb => widget.isWebOverride ?? kIsWeb;

  @override
  void initState() {
    super.initState();
    if (_isWeb) {
      WidgetsBinding.instance.addObserver(this);
    }
  }

  @override
  void dispose() {
    if (_isWeb) {
      WidgetsBinding.instance.removeObserver(this);
    }
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isWeb || _dismissed) {
      return widget.child;
    }

    final physicalSize = View.of(context).physicalSize;
    final isPortrait =
        physicalSize.width > 0 && physicalSize.width < physicalSize.height;
    if (!isPortrait) {
      return widget.child;
    }

    return Stack(
      children: [
        widget.child,
        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: IslamicColors.surfaceDark.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: IslamicColors.goldAmber, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    offset: const Offset(0, 4),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.screen_rotation_rounded,
                    color: IslamicColors.goldAmber,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Gunakan mode lanskap atau layar penuh agar tampilan masjid optimal.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: IslamicColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Semantics(
                    button: true,
                    label: 'Tutup panduan lanskap',
                    child: InkWell(
                      onTap: () => setState(() => _dismissed = true),
                      borderRadius: BorderRadius.circular(8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.close_rounded,
                            color: IslamicColors.textSecondary,
                            size: 18,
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
      ],
    );
  }
}
