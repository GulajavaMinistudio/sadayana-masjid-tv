import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:miqotul_khoir_tv/data/datasources/database_helper.dart';
import 'package:miqotul_khoir_tv/data/services/slideshow_file_storage_service_web_impl.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';

void main() {
  // Valid 1x1 transparent PNG bytes for real ui.instantiateImageCodec decoding.
  final validPngBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late DatabaseHelper dbHelper;

  setUp(() async {
    dbHelper = DatabaseHelper();
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await dbHelper.createTablesForTesting(db);
    await dbHelper.insertDefaultSettingsForTesting(db);
    dbHelper.initForTesting(db);
  });

  tearDown(() async {
    await dbHelper.close();
    dbHelper.resetForTesting();
  });

  group('SlideshowFileStorageServiceWebImpl', () {
    test(
      'round-trips valid PNG bytes into SQLite BLOB and 3-slot cache',
      () async {
        final service = SlideshowFileStorageServiceWebImpl(dbHelper);

        final saved = await service.importImage(
          slotIndex: 1,
          originalFileName: 'pengumuman.PNG',
          bytes: validPngBytes,
        );

        expect(saved.slotIndex, equals(1));
        expect(saved.fileName, startsWith('slide_slot_1_'));
        expect(saved.fileName, endsWith('.png'));
        expect(saved.storedPath, equals('web_blob://${saved.fileName}'));
        expect(saved.mimeType, equals('image/png'));
        expect(saved.width, equals(1));
        expect(saved.height, equals(1));
        expect(saved.fileSizeBytes, equals(validPngBytes.length));

        // Cache hit returns identical bytes
        final fromCache = await service.readImageBytes(saved.storedPath);
        expect(fromCache, equals(validPngBytes));

        // Evict cache via fresh service instance -> reads directly from SQLite BLOB table
        final freshService = SlideshowFileStorageServiceWebImpl(dbHelper);
        final fromDb = await freshService.readImageBytes(saved.storedPath);
        expect(fromDb, equals(validPngBytes));
      },
    );

    test('accepts exact 5 MB (5,242,880 bytes) ceiling', () async {
      final exactMaxBytes = Uint8List(kMaxWebSlideshowBytes);
      final service = SlideshowFileStorageServiceWebImpl(
        dbHelper,
        decodeDimensions: (_) async => (1920, 1080),
      );

      final saved = await service.importImage(
        slotIndex: 2,
        originalFileName: 'banner.jpg',
        bytes: exactMaxBytes,
      );

      expect(saved.fileSizeBytes, equals(5242880));
      expect(saved.width, equals(1920));
      expect(saved.height, equals(1080));
      final readBack = await service.readImageBytes(saved.storedPath);
      expect(readBack?.length, equals(5242880));
    });

    test(
      'rejects 5 MB + 1 byte (5,242,881 bytes) with fileTooLarge without DB write',
      () async {
        final oversizedBytes = Uint8List(kMaxWebSlideshowBytes + 1);
        final service = SlideshowFileStorageServiceWebImpl(
          dbHelper,
          decodeDimensions: (_) async => (1920, 1080),
        );

        await expectLater(
          service.importImage(
            slotIndex: 1,
            originalFileName: 'oversize.jpg',
            bytes: oversizedBytes,
          ),
          throwsA(
            isA<SlideshowStorageException>().having(
              (e) => e.code,
              'code',
              SlideshowStorageErrorCode.fileTooLarge,
            ),
          ),
        );

        final db = await dbHelper.database;
        final rows = await db.query('slideshow_image_blobs');
        expect(rows, isEmpty);
      },
    );

    test(
      'rejects empty bytes and corrupt image payload with invalidImageData',
      () async {
        final service = SlideshowFileStorageServiceWebImpl(dbHelper);

        await expectLater(
          service.importImage(
            slotIndex: 1,
            originalFileName: 'empty.png',
            bytes: Uint8List(0),
          ),
          throwsA(
            isA<SlideshowStorageException>().having(
              (e) => e.code,
              'code',
              SlideshowStorageErrorCode.invalidImageData,
            ),
          ),
        );

        await expectLater(
          service.importImage(
            slotIndex: 1,
            originalFileName: 'corrupt.jpg',
            bytes: Uint8List.fromList([1, 2, 3, 4, 5, 6]),
          ),
          throwsA(
            isA<SlideshowStorageException>().having(
              (e) => e.code,
              'code',
              SlideshowStorageErrorCode.invalidImageData,
            ),
          ),
        );
      },
    );

    test(
      'rejects unsupported extensions (.gif, .bmp) with unsupportedExtension',
      () async {
        final service = SlideshowFileStorageServiceWebImpl(dbHelper);

        for (final ext in ['anim.gif', 'raw.bmp']) {
          await expectLater(
            service.importImage(
              slotIndex: 1,
              originalFileName: ext,
              bytes: validPngBytes,
            ),
            throwsA(
              isA<SlideshowStorageException>().having(
                (e) => e.code,
                'code',
                SlideshowStorageErrorCode.unsupportedExtension,
              ),
            ),
          );
        }
      },
    );

    test('deleteStoredImage removes BLOB + cache and is idempotent', () async {
      final service = SlideshowFileStorageServiceWebImpl(dbHelper);
      final saved = await service.importImage(
        slotIndex: 3,
        originalFileName: 'slot3.png',
        bytes: validPngBytes,
      );

      await service.deleteStoredImage(saved.storedPath);
      expect(await service.readImageBytes(saved.storedPath), isNull);

      // Second delete on absent key succeeds without throwing
      await expectLater(service.deleteStoredImage(saved.storedPath), completes);
    });

    test(
      'caps in-memory cache at 3 slots while retaining older entries in SQLite',
      () async {
        var tick = 1000;
        final service = SlideshowFileStorageServiceWebImpl(
          dbHelper,
          nowMs: () => ++tick,
        );

        final s1 = await service.importImage(
          slotIndex: 1,
          originalFileName: '1.png',
          bytes: validPngBytes,
        );
        await service.importImage(
          slotIndex: 2,
          originalFileName: '2.png',
          bytes: validPngBytes,
        );
        await service.importImage(
          slotIndex: 3,
          originalFileName: '3.png',
          bytes: validPngBytes,
        );
        await service.importImage(
          slotIndex: 1,
          originalFileName: '4.png',
          bytes: validPngBytes,
        );

        expect(service.cachedEntryCountForTesting, equals(3));
        // Evicted from cache, still readable from SQLite BLOB table
        expect(
          await service.readImageBytes(s1.storedPath),
          equals(validPngBytes),
        );
      },
    );
  });
}
