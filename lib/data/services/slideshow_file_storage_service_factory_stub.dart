import 'package:miqotul_khoir_tv/data/datasources/database_helper.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';

/// Fallback factory when neither `dart:io` nor `dart:js_interop` is available.
SlideshowFileStorageService createSlideshowFileStorageService(
  DatabaseHelper dbHelper,
) {
  throw UnsupportedError(
    'SlideshowFileStorageService is not supported on this platform.',
  );
}
