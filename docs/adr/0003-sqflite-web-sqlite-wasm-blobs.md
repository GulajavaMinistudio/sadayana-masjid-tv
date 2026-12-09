# 0003 - IndexedDB-Backed SQLite WASM (`sqflite_common_ffi_web`) and Additive v12 Slideshow BLOB Storage

**Date:** 2026-12-08  
**Status:** Accepted  

## Context
Miqotul Khoir TV stores all settings, 514 seeded Indonesian cities, slideshow metadata, and imam schedules in SQLite (`DatabaseHelper`, 6 local data sources, and 6 repository implementations). For the Flutter Web PWA target, duplicating the entire SQLite data layer behind browser-specific IndexedDB/key-value adapters (`idb_shim`) would create divergent query behavior across Android TV and Web. Additionally, browser security sandboxes prevent storing uploaded Slideshow Announcement images in filesystem paths via `path_provider` and `dart:io`.

## Decision
- Adopt `sqflite_common_ffi_web` on Web (using `web/sqlite3.wasm` and `web/sqflite_sw.js` backed by IndexedDB) so all 6 SQLite data sources and repositories share a single SQL implementation across Android TV, Desktop, and Web (`CON-002`).
- Use a platform-aware database path in `DatabaseHelper` (`getDatabasesPath()` on IO vs. `'miqotul_khoir.db'` on Web) and wrap browser storage blocks (`SecurityError` / IndexedDB unavailability) as pure-Dart `WebStorageUnavailableException` for recovery UI in `SplashPage`.
- Increment the schema from v11 to v12 with one additive table, `slideshow_image_blobs (stored_key TEXT PRIMARY KEY, bytes BLOB NOT NULL, updated_at TEXT NOT NULL)`, consumed exclusively on Web by `SlideshowFileStorageServiceWebImpl` with an enforced **5 MB (`5,242,880` bytes)** per-slot cap (`D-003`) and a bounded 3-slot in-memory byte cache.

## Consequences
- Zero SQL query drift between Android TV and Web; existing Android TV v11 installations upgrade cleanly via an empty additive table with zero impact on existing filesystem-backed slideshows.
- Static hosting requires serving `sqlite3.wasm` and `sqflite_sw.js` alongside the app bundle under the target `<base href>` without COOP/COEP headers (`VO-001`), and browser users are notified (`REQ-009`) that clearing site data resets local browser storage.
