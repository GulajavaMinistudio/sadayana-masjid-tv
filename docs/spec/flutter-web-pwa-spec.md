---
title: "Flutter Web Offline-First PWA Support (GitHub Pages Project Site)"
version: "1.4.0"
date_created: "2026-12-07"
last_updated: "2026-12-08"
status: "Revised"
discovery_ref: "docs/discovery/flutter-web-pwa-discovery.md"
tags: ["polya", "spec", "clean-architecture", "flutter-web", "pwa", "github-pages"]
---
<!-- markdownlint-disable -->

# Technical Specification: Flutter Web Offline-First PWA Support (GitHub Pages Project Site)

## 1. Pólya Phase 1: Understanding the Problem

### 1.1 The Unknown (Goal & Desired State)

Enable **Miqotul Khoir TV (MKT)** to compile, run, and operate as a **100% client-side, Offline-First Progressive Web App (PWA)** from the existing single Flutter codebase, built locally into a self-contained `build/web/` bundle (`--base-href "/miqotul-khoir-tv-masjid-web/"`) and deployed manually to the dedicated GitHub Pages project-site repository `https://github.com/GulajavaMinistudio/miqotul-khoir-tv-masjid-web` (served at `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`).

A complete and successful solution achieves all of the following:
1. **Full Functional Parity on Web:** All 9 Display State modes (`Standby`, `Pre-Adzan`, `Adzan`, `Iqomah`, `Sholat`, `Slideshow Announcement`, `Imam Schedule`, `Wisdom Quote`, `Midnight Standby`), the 4-step Setup Wizard, and all 15 PIN-protected Settings sections operate identically in modern desktop/mini-PC/TV browsers using keyboard, mouse, or touch.
2. **Single-Source SQLite Persistence on Web:** All 5 existing tables (`settings`, `cities`, `slideshow_images`, `imams`, `imam_schedules`) and 6 SQLite local data sources run unmodified on Web via `sqflite_common_ffi_web` (SQLite WASM + IndexedDB), plus an additive schema v12 blob table for Web Slideshow Announcement image bytes.
3. **Zero `dart:io` / Crashlytics / `path_provider` Leaks in Web Compilation:** All platform-bound dependencies are isolated behind narrow conditional-import seams in `lib/bootstrap/`, `lib/core/platform/`, and `lib/data/` while `lib/domain/` remains 100% pure Dart, `lib/core/` has zero `data`/`domain`/`presentation` imports, and `lib/presentation/` has **0 `dart:io` imports, 0 conditional imports, and 0 `lib/data/` imports**.
4. **Offline-First PWA on GitHub Pages Project Site:** After the first visit over HTTPS, the app boots and runs completely offline via a subpath-safe Service Worker and relative `manifest.json`, without requiring custom HTTP headers (`COOP`/`COEP`).
5. **Browser Kiosk Ergonomics:** Explicit first-interaction audio unlock indicator for browser autoplay restrictions, best-effort Screen Wake Lock integration, and 16:9 aspect-ratio viewport handling.
6. **Zero Android TV Regression:** All existing Android TV behaviors, 562+ unit/widget tests, analyzer floors, and APK build constraints remain intact.

- **Explicit Non-Goals (Out of Scope):**
  - **No Cloud Backend / Multi-Device Sync:** No Firestore, Cloud Storage, remote DKM admin dashboard, user accounts, or cross-device sync (deferred to future Option C).
  - **No GitHub Actions / CI Pipeline:** No `.github/workflows/` files; release builds run locally and `build/web/` is copied manually to `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`.
  - **No Multithreaded Flutter `--wasm` (Skwasm) or OPFS SQLite:** Explicitly excluded because GitHub Pages does not support custom `COOP`/`COEP` HTTP response headers.
  - **No Mobile-Portrait Redesign:** MKT remains a 16:9 landscape signage layout (`1920×1080` design baseline); portrait viewports receive letterboxed scaling + landscape guidance rather than bespoke portrait screens.
  - **No Removal or Degradation of Android TV / Desktop Support:** Existing Android TV and Windows/Linux/macOS desktop runtime behavior must not change.
  - **No PNG Asset Compression in This Milestone (`D-001` / Owner Confirmed):** Optimizing/converting the existing 11.55 MB uncompressed PNGs in `assets/images/` is explicitly deferred to a separate future plan/session so this milestone remains tightly scoped to Web & PWA support.
  - **No Restructuring of Pre-Existing `sqflite_common_ffi` Desktop Dependency (`D-004` / `G3` Owner Confirmed):** `pubspec.yaml:57` (`sqflite_common_ffi: ^2.4.7` under `dependencies:`) MUST remain untouched so Windows release builds continue working; reconciling `EX-005` is explicitly out of scope for this Web PWA milestone.

---

### 1.2 The Data (Inputs, State & Source-Grounded Context)

All existing codebase facts below are verified directly from the repository:

- **Runtime & Toolchain:** Dart SDK `^3.11.0`, Flutter `3.47.6` stable `[VERIFIED: pubspec.yaml:22, docs/ARCHITECTURE.md:31]`.
- **Pure-Dart Domain Core (`lib/domain/`):** 13 Equatable entities (including 9-state sealed `DisplayState`), 2 use cases (`CalculatePrayerTimesUseCase`, `EvaluateDisplayStateUseCase`), 6 repository ports, and 2 service ports (`AudioAlertService`, `SlideshowFileStorageService`) with zero Flutter/SQLite/Firebase/`dart:io` imports `[VERIFIED: docs/ARCHITECTURE.md:123-124,155]`.
- **SQLite Schema v11 (`lib/data/datasources/database_helper.dart:23,391-568`):**
  - `settings` (singleton row `CHECK (id = 1)`, 60+ columns)
  - `cities` (514 seeded Indonesian cities from `assets/data/cities.json`)
  - `slideshow_images` (3 fixed slots `CHECK (slot_index BETWEEN 1 AND 3)`, metadata only: `slot_index`, `file_name`, `stored_path`, `mime_type`, `width`, `height`, `file_size_bytes`, `created_at`, `updated_at`)
  - `imams` (`id`, `name`, `is_active`, `created_at`)
  - `imam_schedules` (`id`, `day_of_week`, `prayer_name`, `imam_id`, `khatib_id`, with `PRAGMA foreign_keys = ON` at `L90`)
- **Verified Web-Ready Code & Plugins:**
  - `.flutter-plugins-dependencies` confirms web implementations already exist for `audioplayers_web`, `firebase_core_web`, `firebase_analytics_web`, `image_picker_for_web` `[VERIFIED: .flutter-plugins-dependencies]`.
  - `lib/data/datasources/wisdom_quote_local_data_source.dart:18` reads `assets/data/wisdom_quotes.json` via `rootBundle.loadString`.
  - `lib/presentation/cubits/slideshow_section/slideshow_section_cubit.dart:199-208` reads selected gallery image bytes via `XFile.readAsBytes()`.
  - `lib/presentation/widgets/focusable_widget.dart:88-113` already combines `Focus` and `GestureDetector(onTap: ...)`.
  - `lib/presentation/pages/main_display_page.dart:97-99` already supports tap/click anywhere to reveal the Settings icon.
  - `lib/presentation/widgets/glassmorphism_card.dart:48,95` already exposes `useBlur` to control `BackdropFilter`.
  - `lib/presentation/pages/settings/settings_menu_page.dart:160-195` already includes a clickable *"Tutup Pengaturan"* exit button.
  - `lib/core/theme/tv_safe_area.dart:46-48` computes 5% padding directly from `MediaQuery.sizeOf(context)`.
  - `lib/data/datasources/database_helper.dart:72-79` `resetSettings()` deletes only the `settings` table and reinserts factory defaults (preserving `cities`, `slideshow_images`, `imams`, and `imam_schedules`).
  - `lib/presentation/widgets/focusable_text_field.dart:60-80,95-105` restores `_containerFocusNode.requestFocus()` on `_textFieldFocusNode` blur (designed for Android TV D-Pad; requires mouse-blur verification on Web so clicking another widget does not have focus stolen back).
  - `lib/presentation/widgets/pin_input_widget.dart:96-107,141-237` combines an ancestor `Focus(onKeyEvent)` digit handler with an `Offstage` hidden `TextField` for Android TV soft keyboards (requires Web single-digit entry verification so clicking the PIN box and typing on a desktop keyboard never double-enters digits).
  - `lib/presentation/cubits/display_state/display_state_cubit.dart:165-170` already provides `onAppResumed()` power/clock recovery logic that re-evaluates `DisplayState` immediately against `DateTime.now()`.
- **Verified Platform Blockers (Must Be Refactored Behind Seams):**
  1. `lib/main.dart:3,10-11,66-69,79-82,84-93,102-104` — unconditional imports of `dart:io`, `sqflite_common_ffi`, `firebase_crashlytics`; unconditional `Platform.*`, `SystemChrome.setPreferredOrientations`, `Firebase.initializeApp`, and `FirebaseCrashlytics.instance`.
  2. `lib/data/datasources/database_helper.dart:6,56-65` — calls `getDatabasesPath()` + `openDatabase(join(dbPath, _databaseName), ...)` assuming a host filesystem path.
  3. `lib/data/services/slideshow_file_storage_service_impl.dart:1,6,67-75,91-94` — uses `dart:io` (`File`, `Directory`) and `path_provider` (`getApplicationDocumentsDirectory()`).
  4. `lib/presentation/pages/main_display/layouts/slideshow_layout.dart:1,77-78`, `lib/presentation/pages/slideshow_preview_page.dart:1,58-59`, `lib/presentation/pages/settings/sections/slideshow_section.dart:1,624-625` — presentation layer directly imports `dart:io` and renders `Image.file(File(image.storedPath))`.
  5. `lib/data/services/audio_alert_service_impl.dart:4,66-72,170-188` — directly calls `FirebaseCrashlytics.instance` (unsupported on Web).
  6. `lib/firebase_options.dart:19-24` — throws `UnsupportedError` when `kIsWeb` is true; no `web/` host directory exists in the repository root.
- **Verified Asset Payload Weights (`assets/`):**
  - `assets/images/mosque_silhouette.png` (6.63 MB), `mktv_icon_large_transparent.png` (2.34 MB), `mktv_icon_large.png` (1.47 MB), `gulajavas-scaled.png` (0.96 MB), `saweria_png_yellow.png` (0.12 MB), `saweria_gulajava.png` (0.03 MB) — totaling **11.55 MB** uncompressed `[VERIFIED: docs/ARCHITECTURE.md:289,333]`.
  - `assets/fonts/Poppins-*.ttf` (5 weights × ~0.15 MB = ~0.75 MB), `assets/sound/alarm_before_adhan_and_iqamah.mp3` (0.49 MB), `assets/data/cities.json` (0.08 MB), `assets/data/wisdom_quotes.json` (<0.01 MB).
- **Verified Deployment Target (User-Confirmed):**
  - Dedicated GitHub Pages repository: `https://github.com/GulajavaMinistudio/miqotul-khoir-tv-masjid-web`
  - Public URL: `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/`
  - Canonical `--base-href`: `"/miqotul-khoir-tv-masjid-web/"`

---

### 1.3 The Condition (Requirements, Constraints & Invariants)

Every requirement and constraint below carries a unique traceability ID for downstream `/to-clarify` and `/to-plan` bindings:

#### Functional Requirements (`REQ-XXX`)

- **REQ-001 (Platform-Safe Application Bootstrap & Web Firebase Analytics `[Discovery §3.1, §6; D-002]`):**
  `lib/main.dart` MUST delegate platform-specific startup (SQLite factory initialization, orientation lock, Firebase initialization, fatal error hook registration, and post-first-frame `app_open` analytics reporting) through a conditional-import `PlatformBootstrap` seam in **`lib/bootstrap/`** so Web boots cleanly without importing `dart:io`, `sqflite_common_ffi`, or `firebase_crashlytics`. On Web (`D-002`), `PlatformBootstrap.startTelemetry()` MUST initialize Firebase Analytics (`mqotulkhoir7` via `DefaultFirebaseOptions.web`) and log `app_open` (`parameters: {'platform': 'web'}`) **strictly off the critical path** (post-first-frame, unawaited, bounded by `kWebTelemetryTimeout = 5s`, all errors caught and logged via `ErrorReportingService`) so offline PWA cold boots never fail or stall.
- **REQ-002 (Web SQLite Persistence via `sqflite_common_ffi_web` `[Discovery §4.2, §5]`):**
  On Web (`dart.library.js_interop`), `DatabaseHelper` MUST initialize and persist the full SQLite database (`miqotul_khoir.db`, schema v12) via `databaseFactoryFfiWeb` backed by browser IndexedDB, reusing all 6 existing SQLite local data sources and `PRAGMA foreign_keys = ON` without filesystem `getDatabasesPath()` calls.
- **REQ-003 (Platform-Agnostic Error Reporting Seam `[Discovery §3.1, §6]`):**
  Extract an `ErrorReportingService` port in `lib/domain/services/error_reporting_service.dart` with an IO adapter (delegating to `FirebaseCrashlytics`) and a Web adapter (structured non-throwing console logging via `debugPrint`), created via `createErrorReportingService()` in `lib/data/services/` and injected into `PlatformBootstrap` and `AudioAlertServiceImpl`.
- **REQ-004 (Cross-Platform Slideshow Image Storage & Rendering Seam `[Discovery §3.1, §5; E2]`):**
  Extend `SlideshowFileStorageService` with `readImageBytes(String storedPath)` and provide a Web implementation (`SlideshowFileStorageServiceWebImpl`) that persists image bytes in the additive SQLite table `slideshow_image_blobs` (keyed by `web_blob://<fileName>`) with a bounded 3-slot in-memory cache (while the IO adapter adds `readImageBytes` via `File.readAsBytes` with an equivalent 3-slot cache). Replace all 3 direct `Image.file(File(...))` usages in `SlideshowLayout`, `SlideshowPreviewPage`, and `SlideshowSection` with a single platform-agnostic presentation widget `StoredSlideshowImage` that loads bytes via `SlideshowFileStorageService.readImageBytes` and renders `Image.memory` (with `gaplessPlayback: true`), yielding **0 `dart:io` imports** in `lib/presentation/`.
- **REQ-005 (Web Host & Offline-First PWA Scaffolding `[Discovery §1.1, §5, §6; G1]`):**
  Create the `web/` host directory containing `web/index.html`, `web/manifest.json` (relative `start_url: "./"`, `scope: "./"`, `display: "fullscreen"` / `"standalone"`, `orientation: "landscape"`), `web/.nojekyll`, `web/sqlite3.wasm`, `web/sqflite_sw.js`, PWA icons, and a subpath-safe Service Worker (`web/sw.js`) that precaches the app shell and bundled assets for 100% offline reload after first visit. **Update Activation Policy (`G1`):** when a newer `sw.js` is published to GitHub Pages, it caches the new release silently in the background and purges obsolete cache keys on `activate`, taking effect on the next manual reload or device reboot — `web/sw.js` and `web/index.html` MUST NOT force-reload an active tab (`window.location.reload()` is forbidden) so live Pre-Adzan/Iqomah/Sholat phases are never interrupted.
- **REQ-006 (Browser Audio Autoplay Unlock & Graceful Playback `[Discovery §1.1, §5]`):**
  Provide a `WebAudioUnlockStatus` capability (managed by `AudioUnlockController`) on Web so that if the browser blocks automatic audio playback before user interaction (`NotAllowedError`), `AudioAlertServiceImpl` never crashes the display loop, and `MainDisplayPage` displays a non-intrusive dismissible/clickable prompt (*"Klik layar untuk mengaktifkan suara alarm"*) when Pre-Adzan or Pre-Iqomah alerts are enabled and audio is not yet unlocked. Any pointer click or keypress unlocks audio and hides the prompt.
- **REQ-007 (Best-Effort Screen Wake Lock & Tab-Visibility Recovery on Web `[Discovery §5]`):**
  Provide a `ScreenWakeLockService` seam (no-op on Android TV where native flags apply; `navigator.wakeLock.request('screen')` via `package:web` on Web) that requests a screen wake lock on active display startup and re-acquires it when `document.visibilityState` returns to `'visible'` — while also invoking `DisplayStateCubit.onAppResumed()` `[VERIFIED: display_state_cubit.dart:165-170]` so the 1-second display loop snaps immediately to real time after any browser background-tab timer throttling. Silently degrades if the browser does not support the Wake Lock API.
- **REQ-008 (16:9 Viewport Containment, Split Frame/Overlay & Portrait Guidance on Web `[Discovery §1.1, §5; E3]`):**
  On Web, split viewport management cleanly across the `MaterialApp` boundary so `Directionality`, `Theme`, and `MediaQuery` never crash:
  1. **Outer `WebViewportFrame` (outside `ScreenUtilInit` & `MaterialApp`):** reads physical/logical window size via `MediaQueryData.fromView(View.of(context))`, wraps in `Directionality(textDirection: TextDirection.ltr)` + `LayoutBuilder` (rendering **zero UI text**), computes the largest centered `16:9` box, and injects `MediaQuery(data: baseData.copyWith(size: boxSize))` into `ScreenUtilInit` → `MaterialApp` so both `ScreenUtilInit` (`1920×1080` baseline) and `TVSafeArea` (`MediaQuery.sizeOf(context) * 0.05` `[VERIFIED: tv_safe_area.dart:46-48]`) compute exact `16:9` proportions on ultrawide, 16:10, 4:3, and portrait screens. Transparent pass-through on IO.
  2. **Inner `WebPortraitGuidanceOverlay` (mounted inside `MaterialApp.builder`):** where `Theme`, `Directionality`, and `Overlay` exist, inspects raw window aspect ratio (`View.of(context).physicalSize`) and renders a non-blocking dismissible Indonesian banner recommending landscape/fullscreen orientation whenever `rawWidth < rawHeight`.
  3. **Web Fullscreen Toggle:** expose a best-effort Web-only Fullscreen toggle icon (via `FullscreenService`) alongside the auto-hiding Settings icon on `MainDisplayPage` when `FullscreenService.isSupported == true`.
- **REQ-009 (Web Local-Storage Volatility Notice `[Discovery §1.1]`):**
  On Web only, display a concise informational notice in the Setup Wizard (`WelcomeStep` or `PreviewStep`) and Settings (`ResetSection` / `AboutSection`) informing DKM administrators that settings and Slideshow Announcement images are stored locally in this browser profile and will be cleared if browser site data is wiped.
- **REQ-010 (Repeatable Local Build & Kiosk Runbook for Dedicated GitHub Pages Repo `[Discovery §1.1, §5, §6]`):**
  Document and verify a single reproducible local release build command targeting `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` (`flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`) producing a self-contained `build/web/` directory (including `.nojekyll`, `sqlite3.wasm`, `sqflite_sw.js` generated via `dart run sqflite_common_ffi_web:setup`, `manifest.json`, and `sw.js`) ready to copy cleanly into `GulajavaMinistudio/miqotul-khoir-tv-masjid-web`, accompanied by Web Kiosk guidance (including `--autoplay-policy=no-user-gesture-required` for unattended Chromium/Edge kiosk hosts).
- **REQ-011 (Web Mouse, Keyboard & `Escape` Input Ergonomics `[Codebase Audit; G2]`):**
  Ensure:
  1. `FocusableTextField` (`[VERIFIED: focusable_text_field.dart:60-80]`) does not steal focus back to `_containerFocusNode` on Web when a pointer click intentionally blurs the field to interact with another control or input field;
  2. `PinInputWidget` (`[VERIFIED: pin_input_widget.dart:96-107,141-237]`) records exactly one digit per keypress when clicked and typed with a desktop keyboard on Web (preventing double-entry between the `Offstage` `TextField` and ancestor `Focus` handler);
  3. **Web `Escape` Key Semantics (`G2`):** on Web (`kIsWeb`), pressing `LogicalKeyboardKey.escape` on `MainDisplayPage` (`[VERIFIED: main_display_page.dart:86-92]`) MUST NOT trigger `_openSettings()` (preventing collision when exiting browser Fullscreen; Web opens Settings via `Enter` or pointer click → Gear icon), whereas pressing `LogicalKeyboardKey.escape` on `PinGatePage` or `SettingsMenuPage` pops the route (`Navigator.maybePop()`) back to `MainDisplayPage`. Android TV (`!kIsWeb`) retains 100% identical D-Pad / remote behavior.

#### Constraints & Invariants (`CON-XXX`)

- **CON-001 (Quality Ratchet & Zero Android TV Regression `[ARCHITECTURE.md §8.3; D-004 / G3]`):**
  All existing quality floors MUST NOT regress: `0` analyzer errors, `<= 1` warning, `<= 4` infos, `>= 562` passing tests (`flutter test --reporter=expanded`), `0` `TODO`/`FIXME` in `lib/`, `0` domain purity violations, `0` `lib/core/` upward-import violations (`docs/ARCHITECTURE.md:215`), `0` `presentation → data` or `presentation → dart:io` import violations, and `0` `data → presentation` import violations. Per `G3` (Owner Confirmed), `pubspec.yaml:57` (`sqflite_common_ffi` in `dependencies:`) MUST remain untouched to preserve Windows release builds; Phase 3 MUST record the measured arm64 release APK baseline on current `HEAD` *before* adding Web dependencies (`VO-003`), and adding `sqflite_common_ffi_web` + `web` MUST contribute **0 newly bundled native libraries** and **<= 0 bytes net APK size regression** attributable to Web dependencies relative to `HEAD`.
- **CON-002 (GitHub Pages Header-Free Compatibility):**
  The production Web bundle MUST run completely without `Cross-Origin-Opener-Policy` (`COOP`) or `Cross-Origin-Embedder-Policy` (`COEP`) HTTP headers (no `SharedArrayBuffer` requirement). Build target MUST be CanvasKit JS (`flutter build web --release`), not multithreaded `--wasm`.
- **CON-003 (Subpath Path Resolution & Flutter Web Asset Prefix Invariant):**
  Zero hardcoded root-absolute asset/worker/manifest paths (e.g., `/sqlite3.wasm`, `/manifest.json`, `/assets/...`) may exist in `web/` or Dart Web code. Every resource URL MUST resolve relative to `<base href="/miqotul-khoir-tv-masjid-web/">` or `./`. Furthermore, `web/sw.js` precaching MUST account for Flutter Web's actual `build/web/` asset layout (`./assets/assets/data/cities.json`, `./assets/assets/data/wisdom_quotes.json`, `./assets/assets/sound/alarm_before_adhan_and_iqamah.mp3`, `./assets/assets/fonts/Poppins-*.ttf`, `./assets/assets/images/*`, `./assets/AssetManifest.bin.json`, `./assets/FontManifest.json`, plus `./sqlite3.wasm` and `./sqflite_sw.js`).
- **CON-004 (Web Slideshow Upload Payload & Security Guard `[D-003 — Owner Confirmed]`):**
  Retain the existing extension whitelist (`jpg`, `jpeg`, `png`, `webp`) and `ui.instantiateImageCodec` validation `[VERIFIED: slideshow_file_storage_service_impl.dart:26,55]`. Enforce a confirmed hard per-slot file size ceiling on Web (`MAX_WEB_SLIDESHOW_BYTES = 5 * 1024 * 1024` = **5,242,880 bytes / 5 MB** per slot, max 15 MB across 3 slots) to prevent IndexedDB quota exhaustion and OOM tab crashes, rejecting `> 5,242,880` bytes with `SlideshowStorageException(code: SlideshowStorageErrorCode.fileTooLarge)`.
- **CON-005 (Clean Architecture Dependency Rule `INV-001`–`INV-004` & `lib/core/` Purity `[E1, E2]`):**
  - `lib/domain/` MUST remain 100% pure Dart (zero Flutter, `dart:io`, `dart:js_interop`, `package:web`, SQLite, or Firebase imports).
  - `lib/core/` MUST contain zero imports of `lib/domain/`, `lib/data/`, or `lib/presentation/` (`docs/ARCHITECTURE.md:215`); `dart:js_interop` / `package:web` are allowed ONLY inside `lib/core/platform/*_web.dart`.
  - `lib/presentation/` MUST contain **0 `dart:io` imports, 0 conditional imports, and 0 `lib/data/` imports**.
  - Conditional imports (`if (dart.library.io)` / `if (dart.library.js_interop)`) are permitted ONLY in `lib/bootstrap/`, `lib/core/platform/`, and `lib/data/services/`. Only `lib/main.dart` may import `lib/bootstrap/`.
- **CON-006 (Async Lifecycle & Timer Symmetry `INV-005`, `INV-009`):**
  Every Web event listener (`visibilitychange`, pointer/key audio-unlock listeners) and Wake Lock sentinel MUST be cleanly released in `dispose()` / `close()`; every post-`await` Cubit `emit()` MUST retain `if (isClosed) return;`.
- **CON-007 (Offline-First Runtime & First-Load Asset Policy `[D-001, D-002]`):**
  The Web release bundle MUST never fetch Google Fonts or runtime UI assets from external origins (`GoogleFonts.config.allowRuntimeFetching = false` remains enforced, `INV-006`). Firebase Web Analytics (`D-002`) is strictly **best-effort, non-blocking, and off the critical path** (identical to Android TV's monitoring contract `[VERIFIED: docs/ARCHITECTURE.md:35,160]`). Because PNG asset compression (`assets/images/`, 11.55 MB) is deferred to a separate milestone (`D-001`), first-visit download is accepted at **~15–18 MB**, with subsequent offline reloads served instantly (`< 3s`) from Service Worker Cache Storage.

---

### 1.4 Condition Sanity Check & Completeness Audit (Pólya, p. 7, 33)

- **Is the condition sufficient to determine the unknown?** **Yes.** Every blocker identified in the codebase scan (`main.dart`, `DatabaseHelper`, `SlideshowFileStorageService`, 3 `Image.file` widgets, `AudioAlertServiceImpl`, missing `web/` host, `firebase_options.dart`) is mapped to an explicit `REQ-XXX`, conditional-import contract, and verification criterion (`AC-XXX`).
- **Is it insufficient?** **No.** All 5 former `[ASSUMPTION-001]`..`[ASSUMPTION-005]`, 2 `[CLARIFICATION-001]`..`[CLARIFICATION-002]`, and 3 grilling tensions (`G1`–`G3`) have been closed and recorded in Section 3 (`D-001`..`D-008`), with 3 empirical verification obligations (`VO-001`..`VO-003`) scheduled for `/to-plan`.
- **Is it redundant or contradictory?** Checked and resolved (including all Iteration 1 Audit Findings C1a, C1b, C2):
  - *`lib/core/` Purity (`E1`):* `PlatformBootstrap` now lives in `lib/bootstrap/` (Composition Root tier), preserving `lib/core/` as Flutter-only with zero `domain`/`data`/`presentation` imports.
  - *`CON-005` vs. §7 `dart:io` Purity (`E2`):* `StoredSlideshowImage` uses `SlideshowFileStorageService.readImageBytes` + `Image.memory` across all platforms, keeping `lib/presentation/` at a strict **0 `dart:io` imports**.
  - *`REQ-008` `MaterialApp` Nesting (`E3`):* Split into outer `WebViewportFrame` (zero UI text, `MediaQueryData.fromView`) and inner `WebPortraitGuidanceOverlay` (inside `MaterialApp.builder`).
  - *`REQ-004` Schema v12 vs. `CON-001` (zero Android TV regression):* Schema v12 is strictly additive (`CREATE TABLE IF NOT EXISTS slideshow_image_blobs ...`), takes 0 bytes of row data on Android TV, and follows the existing `if (oldVersion < N)` migration chain in `database_helper.dart:111-306`.
  - *`REQ-006` (Web audio unlock prompt) vs. Android TV clean kiosk screen:* Prompt is strictly gated on `kIsWeb` and `WebAudioUnlockStatus.locked` when at least one alert toggle is ON; Android TV always resolves to `WebAudioUnlockStatus.notRequired` and renders zero additional UI.
- **Did you use ALL the data?** **Yes.** All 5 tables, all 6 SQLite data sources, `WisdomQuoteLocalDataSource`, `SlideshowSectionCubit`'s `XFile.readAsBytes()`, `GlassmorphismCard.useBlur`, `FocusableWidget`, `FocusableTextField`, `PinInputWidget`, `TVSafeArea`, `MainDisplayPage`, `PinGatePage`, `SettingsMenuPage`, `AppVersion`, `DefaultFirebaseOptions.web` (`mqotulkhoir7`), and the exact GitHub Pages URL `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/` are accounted for.
- **Did you use the WHOLE condition?** **Yes.** Every `REQ-001`..`REQ-011` and `CON-001`..`CON-007` maps to Acceptance Criteria (`AC-001`..`AC-014`) in Section 6 and verification tests in Section 7.

#### Discovery-to-Spec Traceability Matrix (`docs/discovery/flutter-web-pwa-discovery.md`)

| Discovery Item | Discovery Ref | Mapped Spec Requirement(s) & Verification |
| :--- | :---: | :--- |
| Hard Blocker #1: `main.dart` (`dart:io`, `Platform.*`, `SystemChrome`, Firebase/Crashlytics) | §3.1 (1) | `REQ-001`, `REQ-003`, `CON-005` → `AC-001`, `AC-003`, `AC-014` |
| Hard Blocker #2: `DatabaseHelper` SQLite (`sqflite_common_ffi_web`, schema v11→v12) | §3.1 (2), §4.2 | `REQ-002`, `CON-002` → `AC-002`, `AC-011` |
| Hard Blocker #3: `SlideshowFileStorageService` + 3 `Image.file` presentation leaks | §3.1 (3) | `REQ-004`, `CON-004`, `CON-005` → `AC-004`, `AC-005` |
| Hard Blocker #4: `AudioAlertServiceImpl` Crashlytics coupling | §3.1 (4) | `REQ-003` → `AC-003` |
| Hard Blocker #5: Missing `web/` host + `firebase_options.dart` Web throw | §3.1 (5) | `REQ-001`, `REQ-005`, `D-002` → `AC-001`, `AC-006`, `AC-014` |
| Spike #1: `sqflite_common_ffi_web` on `/miqotul-khoir-tv-masjid-web/` without COOP/COEP | §5 (1) | `REQ-002`, `CON-002`, `CON-003`, `VO-001` → `AC-002` |
| Spike #2: Flutter `3.47.6` PWA Service Worker offline reload & cache invalidation | §5 (2) | `REQ-005`, `CON-003`, `D-005`, `VO-002` → `AC-006` |
| Spike #3: Web Slideshow storage (`slideshow_image_blobs`) + `Image.memory` rendering | §5 (3) | `REQ-004`, `CON-004`, `D-003` → `AC-004`, `AC-005` |
| Spike #4: Autoplay unlock, Wake Lock, 16:9 viewport scaling & portrait guidance | §5 (4) | `REQ-006`, `REQ-007`, `REQ-008` → `AC-007`, `AC-008`, `AC-009` |
| Local build → manual copy to `GulajavaMinistudio/miqotul-khoir-tv-masjid-web` (zero CI) | §1.1, §3.2, §6 | `REQ-010`, `CON-003`, §4.5 → `AC-001`, `AC-006` |
| Pre-existing debt: 11.55 MB PNG assets (deferred `D-001`) & `pubspec.yaml:57` `EX-005` audit (`D-004`) | §1.1, §3.1, §5.1 | §1.1 Non-Goals, `CON-001`, `CON-007`, `VO-003` → `AC-012` |

---

### 1.5 Indirect Proof & Negative Invariant Analysis (Pólya, p. 162–171)

*Assume the negation of each invariant (Reductio ad Absurdum) to verify fail-fast defensive barriers:*

1. **Negative Hypothesis 1 — `dart:io` Leak During Web Compilation:**
   - *Assume Violation:* Any file reachable from `lib/main.dart` on Web transitively imports `dart:io`, `path_provider`, `sqflite_common_ffi`, or `firebase_crashlytics`.
   - *Contradiction & Safe Rejection:* `flutter build web --release` fails compilation or throws `UnsupportedError` on startup. **Barrier:** Every platform-bound dependency sits strictly behind a `*_stub.dart` / `*_io.dart` / `*_web.dart` conditional-import triad verified by both `flutter build web --release` and a static import-graph test.
2. **Negative Hypothesis 2 — Browser Autoplay Rejects Alarm Sound Unhandled:**
   - *Assume Violation:* Browser throws DOM `NotAllowedError` when `AudioAlertServiceImpl.playAlert()` fires during `Pre-Adzan` or `Iqomah` before any user click.
   - *Contradiction & Safe Rejection:* Without catching & classifying autoplay errors, the display tick loop or unhandled async handler could fail or silently leave DKM unaware alerts are muted. **Barrier:** `AudioAlertServiceImpl` catches all playback errors, reports via `ErrorReportingService` (console on Web, never Crashlytics crash), emits/preserves `WebAudioUnlockStatus.locked`, and leaves the 1-second `DisplayStateCubit` tick loop completely uninterrupted.
3. **Negative Hypothesis 3 — Oversized or Corrupt Image Uploaded to Web Slideshow:**
   - *Assume Violation:* Operator uploads a 25 MB BMP/RAW or corrupted `.jpg` file on Web, risking IndexedDB quota exhaustion or canvas decode crash.
   - *Contradiction & Safe Rejection:* `SlideshowFileStorageServiceWebImpl.importImage()` validates extension whitelist (`jpg`, `jpeg`, `png`, `webp`), checks `bytes.length <= 5 MB` (typed `SlideshowStorageException(code: fileTooLarge)`), and decodes via `ui.instantiateImageCodec(bytes)` **before** writing any row to `slideshow_image_blobs` or `slideshow_images`. Failed imports leave existing slot data untouched.
4. **Negative Hypothesis 4 — Subpath Root-Leak Breaks Worker or Offline Reload on GitHub Pages:**
   - *Assume Violation:* `sw.js`, `sqflite_sw.js`, `sqlite3.wasm`, or `manifest.json` resolves against `https://gulajavaministudio.github.io/sqlite3.wasm` instead of `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/sqlite3.wasm`.
   - *Contradiction & Safe Rejection:* HTTP 404 prevents SQLite initialization and PWA install/offline caching. **Barrier:** Enforce relative `./` URLs in `web/index.html`, `web/manifest.json`, `web/sw.js`, and `sqflite_common_ffi_web` options, verified via subpath static-server check at `/miqotul-khoir-tv-masjid-web/`.
5. **Negative Hypothesis 5 — Browser Does Not Support Wake Lock or IndexedDB Is Blocked (Private/Incognito Mode):**
   - *Assume Violation:* A restricted TV browser or strict Private Mode blocks `navigator.wakeLock` or throws `SecurityError`/`QuotaExceededError` on IndexedDB open.
   - *Contradiction & Safe Rejection:* `ScreenWakeLockServiceWeb` catches all JS interop errors and degrades silently (display still works). If IndexedDB initialization fails during `DatabaseHelper.database`, the bootstrap catches the typed `WebStorageUnavailableException` and renders a clear, actionable Indonesian error state (`Error` UI state in §4.3) advising the user to disable Incognito/Private browsing or enable site storage, rather than hanging on an infinite splash spinner.

---

## 2. Ubiquitous Language & Domain Glossary (`CONTEXT.md`)

*All mosque domain terminology in this specification strictly follows [`CONTEXT.md`](../../CONTEXT.md):*

- **Adzan:** The call to prayer marking the start of a prayer time; the signage dedicates a full-screen phase to it.  
  _Avoid_: Azan, Adhan
- **Iqomah:** The countdown interval between the Adzan and the start of the congregational prayer.  
  _Avoid_: Iqamah, Iqama
- **Pre-Adzan:** The countdown window shortly before a prayer time, used to highlight the upcoming prayer.  
  _Avoid_: pre-adhan
- **Sholat:** The congregational prayer phase the signage commits to, shown as a darkened silent screen.  
  _Avoid_: salat, salat prayer
- **Ihtiyat:** A conservative safety margin (default +2 minutes) applied to calculated prayer times so worship begins after the astronomical event.  
  _Avoid_: time correction, offset
- **Display State:** One of the nine automatic screen modes the signage can show at any moment.  
  _Avoid_: screen mode, layout
- **Standby:** The default resting screen: clock, dates, prayer schedule, Treasury summary, and Running Text.  
  _Avoid_: idle screen
- **Slideshow Announcement:** The periodic full-screen rotation of announcement images from up to three configured slots.  
  _Avoid_: carousel, banner rotation
- **Imam Schedule:** The weekly rota assigning an imam — and on Jum'at a khatib — to each congregational prayer.  
  _Avoid_: imam board
- **Wisdom Quote:** A Quran verse or hadith shown as a periodic full-screen reflection.  
  _Avoid_: quote rotation
- **Midnight Standby:** The scheduled night power-saving screen with a dimmed clock and anti burn-in drift.  
  _Avoid_: sleep mode, night mode
- **Running Text:** The scrolling message displayed along the bottom edge of the screen.  
  _Avoid_: ticker, marquee
- **Treasury:** The optional cash summary (balance, income, expense) displayed on the Standby screen.  
  _Avoid_: cash widget
- **DKM:** The mosque management board (Dewan Kemakmuran Masjid) that operates the signage.  
  _Avoid_: mosque committee

---

## 3. Assumptions & Open Clarifications

> [!NOTE]
> **All provisional assumptions, clarifications, and grilling tensions are CLOSED in v1.4.0** per [`docs/audit/flutter-web-pwa-spec-clarification.md`](../audit/flutter-web-pwa-spec-clarification.md) (Review Iterations 1 & 2) and [`docs/audit/flutter-web-pwa-spec-decisions.md`](../audit/flutter-web-pwa-spec-decisions.md) (`G1`–`G3`). Zero open `[ASSUMPTION-XXX]` or `[CLARIFICATION-XXX]` tags remain. The original IDs are retained below as resolved decision records for bidirectional traceability.

### 3.1 Resolved Decision Register

| Former ID | Decision ID | Topic | Resolution | Authority | Spec Anchors |
| :--- | :---: | :--- | :--- | :---: | :--- |
| `[ASSUMPTION-005]` | `D-001` | PNG asset compression (`assets/images/`, 11.55 MB) | **Deferred** to a separate plan/session; moved to §1.1 Explicit Non-Goals. First-load budget reflects unoptimized assets. | Owner (Option B) | §1.1 Non-Goals, `CON-007` |
| `[ASSUMPTION-001]` | `D-002` | Firebase on Web (`mqotulkhoir7`) | **Firebase Analytics ENABLED on Web** via `DefaultFirebaseOptions.web` (`flutterfire configure`), executed strictly off the critical path (post-first-frame, unawaited, `kWebTelemetryTimeout = 5s`, all errors swallowed). Crashlytics remains IO-only. | Owner (Option B) | `REQ-001`, `CON-007`, §4.1 #2, §4.4, §4.5 step 0, `AC-014` |
| `[ASSUMPTION-004]` | `D-003` | Web Slideshow Announcement per-slot ceiling | **`5 MB` (`5,242,880` bytes) per slot**, max `15 MB` across 3 slots; `> 5,242,880` bytes rejected with `SlideshowStorageException(fileTooLarge)`. | Owner (Option A) | `CON-004`, `AC-005` |
| `[ASSUMPTION-002]` / `G3` | `D-004` | `pubspec.yaml:57` `sqflite_common_ffi` placement vs. `EX-005` | **Leave `sqflite_common_ffi` in `dependencies:` untouched** (preserves Windows release builds). Record arm64 release APK size on current `HEAD` before Slice 1 (`VO-003`); adding `sqflite_common_ffi_web` + `web` MUST add **<= 0 bytes** of native libraries relative to `HEAD`. | Owner (`G3` Option B) | §1.1 Non-Goals, `CON-001`, `AC-012`, `VO-003` |
| `[ASSUMPTION-003]` / `G1` | `D-005` | Flutter `3.47.6` PWA Service Worker & Update Policy | Build with `--pwa-strategy=none`; register custom subpath-safe `web/sw.js` precaching `CON-003` assets with a release-stamped cache key. Updates precache silently in background and activate on next reload/restart (**zero** forced `window.location.reload()`). | Owner (`G1` Option A) | `REQ-005`, `CON-003`, `AC-006`, `VO-002` |
| `[CLARIFICATION-001]` | `D-006` | `AboutSection` version copy on Web | Identical `AppVersion.displayName` on Android TV and Web (no platform suffix) — preserves `test/analysis/app_version_consistency_test.dart`. | Auto-resolved | `AC-012` |
| `[CLARIFICATION-002]` | `D-007` | `GlassmorphismCard.useBlur` default on Web | Keep `useBlur: true` (visual parity); existing toggle remains available if on-device profiling warrants. | Auto-resolved | `REQ-008` (visual parity) |
| `G2` | `D-008` | Web `Escape` key semantics (`MainDisplayPage`, `PinGatePage`, `SettingsMenuPage`) | On Web (`kIsWeb`), `Escape` on `MainDisplayPage` does NOT open Settings (prevents Fullscreen-exit collision), while `Escape` on `PinGatePage` & `SettingsMenuPage` pops back to `MainDisplayPage`. Android TV unchanged. | Owner (`G2` Option A) | `REQ-011`, `AC-013`, §5 File Map, §6.1 |

### 3.2 Verification Obligations (`VO-XXX`) — Empirical Checks for `/to-plan`

These are **not open decisions**; the design is fixed. They are empirical checks that `/to-plan` MUST schedule in the earliest tracer bullets because their failure would invalidate a fixed decision:

- **`VO-001` (Spike #1 — `D-002` / `REQ-002`):** Confirm `sqflite_common_ffi_web` boots schema v12, seeds 514 cities, enforces `PRAGMA foreign_keys = ON`, and persists across reload under `/miqotul-khoir-tv-masjid-web/` with **no** `COOP`/`COEP` headers. Also confirm that an offline cold boot never waits on the FlutterFire Web SDK (`startTelemetry` times out silently within `kWebTelemetryTimeout`).
- **`VO-002` (Spike #2 — `D-005`):** Load once → DevTools Offline → hard reload → full boot with zero failed critical requests; also verify a simulated cache-version bump precaches cleanly without triggering a forced active-tab reload.
- **`VO-003` (`D-004` / `G3`):** Record the arm64 release APK size on `HEAD` before Slice 1 (leaving `pubspec.yaml:57` `sqflite_common_ffi` untouched) and re-measure after adding `sqflite_common_ffi_web` + `web`; the delta attributable to Web dependencies MUST be `<= 0` added native-library bytes.

---

## 4. Setting Up Equations & Expressive Notation (Pólya, p. 134–141)

### Type-Driven Domain & Platform Invariants

Invalid platform states are made unrepresentable at compile time using sealed classes, enums, and conditional-import factory contracts:

- **`WebAudioUnlockStatus` (enum):** `{ notRequired, locked, unlocked }` — Android/Desktop IO always yields `notRequired`; Web transitions strictly `locked → unlocked` upon first user interaction or successful unmuted play.
- **`SlideshowStorageErrorCode` (enum):** `{ unsupportedExtension, invalidImageData, fileTooLarge, storageQuotaExceeded, ioFailure }` — replaces untyped `Exception('...')` strings for deterministic UI handling and testing.
- **`DatabaseOpenConfig` (immutable value object):** Distinguishes filesystem-backed DB paths (`path = join(dbDir, name)`) from Web virtual DB names (`path = 'miqotul_khoir.db'`) via factory constructors so Web can never accidentally call `getDatabasesPath()`.
- **`BootstrapResult` (sealed class):** `BootstrapReady` vs. `BootstrapStorageFailure(String userMessage, Object cause)` — prevents infinite splash hangs when browser storage (IndexedDB) is blocked in strict Incognito mode.

---

### 4.1 Data Transfer Objects (DTOs) & Interfaces (Dart Contracts)

#### 1. `ErrorReportingService` Port (`lib/domain/services/error_reporting_service.dart` — Pure Dart)

```dart
/// Domain-layer port for non-blocking error telemetry.
/// Pure Dart: zero Flutter or Firebase imports (INV-001).
abstract class ErrorReportingService {
  Future<void> setCustomKey(String key, Object value);

  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  });
}
```

#### 2. `PlatformBootstrap` Conditional-Import Seam (`lib/bootstrap/` — Composition Root Tier)

> [!IMPORTANT]
> **Placement rationale (E1 / Finding C1a):** `lib/core/` is restricted to *"Flutter only — no `data`/`domain`/`presentation` imports"* `[VERIFIED: docs/ARCHITECTURE.md:215]`. `PlatformBootstrap` wires domain ports, data adapters, Firebase, and SQLite, so it belongs to the **Composition Root tier** `lib/bootstrap/`, which — exactly like `lib/main.dart` `[VERIFIED: docs/ARCHITECTURE.md:133-134]` — may import every layer. **No layer may import `lib/bootstrap/`; only `lib/main.dart` does.**

```dart
// lib/bootstrap/platform_bootstrap.dart — conditional export barrel
export 'platform_bootstrap_contract.dart';
export 'platform_bootstrap_factory_stub.dart'
    if (dart.library.io) 'platform_bootstrap_factory_io.dart'
    if (dart.library.js_interop) 'platform_bootstrap_factory_web.dart';

// Each factory variant exposes exactly one top-level function:
//   PlatformBootstrap createPlatformBootstrap();
// The stub variant throws UnsupportedError.
```

```dart
// lib/bootstrap/platform_bootstrap_contract.dart

/// Upper bound for non-critical Web telemetry (D-002). Never on the critical path.
const Duration kWebTelemetryTimeout = Duration(seconds: 5);

/// Immutable runtime configuration returned by platform bootstrap.
final class PlatformBootstrapContext {
  final String platformName; // 'android' | 'windows' | 'linux' | 'macos' | 'web'
  final bool isWeb;
  final ErrorReportingService errorReporter;          // lib/domain port
  final ScreenWakeLockService wakeLockService;        // lib/core/platform
  final FullscreenService fullscreenService;          // lib/core/platform
  final AudioUnlockController audioUnlockController;  // lib/core/platform

  const PlatformBootstrapContext({
    required this.platformName,
    required this.isWeb,
    required this.errorReporter,
    required this.wakeLockService,
    required this.fullscreenService,
    required this.audioUnlockController,
  });
}

/// Platform-specific bootstrap contract implemented by IO and Web factories.
abstract class PlatformBootstrap {
  /// CRITICAL PATH — awaited in `main()` BEFORE `runApp`. MUST complete offline.
  /// - IO: desktop `sqfliteFfiInit()` + `databaseFactory = databaseFactoryFfi`
  ///   (Windows/Linux/macOS only), landscape orientation lock,
  ///   `Firebase.initializeApp(options: DefaultFirebaseOptions.android)`,
  ///   Crashlytics `FlutterError.onError` / `PlatformDispatcher.onError` hooks.
  /// - Web: `databaseFactory = databaseFactoryFfiWeb`.
  ///   MUST NOT call `Firebase.initializeApp` (deferred to [startTelemetry]).
  Future<PlatformBootstrapContext> initialize();

  /// NON-CRITICAL — invoked via `unawaited(...)` inside a post-first-frame callback.
  /// MUST NOT throw and MUST NOT delay any frame.
  /// - IO: `FirebaseAnalytics.instance.logAppOpen(parameters: {'platform': Platform.operatingSystem})`.
  /// - Web (D-002): `Firebase.initializeApp(options: DefaultFirebaseOptions.web)
  ///   .timeout(kWebTelemetryTimeout)`, then
  ///   `FirebaseAnalytics.instance.logAppOpen(parameters: {'platform': 'web'})`.
  ///   Any error/timeout (offline, blocked beacon, SDK load failure) is caught
  ///   and forwarded to `errorReporter` (console) — never rethrown.
  Future<void> startTelemetry(PlatformBootstrapContext context);
}
```

#### 3. Extended `SlideshowFileStorageService` Port (`lib/domain/services/slideshow_file_storage_service.dart` — Pure Dart)

```dart
import 'dart:typed_data';
import 'package:miqotul_khoir_tv/domain/entities/slideshow_image.dart';

enum SlideshowStorageErrorCode {
  unsupportedExtension,
  invalidImageData,
  fileTooLarge,
  storageQuotaExceeded,
  ioFailure,
}

final class SlideshowStorageException implements Exception {
  final SlideshowStorageErrorCode code;
  final String message;

  const SlideshowStorageException({
    required this.code,
    required this.message,
  });

  @override
  String toString() => message;
}

abstract class SlideshowFileStorageService {
  /// Imports and persists image bytes for [slotIndex] (1..3).
  /// IO: writes `<appDocDir>/slideshow/slide_slot_{slot}_{ts}.{ext}`.
  /// Web: stores bytes in SQLite `slideshow_image_blobs` with key
  /// `web_blob://slide_slot_{slot}_{ts}.{ext}` and updates 3-slot cache.
  Future<SlideshowImage> importImage({
    required int slotIndex,
    required String originalFileName,
    required Uint8List bytes,
  });

  /// Deletes persisted image by [storedPath]. Idempotent (no-op if absent).
  Future<void> deleteStoredImage(String storedPath);

  /// Reads raw persisted bytes for [storedPath], or returns `null` if missing.
  /// Used by Web renderer (`Image.memory`) and unit verification.
  Future<Uint8List?> readImageBytes(String storedPath);
}
```

#### 4. `StoredSlideshowImage` Presentation Widget (`lib/presentation/widgets/stored_slideshow_image.dart` — Zero `dart:io`, Zero Conditional Imports)

> [!IMPORTANT]
> **E2 / Finding C1b:** A **single, platform-agnostic** widget. It depends only on the domain port `SlideshowFileStorageService.readImageBytes` (already registered as `RepositoryProvider<SlideshowFileStorageService>` `[VERIFIED: lib/main.dart:167-169]`) and renders `Image.memory` on **all** platforms. All `dart:io` access (`File.readAsBytes`) lives in the IO adapter inside `lib/data/services/`. Result: `lib/presentation/` contains **0 `dart:io` imports and 0 conditional imports**, making `CON-005` and §7 mutually consistent.

```dart
class StoredSlideshowImage extends StatefulWidget {
  final String storedPath;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final WidgetBuilder errorBuilder;
  final WidgetBuilder? loadingBuilder; // default: ColoredBox(color: Colors.black)

  const StoredSlideshowImage({
    super.key,
    required this.storedPath,
    required this.fit,
    this.alignment = Alignment.center,
    required this.errorBuilder,
    this.loadingBuilder,
  });
}

// State contract:
// - initState / didUpdateWidget (only when storedPath changes):
//     _bytesFuture = context.read<SlideshowFileStorageService>()
//         .readImageBytes(widget.storedPath);
// - FutureBuilder<Uint8List?>:
//     waiting            → loadingBuilder (or black ColoredBox)
//     error OR null bytes → errorBuilder(context)
//     bytes               → Image.memory(bytes, fit: fit, alignment: alignment,
//                             gaplessPlayback: true,
//                             errorBuilder: (_, _, _) => errorBuilder(context))
// - gaplessPlayback: true prevents a black flash between consecutive slides.
```

- **Memory trade-off (IO):** Reading file bytes into RAM before decoding is equivalent to `Image.file` (which also loads the full file to decode). Both IO and Web adapters keep a bounded **3-entry** byte cache keyed by `storedPath` (one entry per slot), evicted by `deleteStoredImage`.
- **Existing test impact (Floor-Guard Rule 9 — no assertion weakening):** `test/presentation/pages/main_display/layouts/slideshow_layout_test.dart`, `test/presentation/pages/slideshow_preview_page_test.dart`, `test/presentation/pages/settings/sections/slideshow_section_test.dart`, and `test/preview_test.dart` MUST register `RepositoryProvider<SlideshowFileStorageService>` (mock returning `null` → `errorBuilder`). The two assertions that currently target `Image.file` semantics (`slideshow_layout_test.dart:72-80`, `slideshow_preview_page_test.dart:48-53`) MUST be re-targeted to an assertion of equal strength: `find.byType(StoredSlideshowImage)` is present **and** resolves to `Image.memory` when the mock returns bytes, or to `Icons.broken_image_outlined` when it returns `null`.

#### 5. `ScreenWakeLockService`, `FullscreenService` & `AudioUnlockController` (`lib/core/platform/` — Flutter SDK + Browser APIs Only)

> [!NOTE]
> **Allowed imports (preserves `docs/ARCHITECTURE.md:215`):** Flutter SDK everywhere; `dart:js_interop` and `package:web` **only** inside `*_web.dart` variants. **Zero** imports of `lib/domain/`, `lib/data/`, or `lib/presentation/`. Each service ships as `{name}.dart` (contract + conditional export) + `{name}_{stub,io,web}.dart`, and each variant exposes one factory (`createScreenWakeLockService()`, `createFullscreenService()`, `createAudioUnlockController()`).

```dart
abstract class ScreenWakeLockService {
  /// Best-effort screen wake lock acquisition; never throws. Idempotent.
  /// Web: navigator.wakeLock.request('screen'), re-acquired on every
  /// `visibilitychange → 'visible'`, which also invokes [onBecameVisible]
  /// (wired by MainDisplayPage to DisplayStateCubit.onAppResumed — REQ-007).
  /// IO: no-op (Android TV keeps the screen on natively).
  Future<void> enable({VoidCallback? onBecameVisible});

  /// Releases the wake lock sentinel and the visibility listener.
  Future<void> disable();
}

abstract class FullscreenService {
  /// IO: always false. Web: true when `document.fullscreenEnabled`.
  bool get isSupported;

  /// Web: requestFullscreen() / exitFullscreen(); errors swallowed. IO: no-op.
  Future<void> toggle();
}

enum WebAudioUnlockStatus { notRequired, locked, unlocked }

abstract class AudioUnlockController {
  /// IO: constant `notRequired`. Web: starts `locked`.
  ValueListenable<WebAudioUnlockStatus> get status;

  /// Called on any pointer click or key press on Web. Idempotent once unlocked.
  Future<void> markUserGesture();

  /// Called (via the composition-root-injected callback) when playback is
  /// rejected by the browser autoplay policy (`NotAllowedError`).
  void markBlockedByAutoplay();

  void dispose();
}
```

#### 6. Data-Layer Factories & `AudioAlertServiceImpl` Constructor (`lib/data/services/`) — E7 / Finding M2

```dart
// lib/data/services/slideshow_file_storage_service_factory.dart
export 'slideshow_file_storage_service_factory_stub.dart'
    if (dart.library.io) 'slideshow_file_storage_service_factory_io.dart'
    if (dart.library.js_interop) 'slideshow_file_storage_service_factory_web.dart';

// Every variant exposes exactly:
SlideshowFileStorageService createSlideshowFileStorageService(
  DatabaseHelper dbHelper,
);
// - IO:   returns SlideshowFileStorageServiceImpl()
//         (dbHelper unused; adds readImageBytes via File.readAsBytes + 3-entry cache)
// - Web:  returns SlideshowFileStorageServiceWebImpl(dbHelper)
//         (slideshow_image_blobs BLOB + 3-entry cache + 5,242,880-byte cap — CON-004)
// - Stub: throws UnsupportedError
```

```dart
// lib/data/services/error_reporting_service_factory.dart (same triad pattern)
ErrorReportingService createErrorReportingService();
// - IO:  CrashlyticsErrorReporter (delegates to FirebaseCrashlytics.instance)
// - Web: ConsoleErrorReporter (debugPrint, zero PII, never throws)
```

```dart
// lib/data/services/audio_alert_service_impl.dart (UPDATED constructor)
// Imports lib/domain only — never lib/core (keeps lib/data → lib/core free).
AudioAlertServiceImpl({
  required ErrorReportingService errorReporter,
  void Function()? onAutoplayBlocked, // composition root wires this to
                                      // AudioUnlockController.markBlockedByAutoplay
});
```

---

### 4.2 Database Schema / Persistence Models & Migration Strategy

- **Database Version Increment:** `DatabaseHelper._databaseVersion` increments from `11` to `12` `[VERIFIED: lib/data/datasources/database_helper.dart:23]`.
- **Additive Schema v12 Table (`slideshow_image_blobs`):**

```sql
CREATE TABLE IF NOT EXISTS slideshow_image_blobs (
  stored_key TEXT PRIMARY KEY,
  bytes BLOB NOT NULL,
  updated_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
);
```

- **Database Open Path Seam in `DatabaseHelper`:**
  - Replace hardcoded `getDatabasesPath()` + `join(dbPath, _databaseName)` `[VERIFIED: database_helper.dart:56-57]` with a platform-aware path resolver:
    - **IO (Android/Windows/Linux/macOS):** `join(await databaseFactory.getDatabasesPath(), _databaseName)` (preserves exact existing path on Android TV and Desktop).
    - **Web (`kIsWeb`):** `'_databaseName'` (`'miqotul_khoir.db'`) passed directly to `databaseFactory.openDatabase(_databaseName, options: OpenDatabaseOptions(version: _databaseVersion, onConfigure: _onConfigure, onCreate: _onCreate, onUpgrade: _onUpgrade))`.
- **Expand-Migrate-Contract & Backward Compatibility:**
  - `_onCreate` executes all 5 existing tables + `slideshow_image_blobs`.
  - `_onUpgrade` appends `if (oldVersion < 12) { await db.execute('CREATE TABLE IF NOT EXISTS slideshow_image_blobs (...)'); }`.
  - **Android TV Impact:** Existing Android TV installations upgrading from v11 → v12 create an empty table (0 rows, negligible metadata overhead). Existing filesystem paths in `slideshow_images.stored_path` remain 100% untouched and backward compatible.
  - **Lifecycle Symmetry (Pólya Round-Trip Guarantee):** `SlideshowFileStorageServiceWebImpl.importImage` inserts into `slideshow_image_blobs` (keyed by `web_blob://<fileName>`) and caches bytes; `deleteStoredImage(storedPath)` deletes the matching `stored_key` row and evicts the cache entry, matching the exact delete-before-replace sequence in `SlideshowSectionCubit.replaceSlot` and `deleteFromSlot` `[VERIFIED: slideshow_section_cubit.dart:123-126,160-163]`.
  - **Factory Reset Scope Parity (`resetSettings()`):** `DatabaseHelper.resetSettings()` `[VERIFIED: database_helper.dart:72-79]` resets only the `settings` singleton row back to factory defaults (including `is_first_run = 1`, `is_slideshow_enabled = 0`) on both Android TV and Web; `slideshow_images` and `slideshow_image_blobs` remain untouched by `resetSettings()` and are managed explicitly via `SlideshowSectionCubit.deleteFromSlot`, preserving 100% behavioral parity between Android TV and Web.

---

### 4.3 Error Contract, Idempotency & 5 UI States Matrix

#### Typed Error & Recovery Contract

| Error Condition | Typed Error / Code | Platform | Retryable | User-Facing Handling |
| :--- | :--- | :---: | :---: | :--- |
| IndexedDB unavailable / Private Mode blocked | `WebStorageUnavailableException` | Web | Yes (reload after enabling storage) | Full-screen Indonesian recovery screen with reload button; does not hang on Splash |
| Slideshow extension invalid | `SlideshowStorageException(unsupportedExtension)` | Both | No | Shown in `SlideshowSectionState.errorMessage` (`"Format file tidak didukung..."`) |
| Slideshow image > 5 MB on Web | `SlideshowStorageException(fileTooLarge)` | Web | No | Shown in `SlideshowSectionState.errorMessage` (`"Ukuran gambar melebihi batas 5 MB..."`) |
| Corrupt image bytes (codec decode fails) | `SlideshowStorageException(invalidImageData)` | Both | No | Shown in `SlideshowSectionState.errorMessage` without modifying slot metadata |
| Browser autoplay blocks alarm audio | Caught DOM `NotAllowedError` | Web | Yes (on gesture) | Marks `AudioUnlockController.markBlockedByAutoplay()`, displays unlock banner, keeps display tick running |
| Wake Lock unsupported / denied | Swallowed & logged via `ErrorReportingService` | Web | Best-effort | Silent degradation; zero UI interruption |

#### Idempotency Guarantees
- `DatabaseHelper.database`: Idempotent lazy singleton initialization (guarded against concurrent cold-start calls).
- `SlideshowFileStorageService.deleteStoredImage(storedPath)`: Idempotent on both IO (`if (await file.exists())`) and Web (`DELETE FROM slideshow_image_blobs WHERE stored_key = ?`).
- `ScreenWakeLockService.enable()` / `disable()`: Idempotent; repeated `enable()` does not leak duplicate browser wake-lock sentinels or event listeners.
- `AudioUnlockController.markUserGesture()`: Idempotent; once `unlocked`, subsequent clicks are O(1) no-ops.

#### 5 UI States Matrix (Web Boot, Viewport, Audio & Slideshow Surfaces)

| UI State | Web Bootstrap / Splash (`SplashPage`) | `StoredSlideshowImage` (`Image.memory`) | Web Audio Unlock Banner (`MainDisplayPage`) | `WebViewportFrame` + `WebPortraitGuidanceOverlay` |
| :--- | :--- | :--- | :--- | :--- |
| **Loading** | Branded dark splash (`IslamicColors.darkBackground`) + `LinearProgressIndicator` while SQLite WASM boots and seeds `cities.json` (first run). | Subtle dark container (`Colors.black`) while async `readImageBytes` resolves (0ms flicker when served from 3-slot RAM cache). | Not shown until display state loads and alert toggles are known. | Immediate dark background fill (`Colors.black`) before first layout frame. |
| **Empty** | First run (`isFirstRun == true`) routes automatically to 4-step `SetupWizardPage` (with Web local-storage info banner). | `SlideshowSection` renders existing `Icons.image_outlined` empty slot placeholder (`[VERIFIED: slideshow_section.dart:636-642]`). | Hidden when `isPreAdzanAlertEnabled == false && isPreIqomahAlertEnabled == false` or `status != locked`. | N/A (app always renders Splash, Wizard, or MainDisplay). |
| **Error** | If IndexedDB fails to open, renders actionable Indonesian error view (*"Penyimpanan browser tidak tersedia..."*) + *"Coba Muat Ulang"* button (keyboard + click focusable). | Invokes existing `errorBuilder` (`Icons.broken_image_outlined` / *"File gambar tidak ditemukan"*) with zero crash. | If audio play fails due to autoplay, re-displays unlock banner with *"Suara alarm diblokir browser. Klik di sini untuk mengaktifkan."*. | N/A |
| **Partial / Degraded** | Offline reload without network: Service Worker serves cached app shell; `SplashPage` boots directly from local IndexedDB with zero network requests. | If 1 of 3 slots has missing blob bytes while others exist, affected slot shows `errorBuilder` while other slots continue rotating normally. | Display signage runs normally at 100% visual accuracy while audio awaits first gesture; clicking anywhere unlocks audio. | Portrait viewport (`width < height`): renders centered 16:9 letterboxed signage + dismissible subtle banner recommending landscape/fullscreen mode. |
| **Populated** | `isFirstRun == false` reloads `SettingsCubit` and routes to `MainDisplayPage` with full 9-state Display State machine. | Renders `Image.memory(bytes, fit: fit, alignment: alignment)` crisply inside 16:9 thumbnail (`SlideshowSection`) or 1280×720 canvas (`SlideshowLayout`, `SlideshowPreviewPage`). | Banner hidden (`WebAudioUnlockStatus.unlocked`); Pre-Adzan and Pre-Iqomah alarms play normally via `audioplayers_web`. | 16:9 landscape fullscreen renders edge-to-edge at exact `1920×1080` `ScreenUtilInit` proportions; all interactive controls remain both keyboard (`Tab`/Arrows/`Enter`/`Escape`) and pointer (`click`/`tap`) accessible (`>= 48×48` logical px targets). |

---

### 4.4 Observability, Telemetry & SLIs

- **IO (Android TV / Desktop):** Existing `FirebaseCrashlytics` and post-first-frame `FirebaseAnalytics.logAppOpen` behavior is preserved 100% identically behind `CrashlyticsErrorReporter` and `PlatformBootstrapFactoryIo`.
- **Web (Offline-Safe Analytics + Zero-PII Console Diagnostics — `D-002`):**
  - **Analytics (Online Best-Effort):** `PlatformBootstrap.startTelemetry()` runs unawaited after the first frame, calls `Firebase.initializeApp(options: DefaultFirebaseOptions.web).timeout(kWebTelemetryTimeout)` and `FirebaseAnalytics.instance.logAppOpen(parameters: {'platform': 'web'})`. Any failure or timeout when offline is caught and routed to `ConsoleErrorReporter` — zero user-visible errors, zero startup delay.
  - **Error Diagnostics:** `ConsoleErrorReporter` logs structured diagnostic messages via `debugPrint('[MKT-Web][Error] reason=... type=...')` with zero PII and zero mosque PIN hashes (`FirebaseCrashlytics` is strictly IO-only).
  - **Target SLIs (Local Verification Benchmarks):**
    - Offline reload (after initial Service Worker cache warm-up) to interactive `SplashPage` render: **< 3 seconds** on standard desktop/mini-PC browser.
    - Cold IndexedDB SQLite v12 creation + 514-city seed on Web: **< 5 seconds**; warm subsequent startup DB open: **< 500 ms**.
    - Zero uncaught browser console `Error` / `Unhandled Promise Rejection` events during a full Standby → Settings → Slideshow → Preview → Standby cycle.

### 4.5 Local Build & Manual GitHub Pages Release Contract (`REQ-010`)

No GitHub Actions workflow is created in this repository. Releasing a new Web PWA version to `https://github.com/GulajavaMinistudio/miqotul-khoir-tv-masjid-web` follows a deterministic local runbook:

0. **One-Time Firebase Web Registration (`D-002`):**
   ```bash
   flutterfire configure --project=mqotulkhoir7 --platforms=android,web
   ```
   Populates `DefaultFirebaseOptions.web` in `lib/firebase_options.dart` and updates `firebase.json` while keeping `DefaultFirebaseOptions.android` byte-identical.
1. **Sync SQLite Web Worker Assets (when `sqflite_common_ffi_web` version changes):**
   ```bash
   dart run sqflite_common_ffi_web:setup
   ```
   Ensures `web/sqlite3.wasm` and `web/sqflite_sw.js` match the exact resolved package version.
2. **Build Self-Contained Release Bundle:**
   ```bash
   flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"
   ```
   Verifies `build/web/` contains `index.html`, `manifest.json`, `sw.js`, `.nojekyll`, `sqlite3.wasm`, `sqflite_sw.js`, `main.dart.js`, `canvaskit/`, and `assets/`.
3. **Clean Copy to Dedicated GitHub Pages Repo:**
   In the local checkout of `miqotul-khoir-tv-masjid-web`, remove prior build files (strictly preserving `.git/`, `README.md` if any, `CNAME` if custom domain is added later, and `.nojekyll`), copy all contents of `build/web/*`, commit, and push to the Pages publishing branch (`main`).
4. **Unattended Kiosk Browser Launch (Optional DKM Mini-PC / Raspberry Pi Guidance):**
   ```bash
   chromium --kiosk --autoplay-policy=no-user-gesture-required https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/
   ```
   Eliminates the first-gesture audio autoplay barrier after unattended power reboots.

---

## 5. Clean Architecture Seams & Component Boundaries

> [!NOTE]
> **Architectural Pragmatism Check:** **Enterprise Core Domain (Strict 4-Layer Segregation).** MKT's core domain (`lib/domain/`) already enforces zero framework dependencies (`INV-001`–`INV-004`). Web support MUST preserve this architecture strictly by placing all platform branching at the outer Adapter / Framework / Composition Root edges via Dart conditional imports.

```text
COMPOSITION ROOT TIER ── lib/main.dart + lib/bootstrap/                  [E1 / C1a]
  main.dart  : ctx = await createPlatformBootstrap().initialize()     (offline-safe)
               runApp(WebViewportFrame(ScreenUtilInit(MaterialApp(
                 builder: (c, child) => WebPortraitGuidanceOverlay(child)))))
               post-first-frame → unawaited(bootstrap.startTelemetry(ctx))  [D-002]
  bootstrap/ : platform_bootstrap_{contract,factory_stub,factory_io,factory_web}
               may import ALL layers + Firebase + SQLite · imported ONLY by main.dart
        │
        ├──► PRESENTATION ── lib/presentation/                      [E2 / C1b, E3 / C2]
        │      0 dart:io · 0 conditional imports · 0 lib/data imports
        │      StoredSlideshowImage  (Image.memory via domain port, all platforms)
        │      WebViewportFrame · WebPortraitGuidanceOverlay · WebAudioUnlockBanner
        │      6 Cubits (logic unchanged) · may import: lib/domain, lib/core
        │
        ├──► CORE PLATFORM ── lib/core/platform/      (Flutter + package:web only)
        │      screen_wake_lock_service_{stub,io,web}
        │      fullscreen_service_{stub,io,web}
        │      audio_unlock_controller_{stub,io,web}
        │      0 imports of lib/domain · lib/data · lib/presentation
        │
        └──► DATA ADAPTERS ── lib/data/                  (implements domain ports)
               DatabaseHelper v12 (+slideshow_image_blobs, platform path resolver)
               6 SQLite data sources + 6 repo impls (SHARED Android TV + Web)
               error_reporting_service_factory_{stub,io,web}
                 IO: CrashlyticsErrorReporter · Web: ConsoleErrorReporter
               slideshow_file_storage_service_factory_{stub,io,web}
                 IO: SlideshowFileStorageServiceImpl (+readImageBytes)
                 Web: SlideshowFileStorageServiceWebImpl (BLOB, 5 MB cap)
               AudioAlertServiceImpl(errorReporter, onAutoplayBlocked)
               may import: lib/domain only (never lib/core, never lib/presentation)
                        │ implements
                        ▼
DOMAIN CORE ── lib/domain/                              [100% PURE DART · INV-001]
  13 Entities · 2 Use Cases · 6 Repository Ports                     (UNCHANGED)
  Service ports: AudioAlertService · SlideshowFileStorageService (+readImageBytes)
                 ErrorReportingService (NEW)
  Errors:        WebStorageUnavailableException (NEW, pure Dart)

WEB HOST ── web/: index.html · manifest.json · sw.js · .nojekyll · sqlite3.wasm
                  sqflite_sw.js · icons/*
```

### Layer-by-Layer File Map

- **Composition Root Tier (`lib/main.dart` + `lib/bootstrap/` — may import all layers; imported only by `lib/main.dart`) — E1:**
  - `lib/main.dart` *(UPDATED)* — removes `dart:io`, `sqflite_common_ffi`, and `firebase_*` imports; awaits `createPlatformBootstrap().initialize()` before `runApp`; wraps the tree in `WebViewportFrame`; mounts `WebPortraitGuidanceOverlay` via `MaterialApp.builder`; invokes `startTelemetry` unawaited post-first-frame; wires `createErrorReportingService()`, `createSlideshowFileStorageService(dbHelper)`, and `AudioAlertServiceImpl(errorReporter: ..., onAutoplayBlocked: ctx.audioUnlockController.markBlockedByAutoplay)`; registers `RepositoryProvider<ScreenWakeLockService>`, `<FullscreenService>`, and `<AudioUnlockController>`.
  - `lib/bootstrap/platform_bootstrap.dart` *(NEW)* — conditional export barrel.
  - `lib/bootstrap/platform_bootstrap_contract.dart` *(NEW)* — `PlatformBootstrap`, `PlatformBootstrapContext`, `BootstrapResult`, `kWebTelemetryTimeout`.
  - `lib/bootstrap/platform_bootstrap_factory_{stub,io,web}.dart` *(NEW)* — IO: desktop FFI factory, orientation lock, `Firebase.initializeApp(android)`, Crashlytics hooks, `logAppOpen`; Web: `databaseFactory = databaseFactoryFfiWeb`, Firebase Analytics only inside `startTelemetry` (`D-002`).
- **Domain Layer (`lib/domain/` — 100% Pure Dart):**
  - `lib/domain/services/error_reporting_service.dart` *(NEW)* — pure Dart telemetry port.
  - `lib/domain/services/slideshow_file_storage_service.dart` *(EXTENDED)* — add `readImageBytes(String storedPath)` and typed `SlideshowStorageException` / `SlideshowStorageErrorCode`.
  - `lib/domain/errors/web_storage_unavailable_exception.dart` *(NEW)* — pure-Dart typed error thrown by `DatabaseHelper` and caught by `SplashPage`, so presentation never imports `lib/data/` (`INV-002`).
  - All 13 entities, 2 use cases, and 6 repository interfaces remain **unchanged**.
- **Core Platform (`lib/core/platform/` — Flutter SDK + `dart:js_interop`/`package:web` in `*_web.dart` only; zero `domain`/`data`/`presentation` imports, preserving `docs/ARCHITECTURE.md:215`):**
  - `screen_wake_lock_service.dart` + `{stub,io,web}.dart` *(NEW)*.
  - `fullscreen_service.dart` + `{stub,io,web}.dart` *(NEW)*.
  - `audio_unlock_controller.dart` + `{stub,io,web}.dart` *(NEW)* — `WebAudioUnlockStatus` (`notRequired` on IO; `locked`/`unlocked` on Web).
- **Data Adapters (`lib/data/` — imports `lib/domain/` only):**
  - `lib/data/datasources/database_helper.dart` *(UPDATED)* — schema v12 (`slideshow_image_blobs`), platform-aware DB path (`getDatabasesPath()` on IO vs. `'miqotul_khoir.db'` on Web), concurrent init guard, throws `WebStorageUnavailableException` when the Web database cannot open.
  - `lib/data/services/error_reporting_service_factory.dart` + `{stub,io,web}.dart` *(NEW)* — `ErrorReportingService createErrorReportingService()`.
  - `lib/data/services/slideshow_file_storage_service_factory.dart` + `{stub,io,web}.dart` *(NEW)* — signature in §4.1 #6.
  - `lib/data/services/slideshow_file_storage_service_impl.dart` *(UPDATED)* — IO `readImageBytes` via `File.readAsBytes` + 3-entry cache.
  - `lib/data/services/slideshow_file_storage_service_web_impl.dart` *(NEW)* — `slideshow_image_blobs` BLOB storage + 3-entry cache + `5,242,880`-byte cap.
  - `lib/data/services/audio_alert_service_impl.dart` *(UPDATED)* — removes direct `firebase_crashlytics` import; constructor per §4.1 #6.
- **Presentation Layer (`lib/presentation/` — 0 `dart:io`, 0 conditional imports, 0 `lib/data/` imports) — E2 / E3:**
  - `lib/presentation/widgets/stored_slideshow_image.dart` *(NEW, single file)* — §4.1 #4.
  - `lib/presentation/pages/main_display/layouts/slideshow_layout.dart`, `lib/presentation/pages/slideshow_preview_page.dart`, `lib/presentation/pages/settings/sections/slideshow_section.dart` *(UPDATED)* — delete `import 'dart:io'` and `Image.file(File(...))`; use `StoredSlideshowImage`.
  - `lib/presentation/widgets/web_viewport_frame.dart` *(NEW)* — outer 16:9 frame (no text, no theme dependency); transparent pass-through on IO.
  - `lib/presentation/widgets/web_portrait_guidance_overlay.dart` *(NEW)* — dismissible portrait banner mounted inside `MaterialApp.builder`; renders nothing on IO.
  - `lib/presentation/widgets/web_audio_unlock_banner.dart` *(NEW)* — unlock prompt when `kIsWeb` + alert enabled + `WebAudioUnlockStatus.locked`.
  - `lib/presentation/pages/main_display_page.dart` *(UPDATED)* — Web-only Fullscreen icon (shown when `FullscreenService.isSupported`), `ScreenWakeLockService.enable(onBecameVisible: displayStateCubit.onAppResumed)`, audio unlock banner, gesture forwarding to `AudioUnlockController.markUserGesture()`, and `kIsWeb` guard excluding `Escape` from `_openSettings()` (`D-008` / `G2`).
  - `lib/presentation/pages/settings/pin_gate_page.dart` & `lib/presentation/pages/settings/settings_menu_page.dart` *(UPDATED)* — on Web (`kIsWeb`), bind `LogicalKeyboardKey.escape` to `Navigator.maybePop()` (`D-008` / `G2`).
  - `lib/presentation/pages/splash_page.dart` *(UPDATED)* — catches `WebStorageUnavailableException` and renders an actionable retry UI.
  - `lib/presentation/pages/setup_wizard/steps/welcome_step.dart` & `lib/presentation/pages/settings/sections/reset_section.dart` *(UPDATED)* — Web-only local-storage notice.
  - `lib/presentation/widgets/focusable_text_field.dart` & `lib/presentation/widgets/pin_input_widget.dart` *(UPDATED)* — Web pointer/keyboard ergonomics (`REQ-011`).
- **Configuration & Documentation:**
  - `lib/firebase_options.dart` *(REGENERATED via `flutterfire configure`)* — adds `DefaultFirebaseOptions.web`; existing Android options remain byte-identical (`D-002`).
  - `firebase.json` *(UPDATED by `flutterfire configure`)* — adds the Web app entry.
  - `pubspec.yaml` *(UPDATED)* — add `sqflite_common_ffi_web` and `web`; leave `sqflite_common_ffi` in `dependencies:` untouched (`D-004` / `G3`).
  - `docs/ARCHITECTURE.md` *(UPDATED during `/to-code`)* — add a `lib/bootstrap/` row to §6.2 and extend the §4.1 composition-root bullet.
- **Existing Tests Updated (assertion strength preserved — Floor-Guard Rule 9):**
  - `slideshow_layout_test.dart`, `slideshow_preview_page_test.dart`, `slideshow_section_test.dart`, `preview_test.dart` — register `RepositoryProvider<SlideshowFileStorageService>`; re-target `Image.file` assertions per §4.1 #4.
  - Every test constructing `AudioAlertServiceImpl()` directly — pass a mock `ErrorReportingService`.
- **Web Host Layer (`web/`):**
  - `web/index.html`, `web/manifest.json`, `web/sw.js`, `web/.nojekyll`, `web/sqlite3.wasm`, `web/sqflite_sw.js`, `web/icons/Icon-192.png`, `web/icons/Icon-512.png`, `web/icons/Icon-maskable-192.png`, `web/icons/Icon-maskable-512.png`.

---

## 6. Acceptance Criteria (Given-When-Then)

- **AC-001 (Web Compilation & Zero Platform-Import Leak — REQ-001, CON-002, CON-005):**  
  *Given* the refactored codebase with conditional-import seams,  
  *When* executing `flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"`,  
  *Then* the build succeeds with exit code `0`, zero `dart:io`/`firebase_crashlytics`/`path_provider` compilation errors, and produces `build/web/` containing `index.html`, `manifest.json`, `sw.js`, `.nojekyll`, `sqlite3.wasm`, and `sqflite_sw.js`.

- **AC-002 (Web SQLite v12 Persistence Across Reload — REQ-002, CON-002):**  
  *Given* the Web build is served over static HTTP/HTTPS at subpath `/miqotul-khoir-tv-masjid-web/` with **no** `COOP`/`COEP` headers,  
  *When* a user completes the 4-step Setup Wizard (mosque name, city selection from 514 seeded cities, Ihtiyat, Iqomah), edits Treasury and Imam Schedule, and performs a full browser page reload,  
  *Then* the app skips Setup Wizard (`isFirstRun == false`) and displays the exact persisted mosque identity, prayer times, Treasury, and Imam Schedule from IndexedDB-backed SQLite.

- **AC-003 (Error Reporting Seam Isolation — REQ-003, CON-005):**  
  *Given* `AudioAlertServiceImpl` encounters a playback error on Web and on Android IO,  
  *When* `playAlert()` catches the exception,  
  *Then* IO delegates to `CrashlyticsErrorReporter` (`FirebaseCrashlytics`), while Web delegates to `ConsoleErrorReporter` (`debugPrint`) without throwing `UnsupportedError` or crashing `DisplayStateCubit`.

- **AC-004 (Web Slideshow Import, Render, Reload & Delete — REQ-004):**  
  *Given* the user opens Settings → Slideshow Announcement on Web,  
  *When* the user imports a valid PNG/JPG/WebP image (`<= 5 MB`) into Slot 1, views `SlideshowPreviewPage`, reloads the browser tab, and later deletes Slot 1,  
  *Then* the image persists in `slideshow_image_blobs` (`web_blob://...`), renders via `StoredSlideshowImage` (`Image.memory`) across `SlideshowSection`, `SlideshowPreviewPage`, and `SlideshowLayout`, and deleting Slot 1 removes both `slideshow_images` metadata and `slideshow_image_blobs` bytes idempotently.

- **AC-005 (Web Slideshow Negative Validation Guard — REQ-004, CON-004):**  
  *Given* the user attempts to import either an unsupported file extension (`.gif`/`.bmp`), a corrupted `.jpg` payload, or an image larger than `5 MB` on Web,  
  *When* `SlideshowFileStorageServiceWebImpl.importImage()` executes,  
  *Then* it throws a typed `SlideshowStorageException` (`unsupportedExtension` / `invalidImageData` / `fileTooLarge`), writes zero rows to SQLite, and preserves existing slot state cleanly.

- **AC-006 (Offline-First PWA Reload & Silent Background Update on GitHub Pages Subpath — REQ-005, CON-003, D-005 / G1):**  
  *Given* the Web PWA has been loaded once from `/miqotul-khoir-tv-masjid-web/` and the Service Worker `sw.js` has reached `activated` state,  
  *When* network connectivity is disconnected (DevTools Offline / Wi-Fi off) and the browser tab is hard-reloaded — OR when a newer release with an incremented `swCacheVersion` is published while a tab is open,  
  *Then* offline hard-reload boots completely from Cache Storage + IndexedDB (Poppins fonts, Kemenag SIHAT prayer times, Display States, zero failed critical requests), and a newer SW caches in the background and deletes obsolete caches on `activate` **without** force-reloading the live mosque display (new version takes effect cleanly on the next reload/restart).

- **AC-007 (Browser Audio Autoplay Unlock Flow — REQ-006):**  
  *Given* the app runs on Web with Pre-Adzan or Pre-Iqomah alert enabled and the user has not yet interacted with the page (`WebAudioUnlockStatus.locked`),  
  *When* `MainDisplayPage` renders (or an automatic `playAlert()` is rejected by browser autoplay policy),  
  *Then* a non-intrusive unlock banner is visible; once the user clicks/taps or presses a key, `AudioUnlockController` transitions to `unlocked`, hides the banner, and subsequent alerts play normally. On Android TV, this banner NEVER renders (`notRequired`).

- **AC-008 (Best-Effort Screen Wake Lock, Tab Recovery & Lifecycle Cleanup — REQ-007, CON-006):**  
  *Given* the app runs on Web in a browser supporting `navigator.wakeLock`,  
  *When* the app initializes and later the tab transitions `hidden → visible`,  
  *Then* `ScreenWakeLockServiceWeb` requests/re-acquires the screen wake lock without error and triggers `DisplayStateCubit.onAppResumed()` for immediate clock/state recovery; on browsers without Wake Lock API support, wake lock degrades silently without throwing while visibility recovery still runs.

- **AC-009 (16:9 Split Viewport Frame, Scoped `MediaQuery` & Portrait Guidance — REQ-008, E3):**  
  *Given* the app runs on Web across `1920×1080`, `1366×768`, ultrawide `2560×1080`, and mobile portrait `390×844` viewports,  
  *When* `MainDisplayPage` renders inside outer `WebViewportFrame` → `ScreenUtilInit` → `MaterialApp(builder: WebPortraitGuidanceOverlay)`,  
  *Then* zero `No Directionality` / `No MediaQuery` exceptions occur at startup, `MediaQuery.sizeOf(context)` inside the signage tree equals the exact 16:9 letterboxed box (so `ScreenUtilInit` and `TVSafeArea` apply exact 16:9 proportions with zero `RenderFlex` overflow), portrait viewports display a dismissible Indonesian landscape banner inside `MaterialApp`, and tapping the Web-only Fullscreen icon calls `FullscreenService.toggle()` cleanly (or degrades silently if unsupported).

- **AC-010 (Web Local-Storage Persistence Notice — REQ-009):**  
  *Given* the app runs on Web vs. Android TV,  
  *When* the operator views Setup Wizard (`WelcomeStep`) or Settings (`ResetSection`),  
  *Then* Web displays the local-browser storage notice (warning that clearing browser site data resets configuration), while Android TV does not display this Web-specific notice.

- **AC-011 (IndexedDB Blocked / Private Mode Fail-Safe — REQ-002, §1.5 NH-5):**  
  *Given* browser storage / IndexedDB throws a `SecurityError` or initialization error on cold start,  
  *When* `SplashPage` attempts to read initial settings,  
  *Then* the app displays an actionable Indonesian error state with a focusable *"Coba Muat Ulang"* button instead of crashing or spinning indefinitely.

- **AC-012 (Zero Android TV Regression & Quality Ratchet Hold — CON-001, CON-005, D-004 / G3):**  
  *Given* all Web changes are integrated into the repository (`pubspec.yaml:57` `sqflite_common_ffi` left untouched per `G3`, and the pre-change arm64 APK baseline on `HEAD` recorded per `VO-003`),  
  *When* running `dart analyze`, `flutter test --reporter=expanded`, import-purity scans (`lib/domain/`, `lib/core/`, `lib/presentation/`, `lib/data/`), and `flutter build apk --release --target-platform android-arm64`,  
  *Then* all `check:full` gates pass with `0` errors, `<= 1` warning, `<= 4` infos, `>= 562` passing tests (plus new Web seam tests), `0` domain/`core`/`presentation`/`data` layer import violations (including `0` `dart:io` imports in `lib/presentation/`), and the Android arm64 release APK has **0 newly bundled native libraries** and **<= 0 bytes net regression** attributable to Web dependencies vs. measured `HEAD` baseline.

- **AC-013 (Web Mouse Click, Blur, PIN Entry & `Escape` Ergonomics — REQ-011, D-008 / G2):**  
  *Given* `FocusableTextField`, `PinInputWidget`, `MainDisplayPage`, `PinGatePage`, and `SettingsMenuPage` are rendered on Web,  
  *When* (a) the user clicks field A, types text, and clicks field B/submit button; (b) clicks `PinInputWidget` and types 6 digits via a desktop keyboard; or (c) presses `Escape` on `MainDisplayPage` vs. inside `PinGatePage`/`SettingsMenuPage`,  
  *Then* field A blurs cleanly without stealing focus back, `PinInputWidget` records exactly 1 digit per keypress (6 keypresses = 6 digits, zero double-entry), pressing `Escape` on Web `MainDisplayPage` does NOT open Settings, and pressing `Escape` on Web `PinGatePage`/`SettingsMenuPage` pops back to `MainDisplayPage`, while Android TV D-Pad `Select → IME → Back` & remote key bindings remain 100% unchanged.

- **AC-014 (Web Firebase Analytics Online Log & Offline Resilience — REQ-001, CON-007, D-002):**  
  *Given* `DefaultFirebaseOptions.web` is configured for project `mqotulkhoir7` in `lib/firebase_options.dart`,  
  *When* the Web PWA boots online vs. offline (DevTools Offline / blocked network),  
  *Then* online boot invokes `PlatformBootstrap.startTelemetry()` post-first-frame and logs `app_open` with `platform: 'web'`, while offline boot renders the first frame without waiting on Firebase, swallows any initialization/network timeout within `kWebTelemetryTimeout` (`5s`) via `ConsoleErrorReporter`, and boots `SplashPage` → `MainDisplayPage` with zero uncaught errors.

---

### 6.1 Value Sourcing & Positive Input Coverage Table

*Every computed, persisted, or displayed value required by `AC-001`..`AC-014` is mapped to its explicit named source:*

| Required Output / Computed / Displayed Value | AC Ref | Named Source (`Input DTO` / `DB Column [file:line]` / `Derivation Formula` / `Config`) | Boundary / Edge Variation (`Timezone` / `Locale` / `Currency` / `Tenant` / `Null`) |
| :--- | :---: | :--- | :--- |
| `baseHref` (`"/miqotul-khoir-tv-masjid-web/"`) | `AC-001`, `AC-006` | Config: CLI flag `--base-href "/miqotul-khoir-tv-masjid-web/"` injected into `web/index.html` `<base href="$FLUTTER_BASE_HREF">` | Subpath with leading & trailing slashes vs. root `/` during local `flutter run -d chrome` |
| `platformName` (`'web'` / `Platform.operatingSystem`) | `AC-001`, `AC-003` | Derived: `PlatformBootstrapContext.platformName` (`'web'` on `dart.library.js_interop`; `Platform.operatingSystem` on `dart.library.io`) | Android, Windows, Linux, macOS, Web |
| `databasePath` (IO path vs. Web DB name) | `AC-002` | Config/Derived: IO = `join(getDatabasesPath(), 'miqotul_khoir.db')` `[VERIFIED: database_helper.dart:20,56-57]`; Web = `'miqotul_khoir.db'` | Cold DB creation (`onCreate` v12) vs. existing Android upgrade (`onUpgrade` v11→v12) |
| `cities` seed rows (514 records) | `AC-002`, `AC-006` | Bundled Asset: `assets/data/cities.json` loaded via `rootBundle.loadString` `[VERIFIED: database_helper.dart:610]` | Empty/offline reload after initial seed; `elevation` integer defaults to `0` if null |
| `slideshow_image_blobs.stored_key` | `AC-004` | Derived: `'web_blob://slide_slot_${slotIndex}_${millisecondsSinceEpoch}.$ext'` | Slots `1`, `2`, `3`; rapid consecutive replacements; missing key returns `null` |
| `slideshow_image_blobs.bytes` | `AC-004`, `AC-005` | Input DTO: `Uint8List bytes` from `XFile.readAsBytes()` `[VERIFIED: slideshow_section_cubit.dart:205]` | `0` bytes (empty), `5,242,880` bytes (exact 5 MB boundary), `5,242,881` bytes (rejected `fileTooLarge`) |
| `SlideshowImage.width` / `height` / `fileSizeBytes` | `AC-004`, `AC-005` | Derived: `ui.instantiateImageCodec(bytes)` frame dimensions & `bytes.length` `[VERIFIED: slideshow_file_storage_service_impl.dart:55-58,85]` | Corrupt header bytes (throws `invalidImageData`), 1×1 px, 3840×2160 px |
| `WebAudioUnlockStatus` (`notRequired` / `locked` / `unlocked`) | `AC-007` | State: `AudioUnlockController.status` (IO always `notRequired`; Web starts `locked`, transitions to `unlocked` on gesture) | Both alert toggles OFF (banner hidden even if `locked`); alert toggled ON mid-session |
| `isAlertEnabled` (Web audio banner visibility gate) | `AC-007` | DB Columns: `settings.is_pre_adzan_alert_enabled` OR `settings.is_pre_iqomah_alert_enabled` `[VERIFIED: database_helper.dart:471-472]` | Both `0` (false), only Pre-Adzan `1`, only Pre-Iqomah `1`, both `1` |
| `isPortraitViewport` (Viewport guidance gate) | `AC-009` | Derived: `View.of(context).physicalSize.width < View.of(context).physicalSize.height` inside `WebPortraitGuidanceOverlay` (Web only) | `1920×1080` (false), `1080×1080` square (false), `390×844` (true), dynamic window resize |
| `letterboxSize` (16:9 containment & scoped `MediaQuery`) | `AC-009` | Derived: largest `16 / 9` rectangle fitting `LayoutBuilder` constraints inside `WebViewportFrame`, injected via `MediaQuery(data: MediaQueryData.fromView(view).copyWith(size: boxSize))` outside `ScreenUtilInit` | Ultrawide `2560×1080` (`1920×1080` box), standard `1920×1080`, `1366×768`, narrow portrait `390×844` (`390×219.375` box) |
| `isPointerTriggeredBlur` (Web `FocusableTextField` blur guard) | `AC-013` | Runtime/Platform: `kIsWeb` pointer focus traversal vs. IO D-Pad container focus return `[VERIFIED: focusable_text_field.dart:76-79]` | Mouse click field A → field B, mouse click field A → button, Android TV D-Pad Back from IME |
| `escapeKeyAction` (Web `Escape` semantics — `D-008`) | `AC-013` | Runtime/Platform: `kIsWeb` gate on `LogicalKeyboardKey.escape` (`MainDisplayPage` ignores; `PinGatePage`/`SettingsMenuPage` invokes `Navigator.maybePop()`) `[VERIFIED: main_display_page.dart:88]` | Web Fullscreen exit (`Esc` does not open Settings), Web Settings/PIN exit (`Esc` pops), Android TV unchanged |
| `AppVersion.displayName` & `displayBuildNumber` | `AC-012` | Compile-time Constants: `FLUTTER_BUILD_NAME` / `FLUTTER_BUILD_NUMBER` from `pubspec.yaml` `[VERIFIED: lib/core/app_version.dart:17-21]` | Present (`1.4.4` / `15`) vs. absent fallback (`'tidak tersedia'`) |
| `swCacheVersion` & silent update policy (`D-005` / `G1`) | `AC-006`, `AC-010` | Config: explicit release cache version string in `web/sw.js` (e.g., `mkt-pwa-v1.4.4+15`); zero `window.location.reload()` calls | Old cache versions purged in SW `activate`; active tab never force-reloaded during prayer countdown |
| `webFirebaseOptions` & `kWebTelemetryTimeout` | `AC-014` | Config: `DefaultFirebaseOptions.web` in `lib/firebase_options.dart` (`flutterfire configure`, `mqotulkhoir7`) + constant `kWebTelemetryTimeout = Duration(seconds: 5)` | Online (`app_open` logged) vs. Offline / timeout (`5s` cap swallowed by `ConsoleErrorReporter`) |

---

## 7. Testing Strategy & Dimensional Bounds

- **Testing Seams:**
  1. **Unit Tests (`test/data/services/`, `test/core/platform/`, `test/data/datasources/`):**
     - `DatabaseHelper` migration test: verify v11 → v12 upgrade creates `slideshow_image_blobs` without altering any existing `settings`/`cities`/`slideshow_images`/`imams`/`imam_schedules` rows.
     - `SlideshowFileStorageServiceWebImpl` unit tests using in-memory `sqflite_common_ffi`: verify `importImage` → `readImageBytes` round-trip symmetry (`f⁻¹(f(bytes)) == bytes`), 3-slot cache hit, `deleteStoredImage` idempotency, extension whitelist, and exact 5 MB boundary (`5,242,880` passes; `5,242,881` throws `SlideshowStorageException(fileTooLarge)`).
     - `AudioAlertServiceImpl` unit tests with mocked `ErrorReportingService` and `onAutoplayBlocked` callback (per §4.1 #6): verify playback error delegates to `ErrorReportingService` (zero Crashlytics static coupling) and autoplay error invokes `onAutoplayBlocked`.
     - `AudioUnlockController` unit tests: verify `notRequired` on IO, `locked → unlocked` transition on Web, and idempotent repeated gestures.
     - `PlatformBootstrap.startTelemetry` unit test (`AC-014`): verify offline/timeout rejection within `kWebTelemetryTimeout` (`5s`) is caught, forwarded to `ErrorReportingService`, and never throws.
  2. **Widget Tests (`test/presentation/widgets/` & `test/presentation/pages/`):**
     - `StoredSlideshowImage` widget tests (valid bytes → `Image.memory`, `null` bytes / error → `errorBuilder` fallback, plus updated `slideshow_layout_test.dart`, `slideshow_preview_page_test.dart`, `slideshow_section_test.dart`, `preview_test.dart` with equal-strength assertions per §4.1 #4).
     - `WebViewportFrame` & `WebPortraitGuidanceOverlay` widget tests across `1920×1080`, `2560×1080`, and `390×844` (asserting zero `Directionality`/`MediaQuery` crash, exact 16:9 scoped `MediaQuery`, dismissible portrait banner, zero `RenderFlex` overflow).
     - `WebAudioUnlockBanner` widget tests (hidden when `notRequired` or alerts OFF; shown when `locked` + alert ON; hides after tap/keypress).
     - `SplashPage` storage-failure error-state widget test (asserting recovery CTA renders on `WebStorageUnavailableException`).
     - Web input & `Escape` ergonomics widget tests (`AC-013`, `D-008`): `FocusableTextField` mouse-blur without focus theft, `PinInputWidget` single-digit desktop keyboard entry, and `Escape` key separation on `MainDisplayPage` vs. `PinGatePage`/`SettingsMenuPage`.
  3. **Architectural & Build Verification Gates:**
     - Import-purity check confirming: `lib/domain/` has `0` Flutter/SQLite/Firebase/`dart:io`/`dart:js_interop`/`package:web` imports; `lib/core/` has `0` `domain`/`data`/`presentation` imports; `lib/presentation/` has `0` `dart:io`, `0` conditional imports, and `0` `lib/data/` imports; `lib/data/` has `0` `lib/presentation/` imports; and ONLY `lib/main.dart` imports `lib/bootstrap/`.
     - `flutter build web --release --pwa-strategy=none --base-href "/miqotul-khoir-tv-masjid-web/"` exits `0`.
     - Subpath local static-server verification at `http://localhost:<port>/miqotul-khoir-tv-masjid-web/` (without COOP/COEP headers): cold boot → Setup Wizard → Slideshow upload → reload → DevTools Offline → hard reload → verify offline operation & non-blocking Firebase Web timeout (`AC-014`).
     - `flutter build apk --release --target-platform android-arm64` measured delta vs. `HEAD` baseline verifying `CON-001` / `D-004` / `VO-003`.
- **Dimension Checks:**
  - File size ceiling: `bytes` vs `MB` (`5 * 1024 * 1024 = 5,242,880` bytes — binary MiB explicitly standardized).
  - Aspect ratio: `16 / 9` (`1.777...`) against `1920×1080` `ScreenUtilInit` design size.
  - Slot bounds: `slotIndex` strictly `1..3` (`CHECK (slot_index BETWEEN 1 AND 3)`).
- **Extreme Limiting Cases (Specialization):**
  - `bytes.isEmpty` (0 bytes) → rejected before DB write.
  - Exact 5 MB (`5,242,880` bytes) vs. 5 MB + 1 byte (`5,242,881` bytes).
  - Deleting a non-existent `storedPath` twice in a row → both calls succeed (idempotent).
  - Rapid concurrent `DatabaseHelper().database` calls on cold Web startup → single DB open, zero race condition.
  - `SplashPage` when IndexedDB throws `SecurityError` → clean error state with retry, zero uncaught exception.

---

## 8. Architectural Decision Records (ADRs)

- **Existing Accepted ADRs (Preserved Without Modification):**
  - [ADR-0001: Kemenag SIHAT Prayer Time Calculation Parameters](../adr/0001-kemenag-sihat-prayer-times.md) — remains 100% identical on Web via pure-Dart `CalculatePrayerTimesUseCase`.
  - [ADR-0002: Pure-Dart Astronomy Libraries Inside the Domain Layer](../adr/0002-pure-dart-astronomy-in-domain.md) — `adhan` and `hijri` remain pure Dart and run natively on Web.
- **Proposed New ADRs (To Be Formalized During `/to-plan` or `/to-code` Under Triple-Gate Rules):**
  - **ADR-0003 (Proposed):** *Adopt `sqflite_common_ffi_web` (IndexedDB-Backed SQLite WASM) + Additive `slideshow_image_blobs` Table (Schema v12)* — chosen over parallel Web-native repository implementations to preserve single-source SQLite queries across Android TV and Web without duplicating 6 repositories.
  - **ADR-0004 (Proposed):** *CanvasKit JS Build + Local Release Deployment to Dedicated GitHub Pages Project Site (`/miqotul-khoir-tv-masjid-web/`)* — documents why multithreaded `--wasm` (Skwasm) and GitHub Actions CI are intentionally excluded, and why subpath-safe relative PWA assets + `.nojekyll` are mandatory.
  - **ADR-0005 (Proposed):** *Introduce Composition-Root `lib/bootstrap/` Tier & Pure-Memory `StoredSlideshowImage` Seam* — keeps `lib/core/` strictly Flutter-only (`docs/ARCHITECTURE.md:215`) and `lib/presentation/` at `0` `dart:io` imports across both Android TV and Web.
