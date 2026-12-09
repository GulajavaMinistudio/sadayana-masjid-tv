import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';

/// Platform-agnostic slideshow image renderer backed by [SlideshowFileStorageService].
///
/// Renders via `Image.memory` with `gaplessPlayback: true` on all platforms so
/// `lib/presentation/` stays free of `dart:io` and conditional imports.
class StoredSlideshowImage extends StatefulWidget {
  final String storedPath;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final WidgetBuilder errorBuilder;
  final WidgetBuilder? loadingBuilder;

  const StoredSlideshowImage({
    super.key,
    required this.storedPath,
    required this.fit,
    this.alignment = Alignment.center,
    required this.errorBuilder,
    this.loadingBuilder,
  });

  @override
  State<StoredSlideshowImage> createState() => _StoredSlideshowImageState();
}

class _StoredSlideshowImageState extends State<StoredSlideshowImage> {
  late Future<Uint8List?> _bytesFuture;
  Uint8List? _lastValidBytes;

  @override
  void initState() {
    super.initState();
    _bytesFuture = _loadBytes();
  }

  @override
  void didUpdateWidget(covariant StoredSlideshowImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storedPath != widget.storedPath) {
      _bytesFuture = _loadBytes();
    }
  }

  Future<Uint8List?> _loadBytes() async {
    final bytes = await context
        .read<SlideshowFileStorageService>()
        .readImageBytes(widget.storedPath);
    if (mounted && bytes != null && bytes.isNotEmpty) {
      _lastValidBytes = bytes;
    }
    return bytes;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _bytesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          final previous = _lastValidBytes;
          if (previous != null) {
            return Image.memory(
              previous,
              fit: widget.fit,
              alignment: widget.alignment,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => widget.errorBuilder(context),
            );
          }
          return widget.loadingBuilder?.call(context) ??
              const ColoredBox(color: Colors.black);
        }

        final bytes = snapshot.data;
        if (snapshot.hasError || bytes == null || bytes.isEmpty) {
          return widget.errorBuilder(context);
        }

        return Image.memory(
          bytes,
          fit: widget.fit,
          alignment: widget.alignment,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => widget.errorBuilder(context),
        );
      },
    );
  }
}
