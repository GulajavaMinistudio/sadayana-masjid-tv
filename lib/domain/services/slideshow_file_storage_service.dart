import 'dart:typed_data';

import 'package:miqotul_khoir_tv/domain/entities/slideshow_image.dart';

/// Machine-readable classification for slideshow storage failures.
enum SlideshowStorageErrorCode {
  unsupportedExtension,
  invalidImageData,
  fileTooLarge,
  storageQuotaExceeded,
  ioFailure,
}

/// Typed domain exception thrown when slideshow image validation or persistence fails.
final class SlideshowStorageException implements Exception {
  final SlideshowStorageErrorCode code;
  final String message;

  const SlideshowStorageException({required this.code, required this.message});

  @override
  String toString() => message;
}

/// Kontrak service untuk manajemen file gambar slideshow di storage aplikasi.
///
/// Implementasi konkret menangani akses filesystem (IO) atau SQLite BLOB (Web).
/// File sumber dari picker tidak pernah dipakai langsung pada runtime.
///
/// Ref: TASK-005 (Phase 1 — Slideshow Pengumuman) & Web PWA Spec §4.1 #3
abstract class SlideshowFileStorageService {
  /// Mengimpor gambar ke storage aplikasi dan mengembalikan entity
  /// [SlideshowImage] dengan metadata yang sudah diisi.
  ///
  /// Alur impor:
  /// 1. Validasi ekstensi dari [originalFileName] terhadap whitelist
  ///    (`jpg`, `jpeg`, `png`, `webp`).
  /// 2. Decode [bytes] untuk membaca dimensi gambar.
  /// 3. Tolak jika bytes bukan gambar valid atau ekstensi tidak didukung.
  /// 4. Generate nama file terkontrol aplikasi dengan pola
  ///    `slide_slot_{slotIndex}_{millisecondsSinceEpoch}.{ext}`.
  /// 5. Simpan payload gambar ke storage platform.
  /// 6. Return entity dengan semua metadata terisi.
  ///
  /// Throws [SlideshowStorageException] jika validasi gagal atau operasi gagal.
  Future<SlideshowImage> importImage({
    required int slotIndex,
    required String originalFileName,
    required Uint8List bytes,
  });

  /// Menghapus gambar dari storage berdasarkan [storedPath].
  ///
  /// Operasi ini idempotent: jika data sudah tidak ada, tidak akan error.
  Future<void> deleteStoredImage(String storedPath);

  /// Membaca raw bytes gambar tersimpan untuk [storedPath], atau `null` jika tidak ditemukan.
  Future<Uint8List?> readImageBytes(String storedPath);
}
