import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:miqotul_khoir_tv/data/services/slideshow_storage_helpers.dart';
import 'package:miqotul_khoir_tv/domain/entities/slideshow_image.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';

/// Implementasi konkret [SlideshowFileStorageService] yang menyimpan gambar
/// slideshow ke direktori internal aplikasi (`<appDocDir>/slideshow/`).
///
/// **Keamanan (SEC-004)**: Hanya ekstensi dalam [kAllowedSlideshowExtensions]
/// yang diterima. File di luar whitelist ini dilempar sebagai [SlideshowStorageException].
///
/// **Dimensi gambar (TS-P3-004)**: Dibaca langsung dari bytes menggunakan
/// `dart:ui` sehingga tidak memerlukan package tambahan.
///
/// **Idempoten (TS-P3-008)**: [deleteStoredImage] melakukan cek `exists()`
/// sebelum delete — tidak akan error bila file sudah terhapus lebih dulu.
///
/// Ref: TASK-017, TASK-018 (Phase 3 — Slideshow Pengumuman)
class SlideshowFileStorageServiceImpl implements SlideshowFileStorageService {
  final BoundedSlideshowByteCache _cache = BoundedSlideshowByteCache(
    maxEntries: 3,
  );

  @override
  Future<SlideshowImage> importImage({
    required int slotIndex,
    required String originalFileName,
    required Uint8List bytes,
  }) async {
    final payload = await validateAndDecodeSlideshowImage(
      originalFileName: originalFileName,
      bytes: bytes,
    );

    // Generate nama file unik berdasarkan slot dan timestamp (TS-P3-002)
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'slide_slot_${slotIndex}_$timestamp.${payload.extension}';

    // Resolusi direktori penyimpanan (TS-P3-001)
    final appDocDir = await getApplicationDocumentsDirectory();
    final slideshowDir = Directory(p.join(appDocDir.path, 'slideshow'));
    if (!slideshowDir.existsSync()) {
      await slideshowDir.create(recursive: true);
    }

    // Tulis bytes ke file dan perbarui cache 3-slot
    final storedPath = p.join(slideshowDir.path, fileName);
    await File(storedPath).writeAsBytes(bytes);
    _cache.put(storedPath, bytes);

    // Kembalikan entity domain
    return SlideshowImage(
      slotIndex: slotIndex,
      fileName: fileName,
      storedPath: storedPath,
      mimeType: payload.mimeType,
      width: payload.width,
      height: payload.height,
      fileSizeBytes: bytes.length,
    );
  }

  @override
  Future<Uint8List?> readImageBytes(String storedPath) async {
    final cached = _cache.get(storedPath);
    if (cached != null) return cached;

    final file = File(storedPath);
    if (!await file.exists()) {
      return null;
    }
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      return null;
    }
    _cache.put(storedPath, bytes);
    return bytes;
  }

  @override
  Future<void> deleteStoredImage(String storedPath) async {
    _cache.remove(storedPath);
    final file = File(storedPath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
