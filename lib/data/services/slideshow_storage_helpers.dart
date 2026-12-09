import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;

import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';

typedef SlideshowDimensionDecoder =
    Future<(int width, int height)> Function(Uint8List bytes);

/// Shared metadata extracted after validating and decoding slideshow bytes.
final class ValidatedSlideshowPayload {
  final String extension;
  final String mimeType;
  final int width;
  final int height;

  const ValidatedSlideshowPayload({
    required this.extension,
    required this.mimeType,
    required this.width,
    required this.height,
  });
}

const Set<String> kAllowedSlideshowExtensions = {'jpg', 'jpeg', 'png', 'webp'};

const Map<String, String> kSlideshowMimeTypes = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'webp': 'image/webp',
};

/// Validates extension, emptiness, optional byte limit, and decodes dimensions.
Future<ValidatedSlideshowPayload> validateAndDecodeSlideshowImage({
  required String originalFileName,
  required Uint8List bytes,
  int? maxBytes,
  SlideshowDimensionDecoder? decodeDimensions,
}) async {
  final ext = p.extension(originalFileName).replaceFirst('.', '').toLowerCase();
  if (!kAllowedSlideshowExtensions.contains(ext)) {
    throw SlideshowStorageException(
      code: SlideshowStorageErrorCode.unsupportedExtension,
      message:
          'Format file tidak didukung: .$ext. '
          'Hanya jpg, jpeg, png, webp yang diizinkan.',
    );
  }

  if (bytes.isEmpty) {
    throw const SlideshowStorageException(
      code: SlideshowStorageErrorCode.invalidImageData,
      message: 'File gambar kosong atau tidak valid.',
    );
  }

  if (maxBytes != null && bytes.length > maxBytes) {
    final sizeMb = (bytes.length / (1024 * 1024)).toStringAsFixed(1);
    final limitMb = (maxBytes / (1024 * 1024)).toStringAsFixed(0);
    throw SlideshowStorageException(
      code: SlideshowStorageErrorCode.fileTooLarge,
      message:
          'Ukuran gambar melebihi batas $limitMb MB ($sizeMb MB). '
          'Gunakan gambar yang lebih kecil.',
    );
  }

  try {
    final (width, height) = await (decodeDimensions ?? _defaultDecode)(bytes);
    if (width <= 0 || height <= 0) {
      throw const SlideshowStorageException(
        code: SlideshowStorageErrorCode.invalidImageData,
        message: 'Dimensi gambar tidak valid.',
      );
    }

    return ValidatedSlideshowPayload(
      extension: ext,
      mimeType: kSlideshowMimeTypes[ext]!,
      width: width,
      height: height,
    );
  } on SlideshowStorageException {
    rethrow;
  } catch (_) {
    throw const SlideshowStorageException(
      code: SlideshowStorageErrorCode.invalidImageData,
      message: 'File gambar rusak atau format tidak valid.',
    );
  }
}

Future<(int width, int height)> _defaultDecode(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    final frame = await codec.getNextFrame();
    try {
      return (frame.image.width, frame.image.height);
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

/// Bounded in-memory LRU cache holding up to [maxEntries] (default 3 slots).
class BoundedSlideshowByteCache {
  final int maxEntries;
  final Map<String, Uint8List> _entries = <String, Uint8List>{};

  BoundedSlideshowByteCache({this.maxEntries = 3});

  int get length => _entries.length;

  Uint8List? get(String key) {
    final value = _entries.remove(key);
    if (value == null) return null;
    _entries[key] = value;
    return value;
  }

  void put(String key, Uint8List bytes) {
    _entries.remove(key);
    if (_entries.length >= maxEntries) {
      _entries.remove(_entries.keys.first);
    }
    _entries[key] = bytes;
  }

  void remove(String key) {
    _entries.remove(key);
  }
}
