import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/islamic_colors.dart';

/// Placement strategy for cursor-mode scroll controls in [TvScrollableArea].
enum TvScrollControlLayout {
  /// Dedicated right-hand vertical rail beside the scrollable viewport
  /// (ideal for wide Settings sections; occupies 0.w when hidden).
  sideRail,

  /// Dedicated horizontal bar below the scrollable viewport, optionally paired
  /// with a trailing action widget such as a dialog `Tutup` / `Batal` button
  /// (ideal for narrow sidebars and picker dialogs).
  footerBar,
}

typedef TvScrollableBuilder =
    Widget Function(BuildContext context, ScrollController controller);

class _TvScrollMetricsState {
  final bool isScrollable;
  final bool canScrollUp;
  final bool canScrollDown;

  const _TvScrollMetricsState({
    required this.isScrollable,
    required this.canScrollUp,
    required this.canScrollDown,
  });

  static const empty = _TvScrollMetricsState(
    isScrollable: false,
    canScrollUp: false,
    canScrollDown: false,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _TvScrollMetricsState &&
          isScrollable == other.isScrollable &&
          canScrollUp == other.canScrollUp &&
          canScrollDown == other.canScrollDown;

  @override
  int get hashCode => Object.hash(isScrollable, canScrollUp, canScrollDown);
}

/// Reusable vertical scroll container providing an interactive [Scrollbar]
/// across Web & Android TV and Web-only clickable ▲ / ▼ cursor scroll controls
/// when content overflows its viewport.
///
/// Android TV D-Pad traversal is strictly preserved by excluding ▲ / ▼ helper
/// buttons from focus traversal via [ExcludeFocus].
class TvScrollableArea extends StatefulWidget {
  final TvScrollableBuilder builder;
  final ScrollController? controller;
  final TvScrollControlLayout layout;
  final double? scrollStep;
  final Widget? trailingFooterWidget;
  final bool showScrollbar;
  final bool shrinkWrap;
  final bool? isWebOverride;

  const TvScrollableArea({
    super.key,
    required this.builder,
    this.controller,
    this.layout = TvScrollControlLayout.sideRail,
    this.scrollStep,
    this.trailingFooterWidget,
    this.showScrollbar = true,
    this.shrinkWrap = false,
    this.isWebOverride,
  });

  @override
  State<TvScrollableArea> createState() => _TvScrollableAreaState();
}

class _TvScrollableAreaState extends State<TvScrollableArea> {
  ScrollController? _internalController;
  _TvScrollMetricsState _metrics = _TvScrollMetricsState.empty;
  double? _pendingScrollTarget;
  int _scrollAnimationToken = 0;

  ScrollController get _effectiveController =>
      widget.controller ?? _internalController!;

  bool get _isWeb => widget.isWebOverride ?? kIsWeb;

  bool get _showCursorControls => _isWeb && _metrics.isScrollable;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = ScrollController();
    }
    _effectiveController.addListener(_syncMetricsFromController);
    _schedulePostFrameSync();
  }

  @override
  void didUpdateWidget(covariant TvScrollableArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final oldEffective = oldWidget.controller ?? _internalController;
      oldEffective?.removeListener(_syncMetricsFromController);
      _pendingScrollTarget = null;
      _scrollAnimationToken++;

      if (oldWidget.controller == null && widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      } else if (oldWidget.controller != null && widget.controller == null) {
        _internalController = ScrollController();
      }

      _effectiveController.addListener(_syncMetricsFromController);
    }
    _schedulePostFrameSync();
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_syncMetricsFromController);
    _internalController?.dispose();
    _internalController = null;
    super.dispose();
  }

  void _schedulePostFrameSync() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncMetricsFromController();
      }
    });
  }

  void _syncMetricsFromController() {
    if (!mounted) return;
    if (!_effectiveController.hasClients ||
        _effectiveController.positions.length != 1) {
      if (_metrics != _TvScrollMetricsState.empty) {
        setState(() => _metrics = _TvScrollMetricsState.empty);
      }
      return;
    }
    _applyMetrics(_effectiveController.position);
  }

  void _applyMetrics(ScrollMetrics metrics) {
    if (!mounted || metrics.axis != Axis.vertical) return;
    final maxExtent = metrics.maxScrollExtent;
    final pixels = metrics.pixels;
    final next = _TvScrollMetricsState(
      isScrollable: maxExtent > 1.0,
      canScrollUp: pixels > 0.5,
      canScrollDown: pixels < maxExtent - 0.5,
    );
    if (next != _metrics) {
      setState(() => _metrics = next);
    }
  }

  void _scrollByDirection(int direction) {
    if (!mounted ||
        !_effectiveController.hasClients ||
        _effectiveController.positions.length != 1) {
      return;
    }
    final position = _effectiveController.position;
    final step =
        widget.scrollStep ??
        (position.viewportDimension * 0.65).clamp(160.0, 480.0);
    final baseOffset = _pendingScrollTarget ?? position.pixels;
    final target = (baseOffset + (direction * step)).clamp(
      0.0,
      position.maxScrollExtent,
    );
    final token = ++_scrollAnimationToken;
    _pendingScrollTarget = target;
    unawaited(
      _effectiveController
          .animateTo(
            target,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
            if (_scrollAnimationToken == token) {
              _pendingScrollTarget = null;
            }
          }),
    );
  }

  Widget _buildScrollButton({
    required IconData icon,
    required String semanticLabel,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    final borderColor = enabled
        ? IslamicColors.goldAmber.withValues(alpha: 0.7)
        : IslamicColors.glassBorder.withValues(alpha: 0.35);
    final iconColor = enabled
        ? IslamicColors.goldAmber
        : IslamicColors.textMuted.withValues(alpha: 0.35);
    final fillColor = enabled
        ? IslamicColors.glassWhite
        : IslamicColors.surfaceDark.withValues(alpha: 0.35);

    return ExcludeFocus(
      excluding: true,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: semanticLabel,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(12.r),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Container(
                width: math.max(48.0, 52.w),
                height: math.max(48.0, 48.h),
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: iconColor, size: 28.r),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSideRail() {
    return SizedBox(
      width: math.max(48.0, 60.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildScrollButton(
            icon: Icons.keyboard_arrow_up_rounded,
            semanticLabel: 'Gulir ke atas',
            enabled: _metrics.canScrollUp,
            onPressed: () => _scrollByDirection(-1),
          ),
          SizedBox(height: 16.h),
          _buildScrollButton(
            icon: Icons.keyboard_arrow_down_rounded,
            semanticLabel: 'Gulir ke bawah',
            enabled: _metrics.canScrollDown,
            onPressed: () => _scrollByDirection(1),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterBar() {
    final trailing = widget.trailingFooterWidget;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(color: IslamicColors.glassBorder, height: 1, thickness: 1),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            mainAxisAlignment: trailing == null
                ? MainAxisAlignment.center
                : MainAxisAlignment.spaceBetween,
            children: [
              if (_showCursorControls)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildScrollButton(
                      icon: Icons.keyboard_arrow_up_rounded,
                      semanticLabel: 'Gulir ke atas',
                      enabled: _metrics.canScrollUp,
                      onPressed: () => _scrollByDirection(-1),
                    ),
                    SizedBox(width: 12.w),
                    _buildScrollButton(
                      icon: Icons.keyboard_arrow_down_rounded,
                      semanticLabel: 'Gulir ke bawah',
                      enabled: _metrics.canScrollDown,
                      onPressed: () => _scrollByDirection(1),
                    ),
                  ],
                )
              else if (trailing != null)
                const SizedBox.shrink(),
              ?trailing,
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final builtScrollable = widget.builder(context, _effectiveController);
    final withScrollbar = widget.showScrollbar
        ? Scrollbar(
            controller: _effectiveController,
            thumbVisibility: true,
            interactive: true,
            child: builtScrollable,
          )
        : builtScrollable;

    final monitoredScrollable = NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        if (notification.depth == 0 &&
            notification.metrics.axis == Axis.vertical) {
          _applyMetrics(notification.metrics);
        }
        return false;
      },
      child: withScrollbar,
    );

    if (widget.layout == TvScrollControlLayout.sideRail) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: monitoredScrollable),
          if (_showCursorControls) ...[SizedBox(width: 12.w), _buildSideRail()],
        ],
      );
    }

    final hasFooter =
        _showCursorControls || widget.trailingFooterWidget != null;

    if (widget.shrinkWrap) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(fit: FlexFit.loose, child: monitoredScrollable),
          if (hasFooter) _buildFooterBar(),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: monitoredScrollable),
        if (hasFooter) _buildFooterBar(),
      ],
    );
  }
}
