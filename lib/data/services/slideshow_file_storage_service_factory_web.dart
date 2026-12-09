import 'package:miqotul_khoir_tv/data/datasources/database_helper.dart';
import 'package:miqotul_khoir_tv/data/services/slideshow_file_storage_service_web_impl.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';

/// Creates the Web SQLite BLOB [SlideshowFileStorageService].
SlideshowFileStorageService createSlideshowFileStorageService(
  DatabaseHelper dbHelper,
) {
  return SlideshowFileStorageServiceWebImpl(dbHelper);
}
