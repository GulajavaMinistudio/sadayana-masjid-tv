import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;

import 'package:miqotul_khoir_tv/data/datasources/database_helper.dart';
import 'package:miqotul_khoir_tv/data/services/slideshow_storage_helpers.dart';
import 'package:miqotul_khoir_tv/domain/entities/slideshow_image.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';

/// Hard per-slot upload ceiling on Web (`5 MB`, `CON-004` / `D-003`).
const int kMaxWebSlideshowBytes = 5 * 1024 * 1024;

/// Web implementation storing slideshow image bytes in SQLite `slideshow_image_blobs`
/// with a bounded 3-slot in-memory cache.
class SlideshowFileStorageServiceWebImpl
    implements SlideshowFileStorageService {
  static const String _blobsTable = 'slideshow_image_blobs';

  final DatabaseHelper _dbHelper;
  final SlideshowDimensionDecoder? _decodeDimensions;
  final int Function() _nowMs;
  final BoundedSlideshowByteCache _cache = BoundedSlideshowByteCache(
    maxEntries: 3,
  );

  SlideshowFileStorageServiceWebImpl(
    this._dbHelper, {
    @visibleForTesting SlideshowDimensionDecoder? decodeDimensions,
    @visibleForTesting int Function()? nowMs,
  }) : _decodeDimensions = decodeDimensions,
       _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  @visibleForTesting
  int get cachedEntryCountForTesting => _cache.length;

  @override
  Future<SlideshowImage> importImage({
    required int slotIndex,
    required String originalFileName,
    required Uint8List bytes,
  }) async {
    final payload = await validateAndDecodeSlideshowImage(
      originalFileName: originalFileName,
      bytes: bytes,
      maxBytes: kMaxWebSlideshowBytes,
      decodeDimensions: _decodeDimensions,
    );

    final timestamp = _nowMs();
    final fileName = 'slide_slot_${slotIndex}_$timestamp.${payload.extension}';
    final storedPath = 'web_blob://$fileName';

    try {
      final db = await _dbHelper.database;
      await db.insert(_blobsTable, {
        'stored_key': storedPath,
        'bytes': bytes,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      final isQuota = e.toString().toLowerCase().contains('quota');
      throw SlideshowStorageException(
        code: isQuota
            ? SlideshowStorageErrorCode.storageQuotaExceeded
            : SlideshowStorageErrorCode.ioFailure,
        message: isQuota
            ? 'Penyimpanan browser penuh. Hapus slot gambar lain atau bersihkan cache.'
            : 'Gagal menyimpan gambar ke penyimpanan browser.',
      );
    }

    _cache.put(storedPath, bytes);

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

    final db = await _dbHelper.database;
    final rows = await db.query(
      _blobsTable,
      columns: ['bytes'],
      where: 'stored_key = ?',
      whereArgs: [storedPath],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }

    final raw = rows.first['bytes'];
    if (raw == null) return null;
    final bytes = raw is Uint8List
        ? raw
        : Uint8List.fromList(List<int>.from(raw as List));
    if (bytes.isEmpty) return null;

    _cache.put(storedPath, bytes);
    return bytes;
  }

  @override
  Future<void> deleteStoredImage(String storedPath) async {
    _cache.remove(storedPath);
    final db = await _dbHelper.database;
    await db.delete(
      _blobsTable,
      where: 'stored_key = ?',
      whereArgs: [storedPath],
    );
  }
}
